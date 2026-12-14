/// A comic a catalog serves page by page, as the reader holds it (#1526).
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:niman/src/comic/comic_info.dart';
import 'package:niman/src/comic/comic_source.dart';
import 'package:niman/src/comic/picture_size.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/opds/catalog/catalog.dart';
import 'package:niman/src/opds/opds_failure.dart';
import 'package:niman/src/opds/opds_page_stream.dart';
import 'package:niman/src/opds/pages/online_page_cache.dart';
import 'package:niman/src/opds/pages/online_pages.dart';
import 'package:niman/src/opds/pages/page_fetcher.dart';
import 'package:niman/src/preview/decode_bound.dart';

/// Fetches the body at an address: the catalog's own account and certificate
/// behind it.
typedef PageDownload = Future<Uint8List> Function(Uri url);

/// The comic whose [pages] a catalog serves one by one.
///
/// A page is looked for in the device's cache first, so that turning back, or
/// reading again, or reading with no network, fetches nothing. What is not
/// there is fetched a few at a time, the page being read first; two asks for
/// the same page — at the same width — share one fetch; a page that arrives is
/// checked to be a picture, its size is learnt, and it is kept.
///
/// A page that cannot be had at the width asked — the network is down, the
/// account refused — is given at the widest width kept, when one is: the page
/// the reader is looking at is not taken away because a zoom asked for more.
/// Such a picture [standsIn] for the one asked for, which is tried again at
/// the next ask.
final class OnlineComic implements ComicSource {
  /// The comic [pages], kept in [store] and fetched with [download], by
  /// [fetcher]. [onClosed] is told when it is closed.
  new({
    required this.pages,
    required this.store,
    required this.download,
    required this.fetcher,
    required this.catalog,
    this.epoch = _always,
    this.onClosed,
  }) : id = nextComicSourceId(),
       _sizes = ValueNotifier([
         for (var i = 0; i < pages.count; i++) pages.sizeOf(i),
       ]);

  static const AppLogger _log = AppLogger(name: 'opds-pages');

  static int _always() => 0;

  /// Where the pages are.
  final OnlinePages pages;

  /// What the pages fetched are kept in.
  final OnlinePageStore store;

  /// What fetches a page.
  final PageDownload download;

  /// What fetches the pages a few at a time.
  final PageFetcher fetcher;

  /// The catalog it was opened from, as it was then: its address and user.
  final Catalog catalog;

  /// Which way into the catalog is current: it changes when the account does,
  /// and a page whose fetch began under another is not kept.
  final int Function() epoch;

  /// Told once, when the comic is closed.
  final void Function(OnlineComic comic)? onClosed;

  @override
  final int id;

  final ValueNotifier<List<PictureSize?>> _sizes;
  final Map<(int, int), Future<Uint8List>> _asked = {};
  final Set<Future<void>> _keeping = {};
  final Set<(int, int)> _standIns = {};
  bool _closed = false;

  @override
  int get pageCount => pages.count;

  @override
  ComicInfo? get info => null;

  @override
  ValueListenable<List<PictureSize?>> get sizes => _sizes;

  @override
  bool get isClosed => _closed;

  /// The page the server says was read last, counted from 1, or null.
  int? get resumePage => pages.resumePage;

  /// Completes once the pages fetched so far are in the cache.
  @visibleForTesting
  Future<void> get kept => Future.wait([..._keeping]);

  @override
  void learnSize(int index, PictureSize size) {
    final known = _sizes.value;
    if (index < 0 || index >= known.length || known[index] != null) return;
    _sizes.value = List<PictureSize?>.of(known)..[index] = size;
  }

  @override
  void focus(int first, int last) => fetcher.focus(first, last);

  /// The width a page asked for at [width] is fetched and kept at: rounded up
  /// to the step the decode bounds come in, so that the neighbours of a page,
  /// asked for the same box, share it; none for a server that cannot scale.
  int _widthFor(int width) {
    if (!pages.takesWidth || width <= 0) return OnlinePageStore.unbounded;
    final step = (width / decodeStep).ceil() * decodeStep;
    return math.min(step, OpdsPageTemplate.widestPicture);
  }

  @override
  Future<Uint8List> page(int index, {int width = 0}) {
    if (_closed) return Future.error(StateError('the comic is closed'));
    if (index < 0 || index >= pages.count) {
      return Future.error(RangeError.index(index, _sizes.value, 'index'));
    }
    final wide = _widthFor(width);
    final ask = (index, wide);
    return _asked[ask] ??= _get(index, wide).whenComplete(() {
      // A block: `remove` answers the very future being waited on.
      unawaited(_asked.remove(ask));
    });
  }

  @override
  bool standsIn(int index, {int width = 0}) =>
      _standIns.contains((index, _widthFor(width)));

  Future<Uint8List> _get(int index, int width) async {
    final kept = await store.read(index, width);
    if (_closed) throw StateError('the comic is closed');
    if (kept != null) return kept;
    final Uint8List bytes;
    try {
      bytes = await fetcher.run(index, () => _fetch(index, width));
    } on OpdsFailure {
      // The page on screen stays: a narrower picture of it is kept.
      final narrower = await store.readWidest(index);
      if (_closed) throw StateError('the comic is closed');
      if (narrower == null) rethrow;
      _standIns.add((index, width));
      return narrower;
    }
    if (_closed) throw StateError('the comic is closed');
    _standIns.remove((index, width));
    return bytes;
  }

  Future<Uint8List> _fetch(int index, int width) async {
    final began = epoch();
    final bytes = await download(pages.urlOf(index, maxWidth: width));
    final size = pictureSizeOf(bytes);
    if (size == null) {
      // A sign-in page, an error page: the server answered 200 and no picture.
      _log.warning('page ${index + 1} is not a picture it can read');
      throw const OpdsProtocolFailure('the catalog did not send a picture');
    }
    learnSize(index, size);
    // The account changed while it came: nothing of the old one is kept.
    if (epoch() != began) return bytes;
    final keeping = store.write(index, width, bytes).catchError((Object error) {
      // Not kept, and read again from the catalog next time.
      _log.warning('page ${index + 1} was not kept: ${error.runtimeType}');
    });
    _keeping.add(keeping);
    unawaited(keeping.whenComplete(() => _keeping.remove(keeping)));
    return bytes;
  }

  @override
  Future<void> close() async {
    if (_closed) return;
    _closed = true;
    fetcher.close();
    onClosed?.call(this);
  }
}

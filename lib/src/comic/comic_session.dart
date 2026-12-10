/// An open comic (#1420), as the UI isolate holds it.
///
/// The archive is read by an isolate of its own (`comic_worker.dart`), so
/// nothing here touches a file: `open` starts it and waits until the comic
/// is open, `page` asks it for a page, and the sizes of the pages arrive in
/// `sizes` as its pass measures them. A page asked for is served before the
/// pass goes on, those the reader is on (`focus`) before the others. `close`
/// lets the worker close the archive; on Windows a file left open cannot be
/// deleted, so a session is always closed.
library;

import 'dart:async';
import 'dart:io';
import 'dart:isolate';

import 'package:flutter/foundation.dart';
import 'package:niman/src/comic/comic_info.dart';
import 'package:niman/src/comic/comic_manifest.dart';
import 'package:niman/src/comic/comic_messages.dart';
import 'package:niman/src/comic/comic_page.dart';
import 'package:niman/src/comic/comic_refused.dart';
import 'package:niman/src/comic/comic_worker.dart';
import 'package:niman/src/comic/picture_size.dart';

/// How long [ComicSession.close] waits for the worker to close the archive
/// before it ends it: a solid archive's page in the middle of being decoded
/// is the longest it waits for.
const Duration _closeGrace = Duration(seconds: 10);

int _nextId = 0;

/// The sessions asked to close whose worker has not ended yet.
final Set<ComicSession> _closingSessions = {};

/// What [ComicSession.closed] hands out until [_closingSessions] empties.
Completer<void>? _allClosed;

/// A comic that is open, and the isolate that reads it.
final class ComicSession {
  new _(this.path, this._events) : id = _nextId++ {
    _events.listen(_receive);
  }

  /// Completes once every session asked to close has ended. A widget test
  /// awaits it outside its fake clock once a pane is gone, rather than a
  /// span of real time that a loaded runner can outlast (#1446): until the
  /// worker ends, [close]'s grace timer is pending in the test's clock.
  ///
  /// Its completer is made here, in the zone of the one waiting, and not
  /// the session's: a session made under the fake clock would complete its
  /// own futures through microtasks that clock runs only when pumped.
  @visibleForTesting
  static Future<void> closed() {
    if (_closingSessions.isEmpty) return Future<void>.value();
    return (_allClosed ??= Completer<void>()).future;
  }

  /// Opens the comic at [path], its pages and manifest kept under
  /// [cacheDir] (the cache is bounded; see `comic_cache.dart`).
  ///
  /// Throws [ComicRefused] for a file that is not a comic this can read,
  /// and a [FileSystemException] for one that cannot be read.
  ///
  /// [passDelay] is the wait between two steps of the background pass: a
  /// test slows the pass with it to ask for a page while the pass goes on.
  static Future<ComicSession> open(
    String path,
    String cacheDir, {
    @visibleForTesting Duration passDelay = Duration.zero,
  }) async {
    final events = ReceivePort();
    final session = ComicSession._(path, events);
    try {
      session._isolate = await Isolate.spawn(
        comicWorkerMain,
        (
          events: events.sendPort,
          path: path,
          cacheDir: cacheDir,
          passDelay: passDelay,
        ),
        onExit: events.sendPort,
        debugName: 'comic-worker',
      );
      await session._opened.future;
    } on Object {
      session._ended();
      rethrow;
    }
    return session;
  }

  /// What names this session: a pane keys what it decodes by it and a page
  /// index, and a session opened again for the same comic is another one.
  final int id;

  /// The comic's file.
  final String path;

  final ReceivePort _events;
  late final Isolate _isolate;
  late final SendPort _requests;
  final Completer<void> _opened = Completer<void>();
  final Completer<void> _settled = Completer<void>();
  final Completer<void> _exited = Completer<void>();
  final Map<int, Completer<Uint8List>> _waiting = {};
  late final ComicManifest _manifest;
  late final ValueNotifier<List<PictureSize?>> _sizes;
  late final List<String> _names = [
    for (final page in _manifest.pages) page.name,
  ];
  int _nextRequest = 0;
  bool _holdsArchive = false;
  bool _closing = false;
  bool _ended_ = false;

  /// The comic's pages, in reading order.
  List<ComicPage> get pages => _manifest.pages;

  /// The paths of the pages in the archive, in reading order.
  List<String> get names => _names;

  /// How many pages the comic has.
  int get pageCount => _manifest.pages.length;

  /// What its `ComicInfo.xml` says; null when it has none.
  ComicInfo? get info => _manifest.info;

  /// The key of the comic outside a library (`comicKey`).
  String get key => _manifest.key;

  /// Whether the archive is costly to read from (7z, solid RAR): the worker
  /// reads it once into the cache, and serves the pages from there.
  bool get costly => _manifest.costly;

  /// The pages' sizes as far as they are known, by page: null for a page
  /// not measured yet. A new list each time a batch arrives.
  ValueListenable<List<PictureSize?>> get sizes => _sizes;

  /// Notes the size of page [index], as its picture reports it when it is
  /// decoded, where the worker has not measured it yet: a page on screen is
  /// laid out, and drawn on, without waiting for the pass to reach it.
  void learnSize(int index, PictureSize size) {
    final known = _sizes.value;
    if (index < 0 || index >= known.length || known[index] != null) return;
    _sizes.value = List<PictureSize?>.of(known)..[index] = size;
  }

  /// Completes when the worker has measured every page (and cached every
  /// page of a costly archive), at once for a comic opened from the cache;
  /// also when the session ends.
  Future<void> get settled => _settled.future;

  /// Whether the worker has the archive open: not for a comic opened from
  /// its manifest until a page needs it, not for a costly one once its
  /// pages are cached.
  @visibleForTesting
  bool get holdsArchive => _holdsArchive;

  /// Whether the session is closed, or its worker is gone.
  bool get isClosed => _closing || _ended_;

  /// The bytes of page [index] (from 0), moved from the worker without a
  /// copy. Throws a [FormatException] for a page that cannot be read, and a
  /// [StateError] when the session is closed.
  Future<Uint8List> page(int index) {
    if (index < 0 || index >= pageCount) {
      return Future.error(RangeError.index(index, _manifest.pages, 'index'));
    }
    if (isClosed) return Future.error(StateError('the comic is closed'));
    final id = _nextRequest++;
    final completer = Completer<Uint8List>();
    _waiting[id] = completer;
    _requests.send(ComicPageRequest(id, index));
    return completer.future;
  }

  /// Tells the worker the reader is on pages [first] to [last] (from 0): of
  /// the pages asked for and not yet served, those are served first, and
  /// after them the newest asked for, so a page the reader has moved past
  /// does not hold up the one they have reached.
  void focus(int first, int last) {
    if (isClosed || !_opened.isCompleted) return;
    _requests.send(ComicFocusRequest(first, last));
  }

  /// Closes the comic: the worker closes the archive and ends, and this
  /// completes once it has. Pages asked for and not served fail.
  Future<void> close() async {
    if (!_closing) {
      _closing = true;
      if (!_ended_) _closingSessions.add(this);
      if (!_ended_ && _opened.isCompleted) {
        _requests.send(const ComicCloseRequest());
      }
    }
    await _exited.future.timeout(
      _closeGrace,
      onTimeout: () {
        _isolate.kill(priority: Isolate.immediate);
        _ended();
      },
    );
  }

  void _receive(Object? message) {
    switch (message) {
      case final SendPort port:
        _requests = port;
      case final ComicOpened opened:
        _manifest = opened.manifest;
        _sizes = ValueNotifier(List<PictureSize?>.of(opened.manifest.sizes));
        _holdsArchive = opened.holdsArchive;
        if (opened.settled) _settled.complete();
        _opened.complete();
      case final ComicOpenFailed failed:
        _opened.completeError(
          failed.refusal == null
              ? FileSystemException(failed.detail, path)
              : ComicRefused(failed.refusal!, failed.detail),
        );
      case final ComicPageSent sent:
        _waiting
            .remove(sent.id)
            ?.complete(sent.bytes.materialize().asUint8List());
      case final ComicPageFailed failed:
        _waiting
            .remove(failed.id)
            ?.completeError(FormatException(failed.detail));
      case final ComicSizesFound found:
        final sizes = List<PictureSize?>.of(_sizes.value);
        found.sizes.forEach((index, size) => sizes[index] = size);
        _sizes.value = sizes;
      case final ComicArchiveHeld held:
        _holdsArchive = held.held;
      case ComicPassDone():
        if (!_settled.isCompleted) _settled.complete();
      case ComicClosed() || null:
        _ended();
    }
  }

  void _ended() {
    if (_ended_) return;
    _ended_ = true;
    _closing = true;
    if (_closingSessions.remove(this) && _closingSessions.isEmpty) {
      _allClosed?.complete();
      _allClosed = null;
    }
    _holdsArchive = false;
    for (final waiting in _waiting.values) {
      waiting.completeError(StateError('the comic is closed'));
    }
    _waiting.clear();
    if (!_opened.isCompleted) {
      _opened.completeError(StateError('the comic reader stopped'));
    }
    if (!_settled.isCompleted) _settled.complete();
    if (!_exited.isCompleted) _exited.complete();
    _events.close();
  }
}

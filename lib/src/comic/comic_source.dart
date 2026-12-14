/// What a comic is, to the reader that shows its pages (#1526): a count, the
/// pages' sizes as they are learnt, and each page's bytes on request.
///
/// A comic archive on the device is one (`ComicSession`, an isolate reading
/// a file); a comic a catalog serves page by page is another
/// (`OnlineComic`). The reader asks only for what is here, so what a source
/// lacks — a file to hand to the system, links to a page — is told to it by
/// what the pane is given, not by asking which kind of source it holds.
library;

import 'package:flutter/foundation.dart';
import 'package:niman/src/comic/comic_info.dart';
import 'package:niman/src/comic/picture_size.dart';

int _nextId = 0;

/// A number no other source has had in this run: what names a source across
/// both kinds, since the pictures decoded from it are keyed by it.
int nextComicSourceId() => _nextId++;

/// The pages of one open comic.
abstract interface class ComicSource {
  /// What names this source: a pane keys what it decodes by it and a page
  /// index, and a comic opened again is another source. Unique across every
  /// kind of source.
  int get id;

  /// How many pages the comic has.
  int get pageCount;

  /// What the comic says of itself (`ComicInfo.xml`); null when it says
  /// nothing.
  ComicInfo? get info;

  /// The pages' sizes as far as they are known, by page: null for a page not
  /// known yet. A new list each time some are learnt.
  ValueListenable<List<PictureSize?>> get sizes;

  /// Notes the size of page [index], as its picture reports it when it is
  /// decoded, where nothing has measured it yet.
  void learnSize(int index, PictureSize size);

  /// The bytes of page [index] (from 0), a picture the engine decodes.
  ///
  /// [width] is how wide, in physical pixels, the picture will be drawn at
  /// most (0 when unbounded): a source that can serve a page smaller than it
  /// is stored may send one no wider; one that cannot ignores it. Throws
  /// when the page cannot be had, and a [StateError] once the source is
  /// closed.
  Future<Uint8List> page(int index, {int width = 0});

  /// Whether the picture last given for page [index] at [width] is a stand-in:
  /// a narrower one, given because the page could not be had at [width]. The
  /// reader shows it, and does not keep it as the picture of [width], so that
  /// the next ask for it tries again. A source that has no such thing says no.
  bool standsIn(int index, {int width = 0});

  /// Tells the source the reader is on pages [first] to [last] (from 0), so
  /// that what it has to fetch is fetched nearest those first.
  void focus(int first, int last);

  /// Whether the source is closed.
  bool get isClosed;

  /// Lets the source go: what it holds is released, and the pages still
  /// asked for fail.
  Future<void> close();
}

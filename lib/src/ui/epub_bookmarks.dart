/// The bookmarks of the book a pane reads (#1573): which there are and which
/// is on screen, and the paragraph being read as one.
///
/// They are marks of the companion note, as a highlight is: read with the
/// others (`FileMarks`), placed with them (`EpubBlockMarksCache`), and written
/// through the same source (`FileBookmarks`).
library;

import 'package:flutter/material.dart';
import 'package:niman/src/annotations/annotation.dart';
import 'package:niman/src/annotations/annotation_mark.dart';
import 'package:niman/src/annotations/bookmark_quote.dart';
import 'package:niman/src/core/settings/library_settings.dart' show LinkType;
import 'package:niman/src/epub/epub_document.dart';
import 'package:niman/src/epub/epub_marks.dart';
import 'package:niman/src/epub/epub_progress.dart';
import 'package:niman/src/markdown/drawn_text.dart';
import 'package:niman/src/reading/book_location.dart';
import 'package:niman/src/ui/epub_pane.dart';
import 'package:niman/src/ui/epub_places.dart';
import 'package:niman/src/ui/file_bookmarks.dart';
import 'package:niman/src/ui/place_link_button.dart';
import 'package:niman/src/ui/reader_contents/reader_bookmarks.dart';
import 'package:path/path.dart' as p;

/// The bookmarks of the book one pane reads.
final class EpubBookmarks extends FileBookmarks {
  /// The bookmarks of the book [pane] shows, whose places are [places], its
  /// marks placed by [placed]. [goTo] shows a line of it.
  new({
    required this.pane,
    required this.places,
    required super.marks,
    required this.placed,
    required this.progress,
    required this.goTo,
    required super.context,
  });

  /// The pane, as it is now.
  final EpubPane Function() pane;

  /// The places of the book, as it is shown now.
  final EpubPlaces Function() places;

  /// Where the marks are in the text.
  final EpubBlockMarksCache placed;

  /// How far each line is into the book; null while it is read.
  final EpubProgress? Function() progress;

  /// Shows a line of the book.
  final ValueChanged<int> goTo;

  EpubDocument? _document;
  List<EpubBookmark> _found = const [];

  @override
  bool get offered => pane().marks != null || outside;

  @override
  bool get ready => marks() != null && places().document != null;

  @override
  bool get outside {
    final of = pane();
    return of.positions?.keyOf(of.path) == null;
  }

  @override
  LinkType get linkType => pane().linkType;

  @override
  String get path => pane().path;

  /// The lines bookmarked, for the page's ribbons; null for a book that has
  /// no bookmarks to have.
  Set<int>? get lines => marks() == null || places().document == null
      ? null
      : {for (final bookmark in _read(places().document!)) bookmark.line};

  /// The line of each of the [rows], for the ticks of the progress track.
  List<int> get rowLines => [for (final bookmark in _found) bookmark.line];

  /// [page], the book, followed as its lines come on screen without a scroll:
  /// laid out for the first time, or in another width.
  Widget watch(Widget page) => NotificationListener<ScrollMetricsNotification>(
    onNotification: (_) {
      follow();
      return false;
    },
    child: page,
  );

  List<EpubBookmark> _read(EpubDocument document) =>
      placed.bookmarksOf(document, marks()?.marks ?? const []);

  @override
  void read() {
    final document = places().document;
    final found = document == null ? const <EpubBookmark>[] : _read(document);
    final changed =
        !identical(document, _document) || !identical(found, _found);
    if (changed) {
      _document = document;
      _found = found;
    }
    final seen = places().view?.visibleLines;
    show(
      seen == null
          ? -1
          : found.indexWhere((b) => b.line >= seen.start && b.line < seen.end),
      rows: !changed
          ? null
          : [
              if (document != null)
                for (final bookmark in found) _row(document, bookmark),
            ],
    );
  }

  ReaderBookmark _row(EpubDocument document, EpubBookmark bookmark) {
    final entry = document.entryAt(bookmark.line);
    final chapter = entry == -1 ? null : document.contents[entry].title;
    final measure = progress();
    final share = measure == null || measure.isEmpty
        ? null
        : '${(measure.at(bookmark.line).inBook * 100).floor()}%';
    return ReaderBookmark(
      name: _nameOf(document, bookmark),
      words: bookmark.mark.quote,
      at: [?chapter, ?share].join(', '),
    );
  }

  /// A bookmark's name: its own, or the one it would be given.
  String _nameOf(EpubDocument document, EpubBookmark bookmark) =>
      switch (bookmark.mark.label?.trim()) {
        final label? when label.isNotEmpty => label,
        _ => _nameAt(document, bookmark.line),
      };

  /// What a place is called until the reader says otherwise: its chapter, or
  /// the book.
  String _nameAt(EpubDocument document, int line) {
    final entry = document.entryAt(line);
    return entry == -1
        ? p.basenameWithoutExtension(pane().path)
        : document.contents[entry].title;
  }

  /// The paragraph being read, as a bookmark: the first on screen with words,
  /// but for one mostly gone past the top. A page with none, a picture's, is
  /// marked by its place alone.
  @override
  Future<Annotation?> place() async {
    final at = places();
    final document = at.document;
    final view = at.view;
    final seen = view?.visibleLines;
    if (document == null || view == null || seen == null) return null;
    final top = view.topAnchor;
    final past = top == null ? 0 : top.line + top.fraction;
    final blocks = view.readBlocks(seen.start, seen.end).toList();
    ({int line, ({int start, int end, String quote}) words})? first;
    for (var i = 0; i < blocks.length; i++) {
      final (:line, :block) = blocks[i];
      final words = firstWordsOf(drawnTextOf(block));
      if (words == null) continue;
      final end = i + 1 < blocks.length ? blocks[i + 1].line : seen.end;
      final gone = past > (line + end) / 2;
      if (first == null || !gone) first = (line: line, words: words);
      if (!gone) break;
    }
    final line = first?.line ?? seen.start;
    final words = first?.words;
    final key = at.positions?.keyOf(at.path);
    final place = document.locationAt(line, 0);
    if (key == null || place == null) return null;
    return Annotation(
      path: key,
      place: EpubLocation(
        chapter: place.chapter,
        line: place.line,
        chars: words == null ? null : (start: words.start, end: words.end),
      ),
      label: _nameAt(document, line),
      quote: words?.quote ?? '',
      bookmark: true,
    );
  }

  @override
  void open(int index) => goTo(_found[index].line);

  @override
  AnnotationMark markAt(int index) => _found[index].mark;

  @override
  String nameAt(int index) => _nameOf(_document!, _found[index]);

  @override
  PlaceToLink? linkAt(int index) {
    final document = _document;
    final path = marks()?.path;
    if (document == null || path == null) return null;
    final bookmark = _found[index];
    final place = document.locationAt(bookmark.line, 0);
    if (place == null) return null;
    return (
      path: path,
      place: place,
      label:
          '${p.url.basenameWithoutExtension(path)}, '
          '${_nameOf(document, bookmark)}',
    );
  }
}

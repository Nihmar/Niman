/// Where a book's annotations, highlights and bookmarks fall in its text
/// (#285, #626, #1573): the lines of the book its marks point at, and the
/// characters of a passage (#283).
///
/// A mark whose characters are not the words it quotes is found by them
/// (`epub_mark_places.dart`, #1536): where its words are once, there; not
/// drawn when they are nowhere; where it says otherwise. A bookmark is a
/// place before it is a passage: with its words nowhere it stays on its line,
/// and nothing of the text is tinted for it.
library;

import 'dart:async';

import 'package:flutter/foundation.dart' show listEquals;
import 'package:niman/src/annotations/annotation_mark.dart';
import 'package:niman/src/epub/epub_document.dart';
import 'package:niman/src/epub/epub_mark_places.dart';
import 'package:niman/src/markdown/render/range_highlight.dart';
import 'package:niman/src/reading/book_location.dart';

/// What the words of marks said of where they are, by mark.
typedef MarkPlacements = Map<AnnotationMark, MarkPlacement>;

/// A bookmark of a book, and the line of the book it is on.
typedef EpubBookmark = ({int line, AnnotationMark mark});

/// The lines of [document] that [marks] point at, with a passage's
/// characters, ascending; a mark in a chapter the book no longer has points
/// at none, and nor does one whose words are not in its chapter any more.
List<BlockMark> epubBlockMarks(
  EpubDocument document,
  List<AnnotationMark> marks, {
  MarkPlacements placed = const {},
}) => [
  for (final (:line, :mark, :chars) in _placed(document, marks, placed))
    if (!mark.isBookmark) (line: line, chars: chars, highlight: mark.highlight),
]..sort((a, b) => a.line.compareTo(b.line));

/// The bookmarks among [marks], in the order of the book; one in a chapter
/// [document] no longer has is on no line, and left out.
List<EpubBookmark> epubBookmarks(
  EpubDocument document,
  List<AnnotationMark> marks, {
  MarkPlacements placed = const {},
}) {
  final found = [
    for (final (:line, :mark, chars: _) in _placed(document, marks, placed))
      if (mark.isBookmark) (line: line, mark: mark),
  ];
  // Two on one line keep the order of their notes, which a sort does not.
  final order = [for (var i = 0; i < found.length; i++) i]
    ..sort((a, b) {
      final byLine = found[a].line.compareTo(found[b].line);
      return byLine == 0 ? a.compareTo(b) : byLine;
    });
  return [for (final i in order) found[i]];
}

/// The block marks of a book, kept until its marks change (#1306).
///
/// Placing a book's marks is a pass over all of them; the pane asks for
/// them on every build (a sentence read aloud, a step of the text-size
/// slider), so the answer is kept for the document and the marks list
/// it was made from, and made again only when either is another.
///
/// The marks that name characters are looked at once, on another isolate
/// (#1536): the ones whose words are where they say stay as they are, and
/// the answer is made again, and [onPlaced] called, only when some were not.
final class EpubBlockMarksCache {
  /// A cache that calls [onPlaced] when the words of marks moved some.
  new({this.onPlaced});

  /// Called when marks were found elsewhere, or not at all.
  final void Function()? onPlaced;

  EpubDocument? _document;
  List<AnnotationMark>? _marks;
  List<BlockMark> _blocks = const [];
  List<EpubBookmark> _bookmarks = const [];
  MarkPlacements _placed = {};
  final Set<AnnotationMark> _asked = {};
  bool _disposed = false;

  /// What is known of where the marks' words are.
  MarkPlacements get placed => _placed;

  /// The block marks of [marks] in [document], ascending by line.
  List<BlockMark> of(EpubDocument document, List<AnnotationMark> marks) {
    if (!identical(document, _document)) {
      _placed = {};
      _asked.clear();
    }
    if (!identical(document, _document) || !identical(marks, _marks)) {
      _place(document, marks);
      _document = document;
      _marks = marks;
      _look(document, marks);
    }
    return _blocks;
  }

  /// The bookmarks among [marks], in the order of [document]: the same list
  /// until one of them is another, or somewhere else.
  List<EpubBookmark> bookmarksOf(
    EpubDocument document,
    List<AnnotationMark> marks,
  ) {
    of(document, marks);
    return _bookmarks;
  }

  void _place(EpubDocument document, List<AnnotationMark> marks) {
    _blocks = epubBlockMarks(document, marks, placed: _placed);
    final bookmarks = epubBookmarks(document, marks, placed: _placed);
    if (!listEquals(bookmarks, _bookmarks)) _bookmarks = bookmarks;
  }

  /// The place a link of a companion goes to: [linked], or where the words
  /// of the mark that has that place are.
  EpubLocation followed(EpubLocation linked, List<AnnotationMark> marks) {
    for (final mark in marks) {
      if (mark.place != linked) continue;
      final at = _placed[mark];
      if (at != null && at.placing == MarkPlacing.found) {
        return EpubLocation(
          chapter: linked.chapter,
          line: at.line,
          fraction: linked.fraction,
          chars: at.chars,
        );
      }
    }
    return linked;
  }

  /// The [marks] of [document] that point at its lines [start]..[end], the
  /// end excluded: a paragraph's annotations.
  List<AnnotationMark> between(
    EpubDocument document,
    List<AnnotationMark> marks,
    int start,
    int end,
  ) => epubMarksBetween(document, marks, start, end, placed: _placed);

  /// Lets go: an answer that comes after is dropped.
  void dispose() => _disposed = true;

  void _look(EpubDocument document, List<AnnotationMark> marks) {
    final fresh = [
      for (final mark in marks)
        if (!_asked.contains(mark)) mark,
    ];
    final probes = probesFor(document, fresh);
    if (probes.isEmpty) return;
    _asked.addAll(fresh);
    unawaited(
      placeMarksOffUi(document.markdown, probes).then((found) {
        if (_disposed || !identical(document, _document) || found.isEmpty) {
          return;
        }
        _placed = {
          ..._placed,
          for (final MapEntry(:key, :value) in found.entries) fresh[key]: value,
        };
        _place(document, _marks ?? marks);
        onPlaced?.call();
      }),
    );
  }
}

/// The [marks] of [document] that point at its lines [start]..[end], the
/// end excluded: a paragraph's annotations and highlights, not its bookmarks,
/// which say nothing of it.
List<AnnotationMark> epubMarksBetween(
  EpubDocument document,
  List<AnnotationMark> marks,
  int start,
  int end, {
  MarkPlacements placed = const {},
}) => [
  for (final (:line, :mark, chars: _) in _placed(document, marks, placed))
    if (!mark.isBookmark && line >= start && line < end) mark,
];

Iterable<({int line, AnnotationMark mark, ({int start, int end})? chars})>
_placed(
  EpubDocument document,
  List<AnnotationMark> marks,
  MarkPlacements placed,
) sync* {
  for (final mark in marks) {
    if (mark.place case final EpubLocation place) {
      final at = placed[mark];
      if (at?.placing == MarkPlacing.lost && !mark.isBookmark) continue;
      final found = at?.placing == MarkPlacing.found;
      final line = document.lineOfLocation(
        found ? EpubLocation(chapter: place.chapter, line: at!.line) : place,
      );
      if (line != null) {
        yield (line: line, mark: mark, chars: found ? at!.chars : place.chars);
      }
    }
  }
}

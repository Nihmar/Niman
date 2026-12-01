/// What the overview ruler draws, a pixel row of its track at a time (#1402).
///
/// The ruler marks lines, and a note has far more of them than the track has
/// pixels, so it is asked the other way round: which marks fall in the lines
/// a pixel row stands for. That costs the track's height — a few thousand
/// questions, each a binary search — whatever the number of matches, errors
/// or lines. A mark is placed by its row, not by its pixel height: row *r* of
/// the *R* the view shows (a folded section takes none) stands at *r / R* of
/// the track, so a note whose lines are all as tall is marked where its
/// scrollbar's thumb would be, and one with tall headings or wrapped
/// paragraphs a little off it.
library;

import 'dart:typed_data';

import 'package:niman/src/markdown/edit/sorted_search.dart';

/// What a mark on the ruler says.
enum RulerKind {
  /// A heading.
  heading,

  /// A word the spelling flags.
  spelling,

  /// A match of the find bar.
  find,

  /// The match the find bar is on.
  currentFind,

  /// The caret's line.
  caret;

  /// The bit that stands for this kind in a pixel row's mask.
  int get bit => 1 << index;
}

/// Whether a layer has a mark among the lines `[from, to)`.
typedef RulerLines = bool Function(int from, int to);

/// The kinds of mark on each of [height] pixel rows of the track, as a mask of
/// [RulerKind.bit]s.
///
/// The note shows [rows] rows over [lines] lines, and [lineOfRow] says which
/// line a row draws. Each row belongs to one pixel row — the one it falls
/// in — and a line hidden under a folded heading belongs to the heading's.
Uint8List rulerPixels({
  required int height,
  required int rows,
  required int lines,
  required int Function(int row) lineOfRow,
  required Map<RulerKind, RulerLines> layers,
}) {
  final out = Uint8List(height < 0 ? 0 : height);
  if (height <= 0 || rows <= 0 || lines <= 0) return out;
  for (var pixel = 0; pixel < height; pixel++) {
    final first = _ceilDiv(pixel * rows, height);
    final end = _ceilDiv((pixel + 1) * rows, height);
    // A pixel row with no row of its own: the note has fewer rows than the
    // track has pixels.
    if (first >= end) continue;
    final from = lineOfRow(first);
    final to = end >= rows ? lines : lineOfRow(end);
    var mask = 0;
    for (final MapEntry(key: kind, value: any) in layers.entries) {
      if (any(from, to)) mask |= kind.bit;
    }
    out[pixel] = mask;
  }
  return out;
}

int _ceilDiv(int a, int b) => (a + b - 1) ~/ b;

/// Whether the ascending [sorted] holds a line of `[from, to)`.
bool anyLineIn(List<int> sorted, int from, int to) {
  final at = lowerBound(sorted, from);
  return at < sorted.length && sorted[at] < to;
}

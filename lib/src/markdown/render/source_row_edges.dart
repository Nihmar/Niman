import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:niman/src/markdown/edit/caret_motion.dart';
import 'package:niman/src/markdown/source_buffer.dart';

/// Where Home and End go on a wrapped line: the edges of the visual row the
/// caret is drawn on, asked of the paragraph that drew it (#1390).
///
/// A row is a run of the line's characters, contiguous in the text whatever
/// their direction, so it is found by asking which row each character is
/// drawn on and bisecting — a handful of questions for a line of any length,
/// and no layout of its own.
final class SourceRowEdges {
  /// The row edges of the view's [_buffer], read off the paragraphs.
  new({
    required this._buffer,
    required this._paragraphAt,
    required this._unwrapped,
    required this._upstream,
  });

  /// The note the view draws.
  final SourceBuffer Function() _buffer;

  /// The paragraph of a line, when a frame has built it.
  final RenderParagraph? Function(int line) _paragraphAt;

  /// Whether a line is one whose rows are not a paragraph's — a table's
  /// cells, which keep their own rules.
  final bool Function(int line) _unwrapped;

  /// Whether the caret is drawn at the end of the row before its offset.
  final bool Function() _upstream;

  /// Where [motion], [CaretMotion.rowTextStart] or [CaretMotion.rowEnd],
  /// takes a caret at [offset]: the edge of its row, and whether the caret
  /// is to be drawn at the end of that row rather than the start of the
  /// next one.
  ///
  /// Null when the press is the line's own: the caret is at the edge of its
  /// row already — or Home is on the line's first row, where the line's
  /// smart start is the row's — or the layout cannot say.
  ({int offset, bool upstream})? edge(CaretMotion motion, int offset) {
    if (motion != CaretMotion.rowTextStart && motion != CaretMotion.rowEnd) {
      return null;
    }
    final buffer = _buffer();
    final at = offset.clamp(0, buffer.length);
    final line = buffer.lineOf(at);
    final paragraph = _paragraphAt(line);
    if (paragraph == null ||
        !paragraph.attached ||
        !paragraph.hasSize ||
        _unwrapped(line)) {
      return null;
    }
    final length = buffer.lineLengthAt(line);
    if (paragraph.text.toPlainText().length != length) return null;
    final local = at - buffer.offsetOfLine(line);
    final upstream = _upstream();
    final row = _rowOf(paragraph, length, local: local, upstream: upstream);
    if (row == null) return null;
    final (start, end) = row;
    if (motion == CaretMotion.rowTextStart) {
      // On the first row the line's own Home is the row's; on a later one
      // the first press is the row's start and the second the line's.
      if (start == 0 || (local == start && !upstream)) return null;
      return (offset: buffer.offsetOfLine(line) + start, upstream: false);
    }
    if (end >= length || (local == end && upstream)) return null;
    return (offset: buffer.offsetOfLine(line) + end, upstream: true);
  }

  /// The characters `[start, end)` of the row of [paragraph] the caret at
  /// [local] is drawn on — the one before it with [upstream] — or null when
  /// a character has no box to ask.
  static (int, int)? _rowOf(
    RenderParagraph paragraph,
    int length, {
    required int local,
    required bool upstream,
  }) {
    if (length == 0) return null;
    final probe = upstream && local > 0
        ? local - 1
        : local.clamp(0, length - 1);
    final own = _boxOf(paragraph, probe);
    if (own == null) return null;
    var failed = false;
    // A character's row is told by the middle of its box, which no row's
    // edge decides: above the caret's row, or below it.
    bool above(int at) {
      final box = _boxOf(paragraph, at);
      failed |= box == null;
      return box != null && box.center.dy < own.top;
    }

    bool below(int at) {
      final box = _boxOf(paragraph, at);
      failed |= box == null;
      return box != null && box.center.dy > own.bottom;
    }

    var low = 0;
    var high = probe;
    while (low < high) {
      final middle = (low + high) >> 1;
      if (above(middle)) {
        low = middle + 1;
      } else {
        high = middle;
      }
    }
    final start = low;
    low = probe;
    high = length - 1;
    while (low < high) {
      final middle = (low + high + 1) >> 1;
      if (below(middle)) {
        high = middle - 1;
      } else {
        low = middle;
      }
    }
    return failed ? null : (start, low + 1);
  }

  /// The box of character [at], as tall as its row.
  static Rect? _boxOf(RenderParagraph paragraph, int at) {
    final boxes = paragraph.getBoxesForSelection(
      TextSelection(baseOffset: at, extentOffset: at + 1),
      boxHeightStyle: ui.BoxHeightStyle.max,
    );
    return boxes.isEmpty ? null : boxes.first.toRect();
  }
}

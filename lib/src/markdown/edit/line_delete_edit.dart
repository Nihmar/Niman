import 'dart:math' as math;

import 'package:niman/src/markdown/edit/line_edit.dart';
import 'package:niman/src/markdown/edit/selection_model.dart';
import 'package:niman/src/markdown/source_buffer.dart';

/// The edit that deletes the lines [selection] touches in [buffer], line
/// breaks and all, or null for a note with nothing in it. A folded heading
/// goes with its section ([folded]); a selection that ends at the start of a
/// line leaves that line alone.
///
/// The caret lands on the line that took the place of the last one deleted,
/// in the column it was in, or on the new last line when it was the last one
/// that went — whose break before it goes too, so the note does not gain an
/// empty line at its end.
LineEdit? deleteLinesEdit(
  SourceBuffer buffer,
  SelectionModel selection, {
  FoldedLines? folded,
}) {
  final at = selection.clampTo(buffer.length);
  final touched = touchedWithFolds(buffer, at, folded);
  final column = at.extent - buffer.offsetOfLine(buffer.lineOf(at.extent));
  final int start;
  final int end;
  final int caret;
  if (touched.last + 1 < buffer.lineCount) {
    start = buffer.offsetOfLine(touched.first);
    end = buffer.offsetOfLine(touched.last + 1);
    caret = start + math.min(column, buffer.lineLengthAt(touched.last + 1));
  } else if (touched.first > 0) {
    final above = touched.first - 1;
    start = buffer.offsetOfLine(above) + buffer.lineLengthAt(above);
    end = buffer.length;
    caret =
        buffer.offsetOfLine(above) +
        math.min(column, buffer.lineLengthAt(above));
  } else {
    start = 0;
    end = buffer.length;
    caret = 0;
  }
  if (start == end) return null;
  return LineEdit(
    start: start,
    end: end,
    text: '',
    selection: SelectionModel.at(caret),
  );
}

/// The selection that takes the whole lines [selection] touches, their line
/// breaks with them (the way a triple click does), or — when it already is
/// exactly that — one line more, so pressing it again goes on down the note.
/// Null when there is no line left to add.
SelectionModel? selectLineSelection(
  SourceBuffer buffer,
  SelectionModel selection,
) {
  final at = selection.clampTo(buffer.length);
  final touched = touchedWithFolds(buffer, at, null);
  final start = buffer.offsetOfLine(touched.first);
  var last = touched.last;
  final whole = at.start == start && at.end == _lineEnd(buffer, last);
  if (whole) {
    if (last + 1 >= buffer.lineCount) return null;
    last++;
  }
  return SelectionModel(anchor: start, extent: _lineEnd(buffer, last));
}

/// Where the lines through [line] end, their last line break included: the
/// start of the line after, or the note's end.
int _lineEnd(SourceBuffer buffer, int line) =>
    line + 1 < buffer.lineCount ? buffer.offsetOfLine(line + 1) : buffer.length;

import 'package:niman/src/editor/touched_lines.dart';
import 'package:niman/src/markdown/edit/line_edit.dart';
import 'package:niman/src/markdown/edit/selection_model.dart';
import 'package:niman/src/markdown/source_buffer.dart';
import 'package:niman/src/markdown/table/table_edits.dart';

/// The edit that sorts the lines [selection] touches in [buffer] (#1392), A to
/// Z or ([descending]) Z to A, or null for fewer than two lines or lines that
/// already are in order.
///
/// The comparison is the one a table's column is sorted by
/// (`TableEdits.compareCells`): numbers as numbers, the rest without regard to
/// case, and lines that tie keep the order they had. The line breaks stay where
/// they were in the note, so the last line of a note that does not end with one
/// is still the last. The sorted lines are selected.
LineEdit? sortLinesEdit(
  SourceBuffer buffer,
  SelectionModel selection, {
  required bool descending,
}) {
  final at = selection.clampTo(buffer.length);
  final touched = touchedBufferLines(buffer, at);
  final count = touched.last - touched.first + 1;
  if (count < 2) return null;
  final lines = <String>[
    for (var line = touched.first; line <= touched.last; line++)
      buffer.lineAt(line),
  ];
  final order = <int>[for (var index = 0; index < count; index++) index]
    ..sort((a, b) {
      final by = TableEdits.compareCells(lines[a], lines[b]);
      if (by != 0) return descending ? -by : by;
      return a.compareTo(b);
    });
  final text = StringBuffer();
  for (var slot = 0; slot < count; slot++) {
    text.write(lines[order[slot]]);
    if (slot < count - 1) text.write(buffer.terminatorAt(touched.first + slot));
  }
  final start = buffer.offsetOfLine(touched.first);
  return lineReplacement(
    buffer,
    start: start,
    end: buffer.offsetOfLine(touched.last) + buffer.lineLengthAt(touched.last),
    text: text.toString(),
    selection: SelectionModel(anchor: start, extent: start + text.length),
  );
}

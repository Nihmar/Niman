import 'package:niman/src/editor/list_row.dart';
import 'package:niman/src/editor/touched_lines.dart';
import 'package:niman/src/markdown/edit/line_edit.dart';
import 'package:niman/src/markdown/edit/selection_model.dart';
import 'package:niman/src/markdown/source_buffer.dart';

/// The edit that joins the lines [selection] touches into one (#1392), or the
/// caret's line and the next when it is one line, or null on the last line.
///
/// The lines are joined with one space. What opens each line after the first
/// is left out — its quote marks, its list marker and task box — since it is
/// the first line's text that goes on, and a line with nothing after them adds
/// nothing, not even a space. The first line keeps its own opening, and loses
/// the spaces it ended with. The caret goes to the join. Only the lines joined
/// are read.
LineEdit? joinLinesEdit(SourceBuffer buffer, SelectionModel selection) {
  final at = selection.clampTo(buffer.length);
  final touched = touchedBufferLines(buffer, at);
  final first = touched.first;
  var last = touched.last;
  if (first == last) {
    if (last + 1 >= buffer.lineCount) return null;
    last++;
  }
  final head = buffer.lineAt(first).trimRight();
  final text = StringBuffer();
  var spaced = head.isNotEmpty;
  for (var line = first + 1; line <= last; line++) {
    final piece = _content(buffer.lineAt(line));
    if (piece.isEmpty) continue;
    if (spaced) text.write(' ');
    text.write(piece);
    spaced = true;
  }
  final start = buffer.offsetOfLine(first) + head.length;
  return lineReplacement(
    buffer,
    start: start,
    end: buffer.offsetOfLine(last) + buffer.lineLengthAt(last),
    text: text.toString(),
    selection: SelectionModel.at(start),
  );
}

/// What a line says, without the quote marks, the list marker and the task box
/// that open it, and without the spaces around it.
String _content(String line) {
  final row = ListRow(line);
  final head = row.head;
  return (head == null ? row.body : head.content).trim();
}

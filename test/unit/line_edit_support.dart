// Helpers for the tests of the line commands: a note written with `|` where
// the caret or the selection's ends are, the edit applied the way the surface
// applies it, and the note read back with the marks put again.
import 'package:niman/src/markdown/edit/line_edit.dart';
import 'package:niman/src/markdown/edit/selection_model.dart';
import 'package:niman/src/markdown/source_buffer.dart';

/// Where the `|` marks of [marked] are, and the note without them: one mark is
/// a caret, two a selection from the first to the second.
({String text, SelectionModel selection}) readMarked(String marked) {
  final marks = <int>[];
  var removed = 0;
  for (var at = 0; at < marked.length; at++) {
    if (marked[at] == '|') marks.add(at - removed++);
  }
  return (
    text: marked.replaceAll('|', ''),
    selection: SelectionModel(anchor: marks.first, extent: marks.last),
  );
}

/// [text] with `|` where [selection] has its ends.
String markSelection(String text, SelectionModel selection) {
  final at = <int>{selection.anchor, selection.extent}.toList()..sort();
  var marked = text;
  for (var n = at.length - 1; n >= 0; n--) {
    marked = marked.replaceRange(at[n], at[n], '|');
  }
  return marked;
}

/// What [command] makes of [marked]: the note and the selection after it,
/// marked again, or null when there is no edit. The edit goes through a
/// buffer as the surface applies it.
String? pressMarked(
  String marked,
  LineEdit? Function(SourceBuffer buffer, SelectionModel selection) command,
) {
  final read = readMarked(marked);
  final buffer = SourceBuffer.fromText(read.text);
  final edit = command(buffer, read.selection);
  if (edit == null) return null;
  buffer.replaceRange(edit.start, edit.end, edit.text, verbatim: edit.verbatim);
  return markSelection(buffer.text, edit.selection);
}

/// [FoldedLines] for a note whose hidden ranges are [ranges].
FoldedLines foldedRanges(List<(int, int)> ranges) => (line) {
  for (final (start, end) in ranges) {
    if (line >= start && line < end) return (start: start, end: end);
  }
  return null;
};

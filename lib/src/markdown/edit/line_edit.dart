import 'dart:math' as math;

import 'package:niman/src/editor/touched_lines.dart';
import 'package:niman/src/markdown/edit/selection_model.dart';
import 'package:niman/src/markdown/source_buffer.dart';

/// The lines a folded heading hides: the hidden range `[start, end)` that
/// holds a line, or null when the line is shown.
typedef FoldedLines = ({int start, int end})? Function(int line);

/// Lines `[count]` of the note that stood at `from` and now stand at `to`:
/// where a view carries the folds of the lines an edit moved.
typedef LineCarry = ({int from, int count, int to});

/// What a line command does to a note: replace `[start, end)` with `text`,
/// and put the selection on `selection`.
///
/// One replacement, so one undo step however many lines it moves; the text
/// keeps the line endings it was built with ([verbatim]) unless the edit says
/// the note's own are to be written.
final class LineEdit {
  /// An edit replacing `[start, end)` with [text].
  const new({
    required this.start,
    required this.end,
    required this.text,
    required this.selection,
    this.verbatim = true,
    this.carried = const <LineCarry>[],
  });

  /// Where the replaced range starts.
  final int start;

  /// Where it ends.
  final int end;

  /// What takes its place.
  final String text;

  /// The selection after the edit.
  final SelectionModel selection;

  /// Whether [text] keeps its own line endings, rather than being written in
  /// the note's.
  final bool verbatim;

  /// The lines whose folds follow them, as they stand before the edit.
  final List<LineCarry> carried;
}

/// The first and the last line the selection touches in [buffer], the last
/// one carried through the folded section it ends on: a folded heading is its
/// section, and a command that takes the heading takes what it hides.
///
/// A selection that ends at the start of a line does not touch that line
/// ([touchedBufferLines]).
({int first, int last}) touchedWithFolds(
  SourceBuffer buffer,
  SelectionModel selection,
  FoldedLines? folded,
) {
  final touched = touchedBufferLines(buffer, selection);
  return (first: touched.first, last: sectionEnd(buffer, touched.last, folded));
}

/// [line], or the last line of the folded section that starts after it.
int sectionEnd(SourceBuffer buffer, int line, FoldedLines? folded) {
  if (folded == null) return line;
  var last = line;
  while (last + 1 < buffer.lineCount) {
    final hidden = folded(last + 1);
    if (hidden == null || hidden.end <= last + 1) break;
    last = math.min(hidden.end, buffer.lineCount) - 1;
  }
  return last;
}

/// The edit that makes `[start, end)` of [buffer] say [text], cut down to the
/// stretch that really differs: what the history keeps and the colours read
/// again is that, not the lines either side that came out the same. Null when
/// the text is already as it should be.
///
/// The cut never falls inside a `\r\n` or a surrogate pair, which are one
/// character to everything above the buffer.
LineEdit? lineReplacement(
  SourceBuffer buffer, {
  required int start,
  required int end,
  required String text,
  required SelectionModel selection,
  bool verbatim = true,
  List<LineCarry> carried = const <LineCarry>[],
}) {
  final old = buffer.substring(start, end);
  var head = 0;
  final common = math.min(old.length, text.length);
  while (head < common && old.codeUnitAt(head) == text.codeUnitAt(head)) {
    head++;
  }
  if (head > 0 && head <= common && _splitsPair(old, text, head)) head--;
  var tail = 0;
  final room = common - head;
  while (tail < room &&
      old.codeUnitAt(old.length - 1 - tail) ==
          text.codeUnitAt(text.length - 1 - tail)) {
    tail++;
  }
  if (tail > 0 && _splitsSuffix(old, text, tail)) tail--;
  if (head == old.length && head == text.length) return null;
  return LineEdit(
    start: start + head,
    end: end - tail,
    text: text.substring(head, text.length - tail),
    selection: selection,
    verbatim: verbatim,
    carried: carried,
  );
}

/// Whether cutting [old] and [text] after [head] units would split a `\r\n`
/// or a surrogate pair of either.
bool _splitsPair(String old, String text, int head) {
  final before = old.codeUnitAt(head - 1);
  if (before >= 0xD800 && before <= 0xDBFF) return true;
  if (before != 0x0D) return false;
  return (head < old.length && old.codeUnitAt(head) == 0x0A) ||
      (head < text.length && text.codeUnitAt(head) == 0x0A);
}

/// Whether keeping the last [tail] units of [old] and [text] as the common
/// end would start it in the middle of a CRLF or a surrogate pair, on either
/// side.
bool _splitsSuffix(String old, String text, int tail) {
  final at = old.length - tail;
  final unit = old.codeUnitAt(at);
  if (unit >= 0xDC00 && unit <= 0xDFFF) return true;
  if (unit != 0x0A) return false;
  return (at > 0 && old.codeUnitAt(at - 1) == 0x0D) ||
      (text.length > tail && text.codeUnitAt(text.length - tail - 1) == 0x0D);
}

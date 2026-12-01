import 'package:niman/src/editor/list_row.dart';
import 'package:niman/src/editor/list_tree.dart';
import 'package:niman/src/editor/list_window.dart';
import 'package:niman/src/markdown/edit/enter_edit.dart';
import 'package:niman/src/markdown/edit/item_continuation.dart';
import 'package:niman/src/markdown/edit/line_edit.dart';
import 'package:niman/src/markdown/edit/numbered_enter.dart';
import 'package:niman/src/markdown/edit/selection_model.dart';
import 'package:niman/src/markdown/source_buffer.dart';

/// How many lines below the item the first read holds.
const int _firstRead = 32;

/// The edit that opens a new line below the last line [selection] touches in
/// [buffer] (or, with [below] false, above the first), whatever the caret
/// stands on in it: the line is opened as Enter at its end opens it, so a list
/// item or a quote line starts the next one with its marks (`enterEdit`) — an
/// empty item included, which Enter would end the list on and this goes on
/// with. A folded heading is passed whole ([folded]).
///
/// Above, a numbered item's new neighbour takes its number and the items that
/// counted on from it are one up, as below. [plain] false is for a line of
/// code, maths or the frontmatter, where there are no marks and the new line
/// is empty.
LineEdit? insertLineEdit(
  SourceBuffer buffer,
  SelectionModel selection, {
  required bool below,
  required int indentWidth,
  bool plain = true,
  FoldedLines? folded,
}) {
  final at = selection.clampTo(buffer.length);
  final touched = touchedWithFolds(buffer, at, folded);
  return below
      ? _below(buffer, touched.last, indentWidth, plain)
      : _above(buffer, touched.first, plain);
}

LineEdit _below(SourceBuffer buffer, int line, int indentWidth, bool plain) {
  final end = buffer.offsetOfLine(line) + buffer.lineLengthAt(line);
  final eol = _eolOf(buffer, line);
  final enter = plain ? enterEdit(buffer, end, indentWidth: indentWidth) : null;
  if (enter != null && enter.start == end) {
    final text = enter.verbatim ? enter.text : enter.text.replaceAll('\n', eol);
    return LineEdit(
      start: enter.start,
      end: enter.end,
      text: text,
      selection: enter.caret ?? SelectionModel.at(enter.start + text.length),
    );
  }
  // An empty item or an empty quote line: Enter leaves the list or the
  // quote, which is not what a line opened below one asks for.
  final prefix = enter == null ? '' : _carried(ListRow(buffer.lineAt(line)));
  return LineEdit(
    start: end,
    end: end,
    text: '$eol$prefix',
    selection: SelectionModel.at(end + eol.length + prefix.length),
  );
}

LineEdit _above(SourceBuffer buffer, int line, bool plain) {
  final start = buffer.offsetOfLine(line);
  final eol = _eolOf(buffer, line);
  final row = ListRow(buffer.lineAt(line));
  final head = row.head;
  final prefix = !plain
      ? ''
      : head == null
      ? _quoted(row) + _inside(buffer, line, row)
      : '${row.marks}${head.indent}${head.marker} ${head.box ? '[ ] ' : ''}';
  if (plain && head?.number != null) {
    final renumbered = _numberedAbove(buffer, line, '$prefix$eol');
    if (renumbered != null) return renumbered;
  }
  return LineEdit(
    start: start,
    end: start,
    text: '$prefix$eol',
    selection: SelectionModel.at(start + prefix.length),
  );
}

/// What a line opened next to [row] starts with: its quote marks and, for a
/// list item, its marker as the next item has it.
String _carried(ListRow row) {
  final head = row.head;
  if (head != null) return '${row.marks}${head.continuation}';
  return _quoted(row);
}

/// [row]'s quote marks, with the space that separates them from the text.
String _quoted(ListRow row) {
  final marks = row.marks;
  return marks.isEmpty || marks.endsWith(' ') ? marks : '$marks ';
}

/// The indent of a line that goes on the text of a list item, or nothing.
String _inside(SourceBuffer buffer, int line, ListRow row) {
  if (row.blank || row.indent == 0) return '';
  return ' ' * (continuationIndent(buffer, line, row) ?? 0);
}

/// The line break of [line]: its own, or the note's where it has none.
String _eolOf(SourceBuffer buffer, int line) {
  final own = buffer.terminatorAt(line);
  return own.isEmpty ? buffer.eol : own;
}

/// A new item written above the numbered item on [line] ([opening] is its
/// text and the line break after it), the item and the siblings that counted
/// on from it one number up. Null when the line is no numbered item.
///
/// Reads what `numberedEnter` reads: a few lines below the item, and twice as
/// many for as long as the run of siblings goes on past what was read.
LineEdit? _numberedAbove(SourceBuffer buffer, int line, String opening) {
  var reach = _firstRead;
  int? top;
  while (true) {
    final window = listIndentWindowBelow(
      buffer.lineAt,
      buffer.lineCount,
      line,
      line,
      below: reach,
      top: top,
    );
    top = window.first;
    final rows = [
      for (var at = window.first; at <= window.last; at++)
        ListRow(buffer.lineAt(at)),
    ];
    final index = line - window.first;
    final head = rows[index].head;
    if (head == null || head.number == null) return null;
    final counting = ListTree(rows).countingAfter(index);
    if (counting.open && !window.complete) {
      reach *= 2;
      continue;
    }
    final text = StringBuffer(opening)
      ..write(renumberedLine(rows[index], head.markerFor(head.number! + 1)));
    var expected = head.number!;
    var next = 0;
    final lastRow = counting.run.isEmpty ? index : counting.run.last;
    for (var at = index + 1; at <= lastRow; at++) {
      text.write(buffer.terminatorAt(window.first + at - 1));
      if (counting.run[next] == at) {
        expected += 1;
        text.write(
          renumberedLine(rows[at], rows[at].head!.markerFor(expected + 1)),
        );
        next++;
      } else {
        text.write(buffer.lineAt(window.first + at));
      }
    }
    final last = window.first + lastRow;
    final start = buffer.offsetOfLine(line);
    return lineReplacement(
      buffer,
      start: start,
      end: buffer.offsetOfLine(last) + buffer.lineLengthAt(last),
      text: text.toString(),
      selection: SelectionModel.at(
        start + opening.length - _eolOf(buffer, line).length,
      ),
    );
  }
}

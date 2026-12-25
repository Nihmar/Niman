/// The moves of a manuscript's chapters (#1592), each a function from the
/// note's text to the new one.
///
/// A chapter goes with everything under its heading and with the blank lines
/// that set it off, so the file has the same lines after a move as before. The
/// scenes are moved as a board's cards are (`kanban/card_edits.dart`).
library;

import 'package:niman/src/kanban/board_edit_scope.dart';

/// [text] with chapter [from] moved next to chapter [to]: before it, or after
/// it with [after]. It is then in the part [to] is in.
String moveChapter(String text, int from, int to, {bool after = false}) {
  return editBoard(text, (board, lines) {
    final columns = board.columns;
    RangeError.checkValidIndex(from, columns, 'from');
    RangeError.checkValidIndex(to, columns, 'to');
    if (from == to) return false;
    final moved = columns[from];
    final start = moved.headingLine;
    final end = moved.insertLine;
    bool blank(int line) =>
        line >= 0 && line < board.contentEnd && lines[line].trim().isEmpty;
    // The blank lines under it, or over it for the last of the file.
    var below = end;
    while (blank(below)) {
      below++;
    }
    var above = start;
    if (below == end) {
      while (blank(above - 1)) {
        above--;
      }
    }
    final chapter = lines.sublist(start, end);
    final gap = [...lines.sublist(above, start), ...lines.sublist(end, below)];
    final target = columns[to];
    var at = after ? target.insertLine : target.headingLine;
    if (at >= above && at <= below) {
      // Between its own blank lines: it is there already, unless a part
      // starts in between, which is outside of [above] and [below].
      return false;
    }
    lines.removeRange(above, below);
    if (at > above) at -= below - above;
    lines.insertAll(at, after ? [...gap, ...chapter] : [...chapter, ...gap]);
    return true;
  });
}

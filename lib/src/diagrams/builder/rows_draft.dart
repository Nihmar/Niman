/// What the drafts that are one list of rows share (#1585): a mind map, a
/// Gantt chart and a timeline.
library;

import 'package:niman/src/diagrams/builder/diagram_draft.dart';
import 'package:niman/src/diagrams/builder/draft_part.dart';

/// A draft edited as one list: what the forms, the drawing and the history
/// ask of it is asked by a row's place.
abstract base class RowsDraft implements DiagramDraft {
  /// Const for subclasses.
  const new();

  /// The rows, in the order they are written.
  List<Object> get rows;

  /// The title over the drawing, or null; a kind that has none stays null.
  String? get title => null;

  /// Whether the kind has a title at all.
  bool get hasTitle => true;

  /// This draft with [title], empty for none.
  RowsDraft withTitle(String title);

  /// The row [part] is, or null when it is none of them.
  int? rowOf(DraftPart part) => switch (part) {
    DraftRow(:final index) when index >= 0 && index < rows.length => index,
    _ => null,
  };

  /// The text of the row at [index], or null when it has none to type.
  String? textAt(int index);

  /// This draft with the text of the row at [index] made [text].
  RowsDraft withTextAt(int index, String text);

  /// This draft without the row at [index]; itself when that one stays.
  RowsDraft removeRow(int index);

  /// This draft with the row at [from], and what goes with it, moved to
  /// where [to] is once it is lifted out; itself when it cannot go there.
  RowsDraft moveRow(int from, int to);

  /// This draft with the row at [index] past its neighbour, before it or
  /// [after] it: the menu's way of moving.
  RowsDraft stepRow(int index, {required bool after}) {
    final to = after ? index + 1 : index - 1;
    return to < 0 || to >= rows.length ? this : moveRow(index, to);
  }
}

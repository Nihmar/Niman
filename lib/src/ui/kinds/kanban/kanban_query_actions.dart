import 'package:flutter/widgets.dart';
import 'package:niman/src/kanban/kanban_settings.dart';
import 'package:niman/src/kanban/query_column.dart';
import 'package:niman/src/kanban/query_note.dart';
import 'package:niman/src/ui/kinds/kanban/kanban_edits.dart';

/// What the cards and columns of a board over a tag query share (#1489): the
/// columns on screen, the settings of the board's frontmatter, the edits of
/// that frontmatter, and what a card does — open its note, move to a column.
final class KanbanQueryActions {
  /// The actions of the board whose columns are [columns].
  const new({
    required this.columns,
    required this.settings,
    required this.edits,
    required this.open,
    required this.move,
  });

  /// The columns, the unsorted one first when there is one.
  final List<QueryColumn> columns;

  /// The limits and collapsed columns.
  final KanbanSettings settings;

  /// The edits of the board note's frontmatter.
  final KanbanEdits edits;

  /// Opens the note of a card.
  final void Function(BuildContext context, QueryNote note) open;

  /// Writes the board's field of the note of a card to the column's name.
  final void Function(QueryNote note, String column) move;

  /// The names of the columns a card can be moved to: the board's own
  /// columns, never the unsorted one.
  List<String> get targets => [
    for (final column in columns)
      if (!column.unsorted) column.name,
  ];

  /// The names of the columns a card of [column] can be moved to.
  List<String> targetsFrom(QueryColumn column) => [
    for (final name in targets)
      if (name != column.name) name,
  ];
}

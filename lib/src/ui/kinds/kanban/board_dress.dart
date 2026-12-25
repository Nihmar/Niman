import 'package:flutter/widgets.dart';
import 'package:niman/src/kanban/kanban_card.dart';
import 'package:niman/src/ui/kinds/kanban/kanban_places.dart';

/// What a board that is not a plain kanban changes of it (#1592): how a card
/// reads, what opening one does, what adding one is, and the words for them.
///
/// The Manuscript of a project is such a board. The moves, the drag, the keys
/// and the lines they rewrite are the kanban's.
abstract interface class BoardDress {
  /// What a card reads as.
  Widget face(BuildContext context, KanbanCard card, CardPos at);

  /// Opens the card [at]; false for one that is edited in its place.
  bool open(BuildContext context, CardPos at);

  /// Whether cards can be added.
  bool get canAdd;

  /// Adds a card called [title] at the end of [column].
  void add(BuildContext context, int column, String title);

  /// Puts what is dragged in from outside of the board, its place [from]
  /// among it, where it was dropped.
  void place(int from, CardPos to);

  /// What stands at the end of a column's name.
  Widget count(BuildContext context, int column);

  /// What stands under a column's name; null for nothing.
  Widget? under(BuildContext context, int column);

  /// Whether [column] can go a step to the left, or to the right.
  bool canMoveColumn(int column, {required bool right});

  /// Moves [column] a step.
  void stepColumn(int column, {required bool right});

  /// The words of the board.
  ({
    String addCard,
    String cardHint,
    String removeCard,
    String addColumn,
    String columnHint,
    String removeColumn,
  })
  get words;
}

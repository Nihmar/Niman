import 'package:flutter/material.dart';
import 'package:niman/src/kanban/query_column.dart';
import 'package:niman/src/kanban/query_note.dart';
import 'package:niman/src/ui/kinds/kanban/kanban_palette.dart';
import 'package:niman/src/ui/kinds/kanban/kanban_query_actions.dart';
import 'package:niman/src/ui/kinds/kanban/kanban_query_card.dart';

/// The cards of one column of a query board (#1489), in a list. With
/// [draggable] a card is picked up by a long press and dropped on another
/// column, which moves it there.
final class KanbanQueryCards extends StatelessWidget {
  /// The cards of [column].
  const new({
    required this.column,
    required this.actions,
    required this.draggable,
    super.key,
  });

  /// The column.
  final QueryColumn column;

  /// What a card does.
  final KanbanQueryActions actions;

  /// Whether a card can be dragged out of the list.
  final bool draggable;

  @override
  Widget build(BuildContext context) {
    final cards = column.cards;
    final targets = actions.targetsFrom(column);
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
      itemCount: cards.length,
      itemBuilder: (context, i) {
        final note = cards[i];
        final card = KanbanQueryCard(
          note: note,
          columnNames: targets,
          onOpen: () => actions.open(context, note),
          onMove: (name) => actions.move(note, name),
        );
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: draggable
              ? LongPressDraggable<QueryNote>(
                  data: note,
                  feedback: _Ghost(note: note),
                  childWhenDragging: Opacity(opacity: 0.35, child: card),
                  child: card,
                )
              : card,
        );
      },
    );
  }
}

/// The card as it follows the pointer.
final class _Ghost extends StatelessWidget {
  const new({required this.note});

  final QueryNote note;

  @override
  Widget build(BuildContext context) {
    final palette = KanbanPalette.of(context);
    return Material(
      color: palette.card,
      elevation: 6,
      borderRadius: BorderRadius.circular(10),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 260),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Text(note.title, maxLines: 2, overflow: TextOverflow.ellipsis),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:niman/src/kanban/query_note.dart';
import 'package:niman/src/ui/kinds/kanban/kanban_palette.dart';
import 'package:niman/src/ui/pointer_menu.dart';
import 'package:niman/src/ui/strings.dart';

/// A card of a board over a tag query (#1489): the note's title. A tap opens
/// the note; the ⋮ lists the columns it can be moved to, which is the move
/// for a phone and a screen reader, as the drag is for a pointer.
final class KanbanQueryCard extends StatelessWidget {
  /// The card of [note], movable to [columnNames] other than its own.
  const new({
    required this.note,
    required this.columnNames,
    required this.onOpen,
    required this.onMove,
    super.key,
  });

  /// The note.
  final QueryNote note;

  /// The columns the card can be moved to: every one but its own.
  final List<String> columnNames;

  /// Opens the note.
  final VoidCallback onOpen;

  /// Moves the card to the column of that name.
  final ValueChanged<String> onMove;

  @override
  Widget build(BuildContext context) {
    final palette = KanbanPalette.of(context);
    return Material(
      color: palette.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: palette.border),
      ),
      child: InkWell(
        key: Key('kanban-query-card-${note.path}'),
        borderRadius: BorderRadius.circular(10),
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 4, 0, 4),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  note.title,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
              PopupMenuButton<String>(
                key: Key('kanban-query-menu-${note.path}'),
                tooltip: AppStrings.kanbanCardActions,
                enabled: columnNames.isNotEmpty,
                icon: Icon(Icons.more_vert, size: 18, color: palette.muted),
                onSelected: onMove,
                itemBuilder: (context) => [
                  menuItem<String>(
                    context,
                    enabled: false,
                    child: Text(AppStrings.kanbanMoveTo),
                  ),
                  for (final name in columnNames)
                    menuItem<String>(
                      context,
                      key: Key('kanban-query-move-$name'),
                      value: name,
                      child: Text(name),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

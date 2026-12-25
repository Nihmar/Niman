import 'package:flutter/material.dart';
import 'package:niman/src/ui/pointer_menu.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/views/view_card.dart';
import 'package:niman/src/ui/views/view_table.dart';
import 'package:niman/src/views/view_answer.dart';

/// The notes of a `view` block as a board (#1599): a column for each value of
/// the field it groups by, side by side. A card is moved as on a board over a
/// tag — held and dropped on another column, or from its ⋮ — and moving it
/// writes the field in its note.
final class ViewColumns extends StatelessWidget {
  /// The columns of [answer].
  const new({
    required this.answer,
    required this.onOpen,
    required this.picture,
    required this.onMove,
    super.key,
  });

  /// The notes.
  final ViewAnswer answer;

  /// Opens the note at a path.
  final ValueChanged<String> onOpen;

  /// Finds a picture.
  final ViewPicture picture;

  /// Writes a value in the note of a row.
  final void Function(ViewRow row, String value) onMove;

  static const double _width = 220;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    padding: const EdgeInsets.all(12),
    child: IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (at, group) in answer.groups.indexed) ...[
            if (at > 0) const SizedBox(width: 10),
            _column(context, group),
          ],
        ],
      ),
    ),
  );

  Widget _column(BuildContext context, ViewGroup group) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return DragTarget<ViewRow>(
      onWillAcceptWithDetails: (details) =>
          group.name.isNotEmpty && !group.rows.contains(details.data),
      onAcceptWithDetails: (details) => onMove(details.data, group.value),
      builder: (context, hovering, _) => Container(
        key: Key('view-column-${group.name}'),
        width: _width,
        padding: const EdgeInsets.all(8),
        foregroundDecoration: hovering.isEmpty
            ? null
            : BoxDecoration(
                border: Border.all(color: scheme.primary, width: 2),
                borderRadius: BorderRadius.circular(12),
              ),
        decoration: BoxDecoration(
          color: scheme.surfaceContainer,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
              child: Text(
                '${group.name.isEmpty ? AppStrings.kanbanUnsorted : group.name}'
                ' · ${group.count}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelLarge,
              ),
            ),
            for (final row in group.rows)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _card(context, group, row),
              ),
          ],
        ),
      ),
    );
  }

  Widget _card(BuildContext context, ViewGroup group, ViewRow row) {
    // One of several values has no one place: moving it would lose the others.
    final movable = row.groups.length < 2;
    final card = ViewCard(
      row: row,
      answer: answer,
      onOpen: onOpen,
      picture: picture,
      trailing: PopupMenuButton<String>(
        key: Key('view-move-${row.path}'),
        tooltip: AppStrings.kanbanCardActions,
        enabled: movable,
        icon: const Icon(Icons.more_vert, size: 18),
        onSelected: (value) => onMove(row, value),
        itemBuilder: (context) => [
          menuItem<String>(
            context,
            enabled: false,
            child: Text(AppStrings.kanbanMoveTo),
          ),
          for (final other in answer.groups)
            if (other.name.isNotEmpty && other.name != group.name)
              menuItem<String>(
                context,
                key: Key('view-move-to-${other.name}'),
                value: other.value,
                child: Text(other.name),
              ),
        ],
      ),
    );
    if (!movable) return card;
    return LongPressDraggable<ViewRow>(
      data: row,
      feedback: Material(
        elevation: 6,
        borderRadius: BorderRadius.circular(12),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _width),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Text(
              row.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      ),
      childWhenDragging: Opacity(opacity: 0.35, child: card),
      child: card,
    );
  }
}

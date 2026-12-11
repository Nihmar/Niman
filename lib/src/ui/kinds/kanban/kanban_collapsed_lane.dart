import 'package:flutter/material.dart';
import 'package:niman/src/ui/kinds/kanban/kanban_column_count.dart';
import 'package:niman/src/ui/kinds/kanban/kanban_palette.dart';
import 'package:niman/src/ui/strings.dart';

/// A collapsed column on the wide board (#1489): a narrow lane with its
/// name set upright along it, its count, and the button that opens it again.
final class KanbanCollapsedLane extends StatelessWidget {
  /// The lane of the column [name], holding [count] cards under [limit].
  const new({
    required this.name,
    required this.count,
    required this.limit,
    required this.onExpand,
    super.key,
  });

  /// The width of a collapsed lane.
  static const double width = 56;

  /// The column's name.
  final String name;

  /// How many cards the column holds.
  final int count;

  /// The column's card limit, or null.
  final int? limit;

  /// Opens the column again.
  final VoidCallback onExpand;

  @override
  Widget build(BuildContext context) {
    final palette = KanbanPalette.of(context);
    return SizedBox(
      width: width,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: palette.column,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          children: [
            IconButton(
              key: const Key('kanban-column-expand'),
              tooltip: AppStrings.kanbanExpandColumn,
              icon: Icon(Icons.unfold_more, size: 20, color: palette.muted),
              onPressed: onExpand,
            ),
            KanbanColumnCount(
              textKey: const Key('kanban-column-count'),
              count: count,
              limit: limit,
            ),
            const SizedBox(height: 8),
            Expanded(
              child: RotatedBox(
                quarterTurns: 1,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Semantics(
                      header: true,
                      child: Text(
                        name,
                        key: const Key('kanban-column-name'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

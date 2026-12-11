import 'package:flutter/material.dart';
import 'package:niman/src/ui/strings.dart';

/// The bar over the trash's list while rows are marked (#1456): how many,
/// and what they can be given — restored, or deleted for good — or let go.
final class TrashMarkedBar extends StatelessWidget {
  /// A bar for [count] marked rows; [busy] holds its buttons while an action
  /// runs.
  const new({
    required this.count,
    required this.busy,
    required this.onRestore,
    required this.onDelete,
    required this.onClear,
    super.key,
  });

  /// How many rows are marked.
  final int count;

  /// Whether a restore or a delete is running.
  final bool busy;

  /// Restores the marked rows.
  final VoidCallback onRestore;

  /// Deletes the marked rows for good.
  final VoidCallback onDelete;

  /// Lets the marked rows go.
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      key: const Key('trash-marked-bar'),
      color: theme.colorScheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Row(
          children: [
            IconButton(
              key: const Key('trash-marked-clear'),
              tooltip: AppStrings.actionClear,
              icon: const Icon(Icons.close),
              onPressed: busy ? null : onClear,
            ),
            Expanded(
              child: Text(
                AppStrings.treeMarkedCount(count),
                style: theme.textTheme.titleSmall,
              ),
            ),
            IconButton(
              key: const Key('trash-marked-restore'),
              tooltip: AppStrings.actionRestore,
              icon: const Icon(Icons.restore),
              onPressed: busy ? null : onRestore,
            ),
            IconButton(
              key: const Key('trash-marked-delete'),
              tooltip: AppStrings.trashDeletePermanently,
              icon: Icon(Icons.delete_forever, color: theme.colorScheme.error),
              onPressed: busy ? null : onDelete,
            ),
          ],
        ),
      ),
    );
  }
}

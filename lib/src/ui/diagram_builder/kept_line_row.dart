import 'package:flutter/material.dart';
import 'package:niman/src/ui/diagram_builder/row_action.dart';
import 'package:niman/src/ui/diagram_builder/row_frame.dart';
import 'package:niman/src/ui/diagram_builder/row_menu.dart';

/// A line the builder keeps as it was written (#1584) — a comment, a link —
/// locked: it can be read and deleted.
final class KeptLineRow extends StatelessWidget {
  /// The row of the line [text].
  const new({
    required this.text,
    required this.detail,
    required this.onDelete,
    this.selected = false,
    this.onTap,
    super.key,
  });

  /// The line.
  final String text;

  /// What is said under it: what it follows.
  final String detail;

  /// Called to delete it.
  final VoidCallback onDelete;

  /// Whether it is the selected one.
  final bool selected;

  /// Called when the row is chosen, or null where it cannot be.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    return RowFrame(
      selected: selected,
      onTap: onTap,
      child: Row(
        children: [
          SizedBox(
            width: 40,
            child: Icon(Icons.lock_outline, size: 20, color: muted),
          ),
          Expanded(
            child: MergeSemantics(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    text,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontFamily: 'monospace',
                    ),
                  ),
                  Text(
                    detail,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(color: muted),
                  ),
                ],
              ),
            ),
          ),
          RowMenu(
            actions: const [RowAction.delete],
            onAction: (_) => onDelete(),
          ),
        ],
      ),
    );
  }
}

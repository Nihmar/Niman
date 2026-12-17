import 'package:flutter/material.dart';
import 'package:niman/src/ui/pointer_density.dart';

/// A row of a menu or a sheet of choices, with a check at its end when it is
/// the one chosen (#1523).
final class ShelfChoiceRow extends StatelessWidget {
  /// A row reading [label], [checked] when it is the choice in force.
  const new({
    required this.label,
    required this.checked,
    required this.onTap,
    this.count,
    super.key,
  });

  /// The choice's name.
  final String label;

  /// Whether it is the one in force.
  final bool checked;

  /// Chosen.
  final VoidCallback onTap;

  /// A number shown before the check, for a name's books.
  final int? count;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final count = this.count;
    return ListTile(
      dense: pointerDense(theme),
      selected: checked,
      title: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (count != null)
            Text(
              '$count',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          // The room of the check is taken either way: nothing shifts when
          // the choice moves.
          SizedBox(
            width: 32,
            child: checked ? const Icon(Icons.check, size: 18) : null,
          ),
        ],
      ),
      onTap: onTap,
    );
  }
}

/// One row of the Todo column: an icon, a name, and the count of open tasks
/// at its right, in a place that is there before the count is.
library;

import 'package:flutter/material.dart';

/// A row that sets the list's filter when pressed.
final class TodoColumnRow extends StatelessWidget {
  /// The row called [label], [height] tall, with [count] open tasks; null
  /// and 0 leave the count's place empty.
  const new({
    required this.icon,
    required this.label,
    required this.count,
    required this.height,
    required this.selected,
    required this.onPressed,
    super.key,
  });

  /// The row's corner radius.
  static const double radius = 6;

  /// The room the count has, whatever it says: nothing moves when it lands.
  static const double countWidth = 36;

  /// The row's icon, outline.
  final IconData icon;

  /// The range's or the token's name.
  final String label;

  /// How many open tasks the row opens; null until the file is read.
  final int? count;

  /// The row's height: a pointer's or a thumb's.
  final double height;

  /// Whether the list is exactly what this row opens.
  final bool selected;

  /// Sets the filter.
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final shape = BorderRadius.circular(radius);
    final count = this.count;
    return Semantics(
      button: true,
      selected: selected,
      excludeSemantics: true,
      label: count == null || count == 0 ? label : '$label, $count',
      onTap: onPressed,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6),
        child: Material(
          color: selected
              ? scheme.primary.withValues(alpha: 0.16)
              : Colors.transparent,
          borderRadius: shape,
          child: InkWell(
            borderRadius: shape,
            onTap: onPressed,
            child: SizedBox(
              height: height,
              child: Row(
                children: [
                  const SizedBox(width: 10),
                  Icon(
                    icon,
                    size: 18,
                    color: selected ? scheme.primary : scheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: selected ? FontWeight.w600 : null,
                      ),
                    ),
                  ),
                  SizedBox(
                    width: countWidth,
                    child: Padding(
                      padding: const EdgeInsets.only(right: 10),
                      child: Text(
                        count == null || count == 0 ? '' : '$count',
                        textAlign: TextAlign.end,
                        maxLines: 1,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

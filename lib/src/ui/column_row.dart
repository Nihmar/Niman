/// One row of a place's column: an icon, a name, and a count at its right in
/// a place that is there before the count is. The Todo and Books columns
/// draw their rows with it.
library;

import 'package:flutter/material.dart';

/// A row that sets what its place shows when pressed.
final class ColumnRow extends StatelessWidget {
  /// The row called [label], [height] tall, with [count] things it opens;
  /// null and 0 leave the count's place empty. A [trailing] widget stands
  /// over the count's place.
  const new({
    required this.icon,
    required this.label,
    required this.count,
    required this.height,
    required this.selected,
    required this.onPressed,
    this.trailing,
    this.inset = 0,
    super.key,
  });

  /// The row's corner radius.
  static const double radius = 6;

  /// The least room the count has, there before it lands: nothing moves for
  /// one of up to three digits, and a longer one takes its room from the name.
  static const double countWidth = 36;

  /// The room a [trailing] widget has, at the row's end.
  static const double trailingWidth = 36;

  /// The row's icon, outline.
  final IconData icon;

  /// The row's name.
  final String label;

  /// How many things the row opens; null until they are counted.
  final int? count;

  /// The row's height: a pointer's or a thumb's.
  final double height;

  /// Whether the page is exactly what this row opens.
  final bool selected;

  /// Opens what the row names.
  final VoidCallback onPressed;

  /// What stands at the row's end, over the count's place: a menu.
  final Widget? trailing;

  /// How far the row's icon is moved in, under a heading that owns it.
  final double inset;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final shape = BorderRadius.circular(radius);
    final count = this.count;
    final row = Semantics(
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
                  SizedBox(width: 10 + inset),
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
                  ConstrainedBox(
                    constraints: const BoxConstraints(minWidth: countWidth),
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
    final trailing = this.trailing;
    if (trailing == null) return row;
    // Beside the row's own target, not inside it: the menu is pressed on its
    // own, and a screen reader reaches it as a button of its own.
    return Stack(
      children: [
        row,
        PositionedDirectional(
          top: 0,
          bottom: 0,
          end: 6,
          width: trailingWidth,
          child: trailing,
        ),
      ],
    );
  }
}

/// The phone's sheet tile: an icon over its name on a raised, rounded panel.
/// The New sheet and the More sheet share it, so one learns both at once.
library;

import 'package:flutter/material.dart';

/// One tile of a phone sheet: [icon] over [label], with an optional line of
/// detail under it, on a tap.
final class SheetTile extends StatelessWidget {
  /// The tile of [icon] and [label], tapped to run [onTap]; [actionKey] is
  /// the key the row is found by.
  const new({
    required this.icon,
    required this.label,
    required this.onTap,
    this.actionKey,
    this.subtitle,
    super.key,
  });

  /// The icon above the label.
  final IconData icon;

  /// The tile's name.
  final String label;

  /// Runs when the tile is tapped.
  final VoidCallback onTap;

  /// The key of the tile's ink well, where not the widget's own key.
  final Key? actionKey;

  /// The smaller line under the label, or null.
  final Widget? subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: theme.colorScheme.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        key: actionKey,
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: theme.colorScheme.primary),
              const SizedBox(height: 8),
              Text(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: theme.textTheme.labelMedium,
              ),
              ?subtitle,
            ],
          ),
        ),
      ),
    );
  }
}

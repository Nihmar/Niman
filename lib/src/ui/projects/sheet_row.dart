import 'package:flutter/material.dart';

/// One line of a note's sheet (#1591): a label, a value, and what is done to
/// it at the end, over a hairline.
final class SheetRow extends StatelessWidget {
  /// Creates the line of [child], called [label].
  const new({
    required this.label,
    required this.child,
    this.actions = const [],
    super.key,
  });

  /// How wide a label is.
  static const double labelWidth = 84;

  /// What the value is.
  final String label;

  /// The value.
  final Widget child;

  /// The buttons after it.
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: theme.colorScheme.outlineVariant),
        ),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 40),
        child: Row(
          children: [
            SizedBox(
              width: labelWidth,
              child: Text(
                label,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(child: child),
            ...actions,
          ],
        ),
      ),
    );
  }
}

/// A button at the end of a [SheetRow]; one that has nothing to do is there
/// and off, so the row does not move.
final class SheetRowButton extends StatelessWidget {
  /// Creates the button.
  const new({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    super.key,
  });

  /// Its icon.
  final IconData icon;

  /// What it does, in words.
  final String tooltip;

  /// Does it; null while there is nothing to do.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => IconButton(
    visualDensity: VisualDensity.compact,
    iconSize: 18,
    padding: EdgeInsets.zero,
    constraints: const BoxConstraints.tightFor(width: 32, height: 32),
    tooltip: tooltip,
    icon: Icon(icon),
    onPressed: onPressed,
  );
}

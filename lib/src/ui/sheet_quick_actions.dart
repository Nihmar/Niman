import 'package:flutter/material.dart';

/// The head of a phone's action sheet: the few things it is opened for most,
/// side by side, an icon over its name each. The rest are rows under it.
final class SheetQuickActions extends StatelessWidget {
  /// The row of [children], each as wide as the others.
  const new({required this.children, super.key});

  /// The actions, four at most.
  final List<SheetQuickAction> children;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
    child: IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [for (final child in children) Expanded(child: child)],
      ),
    ),
  );
}

/// One of [SheetQuickActions].
final class SheetQuickAction extends StatelessWidget {
  /// The action named [label] under [icon].
  const new({
    required this.icon,
    required this.label,
    required this.onTap,
    super.key,
  });

  /// The action's icon.
  final IconData icon;

  /// The action's name.
  final String label;

  /// Does it.
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Material(
      color: scheme.surfaceContainerHigh,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
          child: Column(
            children: [
              Icon(icon, color: scheme.onSurfaceVariant),
              const SizedBox(height: 6),
              Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: scheme.onSurface,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

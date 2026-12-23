import 'package:flutter/material.dart';

/// The card a row sits in: outlined, and in the primary colour when it is
/// the selected one.
final class RowFrame extends StatelessWidget {
  /// A card round [child].
  const new({
    required this.child,
    this.selected = false,
    this.onTap,
    super.key,
  });

  /// The row's content.
  final Widget child;

  /// Whether the row is the selected one.
  final bool selected;

  /// Called on a tap on the card.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      container: true,
      selected: selected,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
        child: Material(
          color: selected
              ? scheme.primaryContainer.withValues(alpha: 0.35)
              : scheme.surfaceContainerLow,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(
              color: selected ? scheme.primary : scheme.outlineVariant,
              width: selected ? 2 : 1,
            ),
          ),
          child: InkWell(
            customBorder: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

/// One round **+** handle, centred on [center] of the preview, with a 48 dp
/// target.
final class PlusHandle extends StatelessWidget {
  /// A handle named [label].
  const new({
    required this.center,
    required this.label,
    required this.onPressed,
    super.key,
  });

  /// Where it stands, in the preview's own coordinates.
  final Offset center;

  /// What a screen reader calls it.
  final String label;

  /// Called on a tap.
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Positioned(
      left: center.dx - 24,
      top: center.dy - 24,
      width: 48,
      height: 48,
      child: Semantics(
        button: true,
        label: label,
        excludeSemantics: true,
        onTap: onPressed,
        child: Tooltip(
          message: label,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onPressed,
            child: Center(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: scheme.primary,
                  shape: BoxShape.circle,
                  border: Border.all(color: scheme.surface, width: 2),
                ),
                child: SizedBox.square(
                  dimension: 32,
                  child: Icon(Icons.add, size: 20, color: scheme.onPrimary),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

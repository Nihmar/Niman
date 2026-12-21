import 'package:flutter/material.dart';

/// What a palette is drawn on. It stands a step under the tint of the row
/// selected and the lines between its parts, which are one colour in the app's
/// themes: on that colour neither would show.
final class PaletteSurface extends StatelessWidget {
  /// The panel round [child].
  const new({required this.child, super.key});

  /// The palette's field, list and footer.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      elevation: 8,
      clipBehavior: Clip.antiAlias,
      color: scheme.surfaceContainer,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      child: child,
    );
  }
}

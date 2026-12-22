import 'package:flutter/material.dart';
import 'package:niman/src/ui/selection_bar/text_app.dart';

/// The icon of [app], or its name's first letter where it could not be read.
final class TextAppIcon extends StatelessWidget {
  /// The icon of [app], [size] on a side.
  const new({required this.app, required this.size, super.key});

  /// The app.
  final TextApp app;

  /// Its side.
  final double size;

  @override
  Widget build(BuildContext context) {
    final icon = app.icon;
    if (icon == null) return _letter(context);
    // Its name is beside it.
    return ExcludeSemantics(
      child: Image.memory(
        icon,
        width: size,
        height: size,
        gaplessPlayback: true,
        errorBuilder: (context, _, _) => _letter(context),
      ),
    );
  }

  Widget _letter(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: scheme.secondaryContainer,
          borderRadius: BorderRadius.circular(size * 0.28),
        ),
        child: Text(
          app.name.characters.first.toUpperCase(),
          textScaler: TextScaler.noScaling,
          style: TextStyle(
            fontSize: size * 0.5,
            height: 1,
            fontWeight: FontWeight.w700,
            color: scheme.onSecondaryContainer,
          ),
        ),
      ),
    );
  }
}

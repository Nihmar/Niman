/// A toggle of what a query means — the case, whole words — as every find of
/// the app draws it.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/editor/find_bar.dart';

/// An [icon] or a [glyph] written out, in the primary colour on a tint while
/// it is on, with its key (`Alt+[letter]`) in the tooltip.
final class FindOptionToggle extends StatelessWidget {
  /// The toggle [tooltip] names; [onPressed] flips it.
  const new({
    required this.buttonKey,
    required this.tooltip,
    required this.letter,
    required this.active,
    required this.onPressed,
    this.icon,
    this.glyph,
    super.key,
  });

  /// The key of its button.
  final Key buttonKey;

  /// What it does.
  final String tooltip;

  /// The letter of its key.
  final String letter;

  /// Whether it is on.
  final bool active;

  /// Flips it.
  final VoidCallback onPressed;

  /// Its icon, where it has one.
  final IconData? icon;

  /// What it writes where it has no icon.
  final String? glyph;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final colour = active ? primary : null;
    return Semantics(
      toggled: active,
      child: IconButton(
        key: buttonKey,
        tooltip: '$tooltip (${FindBar.keyLabel(letter)})',
        isSelected: active,
        icon: icon != null
            ? Icon(icon, size: 18, color: colour)
            : Text(
                glyph!,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  fontFamily: 'monospace',
                  color: colour,
                ),
              ),
        style: IconButton.styleFrom(
          backgroundColor: active ? primary.withAlpha(36) : null,
        ),
        visualDensity: VisualDensity.compact,
        onPressed: onPressed,
      ),
    );
  }
}

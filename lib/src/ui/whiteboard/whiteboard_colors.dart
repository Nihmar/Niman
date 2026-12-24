/// The colours a JSON Canvas node or arrow can name (#1609): the six presets
/// and `#RRGGBB`.
library;

import 'package:flutter/material.dart' show Color, ColorScheme;
import 'package:niman/src/ui/strings.dart';

/// The colour [value] names, or null for none or one this version does not
/// know. The presets are JSON Canvas's: 1 red, 2 orange, 3 yellow, 4 green,
/// 5 cyan, 6 purple.
Color? whiteboardColor(String? value) {
  if (value == null) return null;
  switch (value) {
    case '1':
      return const Color(0xFFE53935);
    case '2':
      return const Color(0xFFFB8C00);
    case '3':
      return const Color(0xFFFDD835);
    case '4':
      return const Color(0xFF43A047);
    case '5':
      return const Color(0xFF00ACC1);
    case '6':
      return const Color(0xFF8E24AA);
  }
  if (value.length == 7 && value.startsWith('#')) {
    final rgb = int.tryParse(value.substring(1), radix: 16);
    if (rgb != null) return Color(0xFF000000 | rgb);
  }
  return null;
}

/// The names of the presets, in their order: what a menu lists and a screen
/// reader says.
Map<String, String> get whiteboardColorNames => {
  '1': AppStrings.diagramBuilderColourRed,
  '2': AppStrings.diagramBuilderColourOrange,
  '3': AppStrings.diagramBuilderColourYellow,
  '4': AppStrings.diagramBuilderColourGreen,
  '5': AppStrings.whiteboardColorCyan,
  '6': AppStrings.diagramBuilderColourPurple,
};

/// What a card or a group of the colour [value] is filled with.
Color whiteboardFill(String? value, ColorScheme scheme, {required bool group}) {
  final tint = whiteboardColor(value);
  if (group) {
    return tint == null
        ? scheme.surfaceContainerLow.withValues(alpha: 0.55)
        : tint.withValues(alpha: 0.16);
  }
  return tint == null
      ? scheme.surfaceContainerHighest
      : Color.alphaBlend(tint.withValues(alpha: 0.22), scheme.surface);
}

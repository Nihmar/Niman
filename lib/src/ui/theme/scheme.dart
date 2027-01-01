// A palette's color roles turned into the Material scheme the interface
// reads (T-M6-05).
//
// The one Material-shaped piece of a theme: [PaletteTokens] are the app's
// vocabulary (core/theme_tokens.dart), and this is the mapping onto
// `ColorScheme`. No widget ever asks which theme is on.

import 'package:flutter/material.dart';
import 'package:niman/src/core/theme_tokens.dart';
import 'package:niman/src/ui/theme/selection_themes.dart';

/// The Material scheme a palette's [tokens] describe, at [brightness].
///
/// Seeded from the accent so the roles no palette names — the containers
/// Material derives, the inverse pair, the scrim — stay in the family,
/// then overwritten wherever the palette has an opinion. Every role the
/// app actually paints with is one of the overwritten ones.
ColorScheme schemeFromTokens(PaletteTokens tokens, Brightness brightness) {
  final seeded = ColorScheme.fromSeed(
    seedColor: tokens.accent,
    brightness: brightness,
  );
  // The containers are the accent laid thin over the page, as a chosen chip
  // is: in the colour of a raised surface, a selection, the bar's pill and
  // the `+` could not be told from the card under them.
  final look = selectionLookOf(tokens);
  final tinted = Color.alphaBlend(
    tokens.accent.withValues(alpha: look.tint),
    tokens.background,
  );
  final errorTinted = Color.alphaBlend(
    tokens.error.withValues(alpha: 0.18),
    tokens.background,
  );
  return seeded.copyWith(
    primary: tokens.accent,
    onPrimary: tokens.onAccent,
    primaryContainer: tinted,
    onPrimaryContainer: look.label,
    // One accent, used everywhere it is asked for: a palette names the
    // color that carries it, not three of them, and inventing the other
    // two from the seed puts colors on screen the palette never chose.
    secondary: tokens.accent,
    onSecondary: tokens.onAccent,
    secondaryContainer: tinted,
    onSecondaryContainer: look.label,
    tertiary: tokens.accent,
    onTertiary: tokens.onAccent,
    tertiaryContainer: tinted,
    onTertiaryContainer: look.label,
    surface: tokens.background,
    onSurface: tokens.text,
    surfaceDim: tokens.backdrop,
    surfaceBright: tokens.surfaceHigh,
    surfaceContainerLowest: tokens.backdrop,
    surfaceContainerLow: tokens.background,
    surfaceContainer: tokens.surface,
    surfaceContainerHigh: tokens.surfaceHigh,
    surfaceContainerHighest: tokens.surfaceHigh,
    surfaceTint: tokens.accent,
    onSurfaceVariant: tokens.muted,
    outline: tokens.outline,
    outlineVariant: tokens.surfaceHigh,
    error: tokens.error,
    onError: tokens.onAccent,
    errorContainer: errorTinted,
    onErrorContainer: _readable(tokens.error, errorTinted, tokens.text),
    inverseSurface: tokens.text,
    onInverseSurface: tokens.background,
    // A snackbar's action, on the text's own colour.
    inversePrimary: _readable(tokens.accent, tokens.text, tokens.background),
  );
}

/// [color], moved towards [end] until it reads on [ground] as body text does,
/// or as far as [end] when the palette has nothing that does.
Color _readable(Color color, Color ground, Color end) {
  for (var step = 0; step < 10; step++) {
    final moved = Color.lerp(color, end, step / 10)!;
    if (selectionContrast(moved, ground) >= selectedLabelContrast) return moved;
  }
  return end;
}

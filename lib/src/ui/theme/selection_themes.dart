// How a chosen chip or segment looks, whatever it stands on.
//
// Material fills a selected chip with `secondaryContainer`, and the scheme
// maps that role to the palette's `surfaceHigh` — which is also the fill of a
// dialog and of a menu, so a chosen chip there is the colour of the ground
// under it. The roles stay as they are (they paint other things); the chip
// and the segmented button are themed instead: the accent carries a chosen
// one, as a tint over whatever surface it is on.
//
// The tint is as strong as the palette's own step from the page to a raised
// surface (`surfaceHigh` over `background`, what a chosen segment was on the
// page), on every surface a chip stands on, and its label is set in the
// colour that reads best on it.

import 'package:flutter/material.dart';
import 'package:niman/src/core/theme_tokens.dart';

/// The weakest tint a chosen chip or segment has, whatever the palette's own
/// step between its surfaces is.
const double minSelectedTint = 0.12;

/// The strongest: past it the fill is the accent itself, and the label no
/// longer reads on it.
const double maxSelectedTint = 0.6;

/// The contrast a label has on a chosen chip, where its palette's text
/// allows it: the WCAG's for body text.
const double selectedLabelContrast = 4.5;

/// How a chosen chip or segment is drawn in a palette: the share of the
/// accent its fill is, and the colour of its label.
typedef SelectionLook = ({double tint, Color label});

/// The WCAG contrast ratio between two opaque colors.
double selectionContrast(Color a, Color b) {
  final one = a.computeLuminance();
  final two = b.computeLuminance();
  final lighter = one > two ? one : two;
  final darker = one > two ? two : one;
  return (lighter + 0.05) / (darker + 0.05);
}

/// The surfaces a chip or a segment stands on: a sheet, the page, a card, and
/// a dialog or a menu.
List<Color> selectionGrounds(PaletteTokens tokens) => [
  tokens.backdrop,
  tokens.background,
  tokens.surface,
  tokens.surfaceHigh,
];

/// How a chosen chip or segment is drawn in [tokens]' palette.
///
/// The tint is the smallest, from [minSelectedTint] to [maxSelectedTint], that
/// puts the fill as far from every ground as `surfaceHigh` is from
/// `background`. The label is the palette's text, unless some ground leaves
/// it under [selectedLabelContrast]: then the one of the text, white and
/// black that reads best on the worst ground.
SelectionLook selectionLookOf(PaletteTokens tokens) {
  final grounds = selectionGrounds(tokens);
  final step = selectionContrast(tokens.surfaceHigh, tokens.background);
  var tint = minSelectedTint;
  while (tint < maxSelectedTint &&
      grounds.any((ground) {
        final fill = Color.alphaBlend(
          tokens.accent.withValues(alpha: tint),
          ground,
        );
        return selectionContrast(fill, ground) < step;
      })) {
    tint += 0.01;
  }
  tint = tint > maxSelectedTint ? maxSelectedTint : tint;
  double worst(Color label) => grounds
      .map(
        (ground) => selectionContrast(
          label,
          Color.alphaBlend(tokens.accent.withValues(alpha: tint), ground),
        ),
      )
      .reduce((a, b) => a < b ? a : b);
  var label = tokens.text;
  var reads = worst(label);
  if (reads < selectedLabelContrast) {
    for (final other in const [Color(0xFFFFFFFF), Color(0xFF000000)]) {
      final candidate = worst(other);
      if (candidate > reads) {
        label = other;
        reads = candidate;
      }
    }
  }
  return (tint: tint, label: label);
}

/// The fill of a chosen chip or segment: [tokens]' accent, translucent, so it
/// lies over whatever surface the control is on.
Color selectedFill(PaletteTokens tokens) =>
    tokens.accent.withValues(alpha: selectionLookOf(tokens).tint);

/// The chip theme: a chosen chip is tinted and outlined in the accent.
///
/// An unchosen chip keeps Material's look, which [scheme] gives. The chosen
/// one's outline is as thick as the unchosen one's (a chip's side is one
/// logical pixel in both), so choosing a chip moves nothing.
///
/// The side is given for every state, Material's own included: a theme that
/// changes lerps the sides it resolves with no state, and fails on two nulls.
ChipThemeData selectionChipTheme(
  PaletteTokens tokens,
  ColorScheme scheme,
  TextStyle? label,
) {
  final look = selectionLookOf(tokens);
  final fill = tokens.accent.withValues(alpha: look.tint);
  return ChipThemeData(
    color: WidgetStateProperty.resolveWith((states) {
      if (!states.contains(WidgetState.selected) ||
          states.contains(WidgetState.disabled)) {
        return null;
      }
      return fill;
    }),
    side: WidgetStateBorderSide.resolveWith((states) {
      final chosen = states.contains(WidgetState.selected);
      if (states.contains(WidgetState.disabled)) {
        return chosen
            ? const BorderSide(color: Colors.transparent)
            : BorderSide(color: scheme.onSurface.withValues(alpha: 0.12));
      }
      return BorderSide(color: chosen ? tokens.accent : scheme.outlineVariant);
    }),
    // Material's own label colours, but for a chosen chip's.
    labelStyle: label?.copyWith(
      color: WidgetStateColor.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) return tokens.text;
        if (states.contains(WidgetState.selected)) return look.label;
        return tokens.muted;
      }),
    ),
    checkmarkColor: look.label,
  );
}

/// The segmented button theme: a chosen segment is tinted in the accent, its
/// label in the colour that reads on the tint.
SegmentedButtonThemeData selectionSegmentedTheme(PaletteTokens tokens) {
  final look = selectionLookOf(tokens);
  final fill = tokens.accent.withValues(alpha: look.tint);
  return SegmentedButtonThemeData(
    style: ButtonStyle(
      backgroundColor: WidgetStateProperty.resolveWith((states) {
        if (!states.contains(WidgetState.selected) ||
            states.contains(WidgetState.disabled)) {
          return null;
        }
        return fill;
      }),
      // Material's own colours, but for a chosen segment's label.
      foregroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return tokens.text.withValues(alpha: 0.38);
        }
        return states.contains(WidgetState.selected) ? look.label : tokens.text;
      }),
    ),
  );
}

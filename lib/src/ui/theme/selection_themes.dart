// How a chosen chip or segment looks, whatever it stands on.
//
// Material fills a selected chip with `secondaryContainer`, and the scheme
// maps that role to the palette's `surfaceHigh` — which is also the fill of a
// dialog and of a menu, so a chosen chip there is the colour of the ground
// under it. The roles stay as they are (they paint other things); the chip
// and the segmented button are themed instead: the accent carries a chosen
// one, as a tint over whatever surface it is on and an outline of its own.

import 'package:flutter/material.dart';
import 'package:niman/src/core/theme_tokens.dart';

/// How much of the accent a chosen chip's fill is: laid over the surface the
/// chip is on, so it differs from that surface whichever one it is, and the
/// label keeps nearly all of the contrast it has on the plain surface.
const double selectedTint = 0.12;

/// The fill of a chosen chip or segment: [tokens]' accent, translucent.
Color selectedFill(PaletteTokens tokens) =>
    tokens.accent.withValues(alpha: selectedTint);

/// The chip theme: a chosen chip is tinted and outlined in the accent.
///
/// An unchosen chip keeps Material's own look. The chosen one's outline is
/// as thick as the unchosen one's (a chip's side is one logical pixel in
/// both), so choosing a chip moves nothing.
ChipThemeData selectionChipTheme(PaletteTokens tokens) {
  return ChipThemeData(
    color: WidgetStateProperty.resolveWith((states) {
      if (!states.contains(WidgetState.selected) ||
          states.contains(WidgetState.disabled)) {
        return null;
      }
      return selectedFill(tokens);
    }),
    side: WidgetStateBorderSide.resolveWith((states) {
      if (!states.contains(WidgetState.selected) ||
          states.contains(WidgetState.disabled)) {
        return null;
      }
      return BorderSide(color: tokens.accent);
    }),
  );
}

/// The segmented button theme: a chosen segment is tinted in the accent.
SegmentedButtonThemeData selectionSegmentedTheme(PaletteTokens tokens) {
  return SegmentedButtonThemeData(
    style: ButtonStyle(
      backgroundColor: WidgetStateProperty.resolveWith((states) {
        if (!states.contains(WidgetState.selected) ||
            states.contains(WidgetState.disabled)) {
          return null;
        }
        return selectedFill(tokens);
      }),
    ),
  );
}

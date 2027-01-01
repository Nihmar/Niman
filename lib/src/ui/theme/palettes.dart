// The themes the app can wear, and the theme built out of one (T-M6-05,
// issue #269).
//
// Every shipped palette is a mapping — a file of named colors in this
// folder — and a custom theme is the same mapping with the user's own
// colors in it; the code below is the same for both. Chrome tokens become
// a Material scheme, Markdown colors ride along as a theme extension, and
// `buildAppTheme` puts the two together. Adding a shipped palette is
// adding a mapping and one line in `_builtin`; no widget ever asks which
// theme is on.

import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/material.dart';
import 'package:niman/src/core/app_theme.dart';
import 'package:niman/src/core/custom_theme.dart';
import 'package:niman/src/core/theme.dart';
import 'package:niman/src/core/theme_colors.dart';
import 'package:niman/src/core/theme_tokens.dart';
import 'package:niman/src/ui/pointer_density.dart';
import 'package:niman/src/ui/theme/catppuccin.dart';
import 'package:niman/src/ui/theme/gruvbox.dart';
import 'package:niman/src/ui/theme/niman.dart';
import 'package:niman/src/ui/theme/scheme.dart';
import 'package:niman/src/ui/theme/selection_themes.dart';
import 'package:niman/src/ui/theme/sepia.dart';
import 'package:niman/src/ui/theme/solarized.dart';

/// The seed the app has shipped since M0, and what the `system` palette
/// falls back to where the OS has no colors to offer.
const Color shippedSeed = Color(0xFF45475A);

/// A theme resolved at one brightness: the roles it fills in, the
/// Material scheme the whole interface reads, and the Markdown colors the
/// editor and the preview paint with.
///
/// The roles ride along because a custom theme is made by copying one:
/// the colors a theme wears are exactly the tokens it was built from, and
/// going back through the scheme would lose what the mapping did.
@immutable
final class PaletteColors {
  /// Creates the trio.
  const new({required this.tokens, required this.scheme, required this.syntax});

  /// The roles the scheme was built from.
  final PaletteTokens tokens;

  /// The Material scheme.
  final ColorScheme scheme;

  /// The Markdown colors.
  final SyntaxColors syntax;
}

/// The colors of [theme] at [brightness].
PaletteColors themeColors(AppTheme theme, Brightness brightness) {
  return switch (theme) {
    BuiltinAppTheme(:final palette) => _builtin(palette, brightness),
    CustomAppTheme(:final theme) => _custom(theme, brightness),
  };
}

/// The theme [theme] builds at [brightness].
///
/// Cached, because the app root builds both brightnesses on every rebuild
/// and each one seeds a Material scheme, which is real work. The key
/// carries the device colors so the Material You theme is rebuilt when
/// the platform finally answers, and the platform itself — the theme is
/// adaptive density, and the snackbar shape follows from it (#712) — plus
/// the theme by value, so an edited custom theme misses the scheme its
/// old colors built.
ThemeData buildAppTheme(AppTheme theme, Brightness brightness) {
  final key = (
    theme,
    brightness,
    AppThemes.deviceScheme(brightness),
    defaultTargetPlatform,
  );
  final cached = _themes[key];
  if (cached != null) return cached;
  final colors = themeColors(theme, brightness);
  var data = ThemeData(
    brightness: brightness,
    colorScheme: colors.scheme,
    extensions: [colors.syntax],
  );
  // The scheme's selected fill is a dialog's own colour: the accent carries
  // a chosen chip or segment instead.
  data = data.copyWith(
    chipTheme: selectionChipTheme(
      colors.tokens,
      colors.scheme,
      data.textTheme.labelLarge,
    ),
    segmentedButtonTheme: selectionSegmentedTheme(colors.tokens),
    // The one main action of a page wears the accent itself.
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: colors.scheme.primary,
      foregroundColor: colors.scheme.onPrimary,
    ),
    // Every sheet says it can be dragged away.
    bottomSheetTheme: const BottomSheetThemeData(showDragHandle: true),
  );
  // A snackbar over a desktop window is a toast, not a bar across the
  // whole bottom edge (#712): floating and capped where a pointer aims,
  // the Material bar where a thumb does. Wide enough that an action as
  // long as *Show in file manager* leaves its message a line or two
  // (#1499); `ToastWidthScope` keeps it inside a narrower window.
  if (pointerDense(data)) {
    data = data.copyWith(
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        width: 520,
      ),
      // Material's M3 defaults pin these controls to the standard density
      // (the theme's own never reaches them), so a mouse is given the
      // compact ones explicitly (#1127).
      iconButtonTheme: const IconButtonThemeData(
        style: ButtonStyle(visualDensity: VisualDensity.compact),
      ),
      checkboxTheme: const CheckboxThemeData(
        visualDensity: VisualDensity.compact,
      ),
      sliderTheme: const SliderThemeData(
        trackHeight: 3,
        thumbShape: RoundSliderThumbShape(enabledThumbRadius: 7),
        overlayShape: RoundSliderOverlayShape(overlayRadius: 14),
      ),
      // A field that sets its own padding keeps it; one that does not is
      // a line of text with 8 dp above and below, not the bare line.
      inputDecorationTheme: const InputDecorationThemeData(
        isDense: true,
        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
      listTileTheme: const ListTileThemeData(dense: true),
    );
  }
  // Two entries per theme, plus a stale pair per edit; a handful of
  // themes never comes near this, and one that did would only pay for
  // rebuilding what it wears.
  if (_themes.length >= 64) _themes.clear();
  _themes[key] = data;
  return data;
}

final Map<(AppTheme, Brightness, ColorScheme?, TargetPlatform), ThemeData>
_themes = {};

/// A custom theme made from [theme]: the colors it wears at day and at
/// night, under [id] and [name] (issue #269).
///
/// The way a copy is made, and the way a shipped theme becomes one the
/// user can edit: what is on screen is what gets stored, so a copy of the
/// device's own colors is a fixed copy of them.
CustomTheme customThemeCopyOf(
  AppTheme theme, {
  required String id,
  required String name,
}) {
  final day = themeColors(theme, Brightness.light);
  final night = themeColors(theme, Brightness.dark);
  return CustomTheme(
    id: id,
    name: name,
    day: ThemeColors(tokens: day.tokens, syntax: day.syntax),
    night: ThemeColors(tokens: night.tokens, syntax: night.syntax),
  );
}

/// A shipped palette at [brightness].
PaletteColors _builtin(AppPalette palette, Brightness brightness) {
  return switch (palette) {
    AppPalette.system => _deviceColors(brightness),
    AppPalette.catppuccin => _mapped(
      catppuccinTokens(brightness),
      catppuccinSyntax(brightness),
      brightness,
    ),
    AppPalette.solarized => _mapped(
      solarizedTokens(brightness),
      solarizedSyntax(brightness),
      brightness,
    ),
    AppPalette.gruvbox => _mapped(
      gruvboxTokens(brightness),
      gruvboxSyntax(brightness),
      brightness,
    ),
    AppPalette.sepia => _mapped(
      sepiaTokens(brightness),
      sepiaSyntax(brightness),
      brightness,
    ),
    AppPalette.niman => _mapped(
      nimanTokens(brightness),
      nimanSyntax(brightness),
      brightness,
    ),
  };
}

/// A custom theme at [brightness]: its day colors in daylight, its night
/// colors at night, mapped exactly like a shipped palette's.
PaletteColors _custom(CustomTheme theme, Brightness brightness) {
  final colors = brightness == Brightness.dark ? theme.night : theme.day;
  return _mapped(colors.tokens, colors.syntax, brightness);
}

/// The device's own colors, or the shipped seed where there are none.
///
/// The Markdown colors stay the ones the app ships: a wallpaper says what
/// the accent is, not what a blockquote or a math span should read as.
/// Wikilinks follow the accent, which is what makes the OS color visible
/// inside the note as well as around it.
PaletteColors _deviceColors(Brightness brightness) {
  final scheme =
      AppThemes.deviceScheme(brightness) ??
      ColorScheme.fromSeed(seedColor: shippedSeed, brightness: brightness);
  final shipped = brightness == Brightness.dark
      ? SyntaxColors.fallbackDark
      : SyntaxColors.fallbackLight;
  return PaletteColors(
    tokens: PaletteTokens(
      background: scheme.surface,
      backdrop: scheme.surfaceContainerLowest,
      surface: scheme.surfaceContainer,
      surfaceHigh: scheme.surfaceContainerHigh,
      text: scheme.onSurface,
      muted: scheme.onSurfaceVariant,
      outline: scheme.outline,
      accent: scheme.primary,
      onAccent: scheme.onPrimary,
      error: scheme.error,
    ),
    scheme: scheme,
    syntax: shipped.copyWith(wikilink: scheme.primary),
  );
}

PaletteColors _mapped(
  PaletteTokens tokens,
  SyntaxColors syntax,
  Brightness brightness,
) => PaletteColors(
  tokens: tokens,
  scheme: schemeFromTokens(tokens, brightness),
  syntax: syntax,
);

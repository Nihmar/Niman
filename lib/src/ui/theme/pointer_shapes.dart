/// The shapes a pointer's dialogs and buttons have.
///
/// Material's own are the thumb's: a dialog with 28 px corners and a headline
/// for a title, buttons that are pills. A window already has panels of its
/// own, Settings first (`floating_window.dart`), and a dialog over it is one
/// more of them: the same corner, ground and scrim. A phone keeps Material's.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/ui/pointer_density.dart';

/// The corner of a panel over the window: a dialog, a form, Settings.
const double pointerPanelRadius = 12;

/// The corner of a button a pointer clicks.
const double pointerButtonRadius = 8;

/// The scrim under a panel: the page stays readable behind it.
const Color pointerPanelBarrier = Colors.black26;

/// The outline of a panel over the window in [scheme]: what tells it from a
/// page of the same colour.
ShapeBorder pointerPanelShape(ColorScheme scheme) => RoundedRectangleBorder(
  borderRadius: BorderRadius.circular(pointerPanelRadius),
  side: BorderSide(color: scheme.outlineVariant),
);

/// [theme] with the pointer's dialogs and buttons in it; a thumb's theme is
/// returned as it came.
///
/// Applied by `PointerMenuScope`, to the theme the app is drawn with: the
/// title's style is taken from its text theme, localized.
ThemeData pointerShapesTheme(ThemeData theme) {
  if (!pointerDense(theme)) return theme;
  final scheme = theme.colorScheme;
  // The shape and the room at the ends: the height is the density's.
  const button = ButtonStyle(
    shape: WidgetStatePropertyAll(
      RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(pointerButtonRadius)),
      ),
    ),
    padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 14)),
  );
  return theme.copyWith(
    dialogTheme: DialogThemeData(
      backgroundColor: scheme.surface,
      surfaceTintColor: Colors.transparent,
      barrierColor: pointerPanelBarrier,
      elevation: 8,
      shape: pointerPanelShape(scheme),
      titleTextStyle: theme.textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.w600,
        color: scheme.onSurface,
      ),
    ),
    filledButtonTheme: const FilledButtonThemeData(style: button),
    elevatedButtonTheme: const ElevatedButtonThemeData(style: button),
    outlinedButtonTheme: const OutlinedButtonThemeData(style: button),
    textButtonTheme: TextButtonThemeData(
      style: button.copyWith(
        padding: const WidgetStatePropertyAll(
          EdgeInsets.symmetric(horizontal: 10),
        ),
      ),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: button
          .copyWith(padding: const WidgetStatePropertyAll(null))
          .merge(theme.segmentedButtonTheme.style),
    ),
  );
}

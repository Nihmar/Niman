/// What the comics wear, in the look sheet over all the comics (#1420): the
/// theme and the brightness, and whether full screen keeps the clock and the
/// battery in view.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/comic/comic_look.dart';
import 'package:niman/src/core/app_theme.dart';
import 'package:niman/src/core/custom_theme.dart';
import 'package:niman/src/core/theme.dart';
import 'package:niman/src/ui/app_switch_list_tile.dart';
import 'package:niman/src/ui/menu_choice_button.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/theme/theme_row.dart';

/// The theme, the brightness, the clock and the battery of [look].
final class ComicLookAppearance extends StatelessWidget {
  /// The controls for [look], which may name one of the [custom] themes
  /// besides the shipped ones; [onLook] gets the look a pick makes.
  const new({
    required this.look,
    required this.custom,
    required this.onLook,
    super.key,
  });

  /// The look shown.
  final ComicLook look;

  /// The custom themes this installation holds.
  final List<CustomTheme> custom;

  /// A pick made a new look.
  final ValueChanged<ComicLook> onLook;

  @override
  Widget build(BuildContext context) {
    // Every theme a comic can wear, by id: the shipped palettes, then the
    // user's own.
    final themes = [
      for (final palette in AppPalette.values)
        (BuiltinAppTheme(palette).id, builtinThemeLabel(palette)),
      for (final theme in custom) (CustomAppTheme(theme).id, theme.name),
    ];
    // A custom theme deleted since it was picked: the comics wear the app's.
    final theme = themes.any((entry) => entry.$1 == look.theme)
        ? look.theme
        : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 8),
        _choice<String?>(
          key: const Key('comic-look-theme'),
          title: AppStrings.themeTitle,
          value: theme,
          options: [
            (null, AppStrings.epubSameAsApp),
            for (final (id, label) in themes) (id, label),
          ],
          onChanged: (id) => onLook(
            id == null
                ? look.copyWith(clearTheme: true)
                : look.copyWith(theme: id),
          ),
        ),
        _choice<AppBrightness?>(
          key: const Key('comic-look-brightness'),
          title: AppStrings.themeBrightnessTitle,
          value: look.brightness,
          options: [
            (null, AppStrings.epubSameAsApp),
            (AppBrightness.system, AppStrings.themeBrightnessSystem),
            (AppBrightness.day, AppStrings.themeBrightnessDay),
            (AppBrightness.night, AppStrings.themeBrightnessNight),
          ],
          onChanged: (brightness) => onLook(
            brightness == null
                ? look.copyWith(clearBrightness: true)
                : look.copyWith(brightness: brightness),
          ),
        ),
        // The system status bar is gone in full screen: the clock and the
        // battery come from the comic's own line instead.
        AppSwitchListTile(
          key: const Key('comic-look-clock'),
          title: Text(AppStrings.epubStatusClockTitle),
          value: look.showClock,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16),
          onChanged: (on) => onLook(look.copyWith(showClock: on)),
        ),
        AppSwitchListTile(
          key: const Key('comic-look-battery'),
          title: Text(AppStrings.epubStatusBatteryTitle),
          value: look.showBattery,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16),
          onChanged: (on) => onLook(look.copyWith(showBattery: on)),
        ),
      ],
    );
  }

  /// A row picking one of [options], each a value and what it reads as.
  Widget _choice<T>({
    required Key key,
    required String title,
    required T value,
    required List<MenuChoice<T>> options,
    required ValueChanged<T> onChanged,
  }) => ListTile(
    title: Text(title),
    trailing: MenuChoiceButton<T>(
      key: key,
      value: value,
      options: options,
      onChanged: onChanged,
    ),
  );
}

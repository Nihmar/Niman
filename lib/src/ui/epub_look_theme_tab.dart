/// The colours of the books and what their own line shows, in the look's
/// sheet.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/core/app_theme.dart';
import 'package:niman/src/core/custom_theme.dart';
import 'package:niman/src/core/theme.dart';
import 'package:niman/src/epub/epub_look.dart';
import 'package:niman/src/ui/app_switch_list_tile.dart';
import 'package:niman/src/ui/menu_choice_button.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/theme/theme_row.dart';

/// The theme, the brightness, the clock and the battery.
final class EpubLookThemeTab extends StatelessWidget {
  /// Shows [look], whose themes are the shipped ones and [custom]; [onPick]
  /// is called with the look picked.
  const new({
    required this.look,
    required this.custom,
    required this.onPick,
    super.key,
  });

  /// The look shown.
  final EpubLook look;

  /// The user's own themes.
  final List<CustomTheme> custom;

  /// A choice was made.
  final ValueChanged<EpubLook> onPick;

  /// Every theme a book can wear, by id: the shipped palettes, then the
  /// user's own.
  List<(String, String)> get _themes => [
    for (final palette in AppPalette.values)
      (BuiltinAppTheme(palette).id, builtinThemeLabel(palette)),
    for (final theme in custom) (CustomAppTheme(theme).id, theme.name),
  ];

  @override
  Widget build(BuildContext context) {
    final themes = _themes;
    // A custom theme deleted since it was picked: the book wears the app's.
    final theme = themes.any((entry) => entry.$1 == look.theme)
        ? look.theme
        : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _choice<String?>(
          key: const Key('epub-look-theme'),
          title: AppStrings.themeTitle,
          value: theme,
          options: [
            (null, AppStrings.epubSameAsApp),
            for (final (id, label) in themes) (id, label),
          ],
          onChanged: (id) => onPick(
            id == null
                ? look.copyWith(clearTheme: true)
                : look.copyWith(theme: id),
          ),
        ),
        _choice<AppBrightness?>(
          key: const Key('epub-look-brightness'),
          title: AppStrings.themeBrightnessTitle,
          value: look.brightness,
          options: [
            (null, AppStrings.epubSameAsApp),
            (AppBrightness.system, AppStrings.themeBrightnessSystem),
            (AppBrightness.day, AppStrings.themeBrightnessDay),
            (AppBrightness.night, AppStrings.themeBrightnessNight),
          ],
          onChanged: (brightness) => onPick(
            brightness == null
                ? look.copyWith(clearBrightness: true)
                : look.copyWith(brightness: brightness),
          ),
        ),
        // The system status bar is gone in full screen (#1414): the clock
        // and the battery come from the book's own line instead.
        AppSwitchListTile(
          key: const Key('epub-look-clock'),
          title: Text(AppStrings.epubStatusClockTitle),
          value: look.showClock,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16),
          onChanged: (on) => onPick(look.copyWith(showClock: on)),
        ),
        AppSwitchListTile(
          key: const Key('epub-look-battery'),
          title: Text(AppStrings.epubStatusBatteryTitle),
          value: look.showBattery,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16),
          onChanged: (on) => onPick(look.copyWith(showBattery: on)),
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

/// How the books look (#280): the sheet the book's Aa button opens and
/// Settings → Look and reading opens too, on the same values.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/core/app_theme.dart';
import 'package:niman/src/core/custom_theme.dart';
import 'package:niman/src/core/settings/library_config.dart';
import 'package:niman/src/core/theme.dart';
import 'package:niman/src/epub/epub_look.dart';
import 'package:niman/src/epub/epub_look_source.dart';
import 'package:niman/src/epub/epub_looks.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/library/session_epub_look.dart';
import 'package:niman/src/ui/action_sheet.dart';
import 'package:niman/src/ui/app_switch_list_tile.dart';
import 'package:niman/src/ui/epub_theme.dart';
import 'package:niman/src/ui/menu_choice_button.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/theme/theme_row.dart';

/// What the books' [look] reads as on its Settings row: the face and the
/// size, what changes the reading most.
String epubLookSummary(EpubLook look) {
  final size = AppStrings.textScaleValue(look.textScale);
  return '${epubFontLabel(look.font)} · $size';
}

/// Opens the sheet that sets how the books look: [session]'s library's, or
/// [source]'s when one is given. Every pick is kept at once, and an open book
/// follows it behind the sheet. A pointer's menu grows from [anchor], the
/// control that opened it.
Future<void> showEpubLookSheet(
  BuildContext context, {
  LibrarySession? session,
  EpubLookSource? source,
  Rect? anchor,
}) => showActionSheet<void>(
  context,
  sheetKey: const Key('epub-look-sheet'),
  anchor: anchor,
  title: AppStrings.epubLookTitle,
  items: (context) => [EpubLookPanel(session: session, source: source)],
);

/// The books' theme, brightness, font and text size.
final class EpubLookPanel extends StatefulWidget {
  /// The panel for [source]'s books, or [session]'s library's when none is
  /// given.
  new({LibrarySession? session, EpubLookSource? source, super.key})
    : assert(session != null || source != null, 'a look to set'),
      source = source ?? SessionEpubLook(session!);

  /// Where the look is read from and kept.
  final EpubLookSource source;

  @override
  State<EpubLookPanel> createState() => _EpubLookPanelState();
}

final class _EpubLookPanelState extends State<EpubLookPanel> {
  /// Steps of 5% between [minTextScale] and [maxBookTextScale], as the
  /// note text size has; a book goes larger than a note (#1274).
  static final int _textScaleSteps = ((maxBookTextScale - minTextScale) * 20)
      .round();

  EpubLook? _look;
  List<CustomTheme> _custom = const <CustomTheme>[];

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    final look = await widget.source.look;
    final custom = await widget.source.customThemes();
    if (!mounted) return;
    setState(() {
      _look = look;
      _custom = custom;
    });
  }

  Future<void> _set(EpubLook look) async {
    setState(() => _look = look);
    await widget.source.setLook(look);
  }

  /// Shows [look] on the open book while the slider moves; it is kept
  /// when the slider is let go.
  void _preview(EpubLook look) {
    setState(() => _look = look);
    EpubLooks.preview(look);
  }

  /// Every theme a book can wear, by id: the shipped palettes, then the
  /// user's own.
  List<(String, String)> get _themes => [
    for (final palette in AppPalette.values)
      (BuiltinAppTheme(palette).id, builtinThemeLabel(palette)),
    for (final theme in _custom) (CustomAppTheme(theme).id, theme.name),
  ];

  @override
  Widget build(BuildContext context) {
    final look = _look;
    if (look == null) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: LinearProgressIndicator(),
      );
    }
    final themes = _themes;
    // A custom theme deleted since it was picked: the book wears the app's.
    final theme = themes.any((entry) => entry.$1 == look.theme)
        ? look.theme
        : null;
    return Column(
      mainAxisSize: MainAxisSize.min,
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
          onChanged: (id) => unawaited(
            _set(
              id == null
                  ? look.copyWith(clearTheme: true)
                  : look.copyWith(theme: id),
            ),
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
          onChanged: (brightness) => unawaited(
            _set(
              brightness == null
                  ? look.copyWith(clearBrightness: true)
                  : look.copyWith(brightness: brightness),
            ),
          ),
        ),
        _fonts(look),
        _size(look),
        // The system status bar is gone in full screen (#1414): the clock
        // and the battery come from the book's own line instead.
        AppSwitchListTile(
          key: const Key('epub-look-clock'),
          title: Text(AppStrings.epubStatusClockTitle),
          value: look.showClock,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16),
          onChanged: (on) => unawaited(_set(look.copyWith(showClock: on))),
        ),
        AppSwitchListTile(
          key: const Key('epub-look-battery'),
          title: Text(AppStrings.epubStatusBatteryTitle),
          value: look.showBattery,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16),
          onChanged: (on) => unawaited(_set(look.copyWith(showBattery: on))),
        ),
        const SizedBox(height: 8),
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

  /// The faces, each named in itself.
  Widget _fonts(EpubLook look) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.epubFontTitle,
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final font in EpubFont.values)
              ChoiceChip(
                key: Key('epub-look-font-${font.name}'),
                label: Text(
                  epubFontLabel(font),
                  style: TextStyle(
                    fontFamily: epubFontFamily(font).family,
                    fontFamilyFallback: epubFontFamily(font).fallback,
                  ),
                ),
                selected: look.font == font,
                onSelected: (_) => unawaited(_set(look.copyWith(font: font))),
              ),
          ],
        ),
      ],
    ),
  );

  /// The text size, shown on the book as the slider moves.
  Widget _size(EpubLook look) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                AppStrings.epubTextSizeTitle,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ),
            Text(AppStrings.textScaleValue(look.textScale)),
          ],
        ),
        Slider(
          key: const Key('epub-look-size'),
          value: look.textScale,
          min: minTextScale,
          max: maxBookTextScale,
          divisions: _textScaleSteps,
          onChanged: (scale) => _preview(look.copyWith(textScale: scale)),
          onChangeEnd: (scale) =>
              unawaited(_set(look.copyWith(textScale: scale))),
        ),
      ],
    ),
  );
}

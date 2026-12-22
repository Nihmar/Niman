import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:niman/src/comic/comic_look.dart';
import 'package:niman/src/core/language.dart';
import 'package:niman/src/core/settings/library_config.dart';
import 'package:niman/src/core/week_start.dart';
import 'package:niman/src/epub/epub_look.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/ui/action_sheet.dart';
import 'package:niman/src/ui/close_to_tray.dart';
import 'package:niman/src/ui/comic_labels.dart';
import 'package:niman/src/ui/comic_look_sheet.dart';
import 'package:niman/src/ui/epub_look_sheet.dart';
import 'package:niman/src/ui/pointer_density.dart';
import 'package:niman/src/ui/settings_area.dart';
import 'package:niman/src/ui/settings_keys.dart';
import 'package:niman/src/ui/settings_rows.dart';
import 'package:niman/src/ui/settings_slider_row.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/tree_boxes.dart';

/// The Appearance area of the settings home (issue #104): the app's own
/// look — language, the interface text size, the books' own look (#280), the
/// comics' (#1420)
/// and, on the desktops, what the window's × does. The colors have their
/// own area (issue #269).
final class SettingsAppearanceScreen extends StatefulWidget {
  /// Creates the screen for [controller]'s library session.
  const new({required this.controller, this.highlight, super.key});

  /// The session holding the settings.
  final LibrarySession controller;

  /// The row the settings search landed on, flashed once.
  final Key? highlight;

  @override
  State<SettingsAppearanceScreen> createState() =>
      _SettingsAppearanceScreenState();
}

final class _SettingsAppearanceScreenState
    extends State<SettingsAppearanceScreen> {
  AppLanguage _language = AppLanguage.system;
  WeekStart _weekStart = WeekStart.system;
  double _uiTextScale = defaultTextScale;
  EpubLook _epubLook = const EpubLook();
  ComicLook _comicLook = const ComicLook();
  bool _closeToTray = true;
  bool _treeBoxes = false;

  /// The tray is the desktops': elsewhere there is nothing to close into.
  static final bool _hasTray = Platform.isLinux || Platform.isWindows;

  /// Steps of 5% between [minTextScale] and [maxTextScale]: fine enough
  /// to land on a size that fits, coarse enough to be hit on a phone.
  static final int _textScaleSteps = ((maxTextScale - minTextScale) * 20)
      .round();

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    final controller = widget.controller;
    final language = await controller.appSettings.language;
    final weekStart = await controller.librarySettings.weekStart;
    final uiTextScale = await controller.librarySettings.uiTextScale;
    final epubLook = await controller.librarySettings.epubLook;
    final comicLook = await controller.librarySettings.comicLook;
    final closeToTray = await controller.appSettings.closeToTray;
    final treeBoxes = await controller.librarySettings.treeBoxes;
    if (!mounted) return;
    setState(() {
      _language = language;
      _weekStart = weekStart;
      _uiTextScale = uiTextScale;
      _epubLook = epubLook;
      _comicLook = comicLook;
      _closeToTray = closeToTray;
      _treeBoxes = treeBoxes;
    });
  }

  /// Persists the UI language and applies it immediately (T-L10N-04):
  /// the app root listens to [AppLanguages] and rebuilds every screen.
  Future<void> _setLanguage(AppLanguage language) async {
    await widget.controller.appSettings.setLanguage(language);
    AppLanguages.choice = language;
    if (mounted) {
      setState(() => _language = language);
    }
  }

  /// Asks which language the app speaks in.
  Future<void> _chooseLanguage() async {
    final language = await showSettingsChoice<AppLanguage>(
      context,
      dialogKey: const Key('language-dialog'),
      title: AppStrings.languageTitle,
      subtitle: AppStrings.languageSubtitle,
      current: _language,
      options: [
        SettingsOption(
          AppLanguage.system,
          AppStrings.languageName(AppLanguage.system),
        ),
        for (final language in AppLanguages.supported)
          SettingsOption(language, AppStrings.languageName(language)),
      ],
    );
    if (language != null) await _setLanguage(language);
  }

  /// Asks which day the calendars start the week on (#566).
  Future<void> _chooseWeekStart() async {
    final start = await showSettingsChoice<WeekStart>(
      context,
      dialogKey: const Key('week-start-dialog'),
      title: AppStrings.weekStartTitle,
      subtitle: AppStrings.weekStartSubtitle,
      current: _weekStart,
      options: [
        for (final start in WeekStart.values)
          SettingsOption(start, AppStrings.weekStartName(start)),
      ],
    );
    if (start == null) return;
    await widget.controller.librarySettings.setWeekStart(start);
    if (mounted) setState(() => _weekStart = start);
  }

  /// Asks how large the interface text should be.
  Future<void> _chooseUiTextScale() async {
    final scale = await showSettingsSlider(
      context,
      dialogKey: const Key('ui-text-scale-dialog'),
      sliderKey: const Key('ui-text-scale-slider'),
      title: AppStrings.uiTextScaleTitle,
      subtitle: AppStrings.uiTextScaleSubtitle,
      current: _uiTextScale,
      min: minTextScale,
      max: maxTextScale,
      divisions: _textScaleSteps,
      format: AppStrings.textScaleValue,
    );
    if (scale == null) return;
    await _setUiTextScale(scale);
  }

  Future<void> _setUiTextScale(double scale) async {
    await widget.controller.librarySettings.setUiTextScale(scale);
    if (mounted) setState(() => _uiTextScale = scale);
  }

  /// The sheet the book's Aa button opens, on the same values; a pointer's
  /// menu grows from the row, [anchor].
  Future<void> _editEpubLook(Rect? anchor) async {
    final controller = widget.controller;
    await showEpubLookSheet(context, session: controller, anchor: anchor);
    final look = await controller.librarySettings.epubLook;
    if (mounted) setState(() => _epubLook = look);
  }

  /// The sheet the comic's look button opens, over all the comics: there is
  /// no comic here to set. A pointer's menu grows from the row, [anchor].
  Future<void> _editComicLook(Rect? anchor) async {
    final controller = widget.controller;
    await showComicLookSheet(context, session: controller, anchor: anchor);
    final look = await controller.librarySettings.comicLook;
    if (mounted) setState(() => _comicLook = look);
  }

  /// Persists the Files list's boxes (#1549); the shell redraws the tree
  /// through the session's event.
  Future<void> _setTreeBoxes({required bool enabled}) async {
    final controller = widget.controller;
    await controller.librarySettings.setTreeBoxes(enabled: enabled);
    controller.notify();
    if (mounted) setState(() => _treeBoxes = enabled);
  }

  Future<void> _setCloseToTray({required bool enabled}) async {
    await widget.controller.appSettings.setCloseToTray(enabled: enabled);
    CloseToTray.enabled.value = enabled;
    if (mounted) setState(() => _closeToTray = enabled);
  }

  /// Keeps [look] as the books' look: the switches under the look's row
  /// (#1414), which an open book follows at once.
  Future<void> _setEpubLook(EpubLook look) async {
    await widget.controller.librarySettings.setEpubLook(look);
    if (mounted) setState(() => _epubLook = look);
  }

  @override
  Widget build(BuildContext context) {
    return SettingsAreaShell(
      title: AppStrings.settingsSectionAppearance,
      controller: widget.controller,
      highlight: widget.highlight,
      body: ListView(
        padding: const EdgeInsets.only(bottom: 16),
        children: [
          HighlightRow(
            key: SettingsKeys.language,
            child: SettingsValueRow(
              title: AppStrings.languageTitle,
              subtitle: AppStrings.languageSubtitle,
              value: AppStrings.languageName(_language),
              onTap: () => unawaited(_chooseLanguage()),
            ),
          ),
          HighlightRow(
            key: SettingsKeys.weekStart,
            child: SettingsValueRow(
              title: AppStrings.weekStartTitle,
              subtitle: AppStrings.weekStartSubtitle,
              value: AppStrings.weekStartName(_weekStart),
              onTap: () => unawaited(_chooseWeekStart()),
            ),
          ),
          HighlightRow(
            key: SettingsKeys.uiTextScale,
            // A desktop's slider sits in the row (#712).
            child: pointerDense(Theme.of(context))
                ? SettingsSliderRow(
                    sliderKey: const Key('ui-text-scale-slider'),
                    title: AppStrings.uiTextScaleTitle,
                    subtitle: AppStrings.uiTextScaleSubtitle,
                    value: _uiTextScale,
                    min: minTextScale,
                    max: maxTextScale,
                    divisions: _textScaleSteps,
                    format: AppStrings.textScaleValue,
                    onChanged: (scale) => unawaited(_setUiTextScale(scale)),
                  )
                : SettingsValueRow(
                    title: AppStrings.uiTextScaleTitle,
                    subtitle: AppStrings.uiTextScaleSubtitle,
                    value: AppStrings.textScaleValue(_uiTextScale),
                    onTap: () => unawaited(_chooseUiTextScale()),
                  ),
          ),
          HighlightRow(
            key: SettingsKeys.epubLook,
            child: Builder(
              builder: (row) => SettingsValueRow(
                title: AppStrings.epubLookTitle,
                subtitle: AppStrings.epubLookSubtitle,
                value: epubLookSummary(_epubLook),
                onTap: () => unawaited(_editEpubLook(menuAnchorOf(row))),
              ),
            ),
          ),
          // The comics' own look (#1420): the sheet holds the clock and the
          // battery too, which the books have rows of their own for.
          HighlightRow(
            key: SettingsKeys.comicLook,
            child: Builder(
              builder: (row) => SettingsValueRow(
                title: AppStrings.comicLookTitle,
                subtitle: AppStrings.comicLookSubtitle,
                value: comicLookSummary(_comicLook),
                onTap: () => unawaited(_editComicLook(menuAnchorOf(row))),
              ),
            ),
          ),
          // Full screen has no system status bar (#1414): the reader asks
          // here for the clock and the battery on the book instead.
          HighlightRow(
            key: SettingsKeys.epubStatusClock,
            child: SettingsSwitchRow(
              title: AppStrings.epubStatusClockTitle,
              description: AppStrings.epubStatusSubtitle,
              value: _epubLook.showClock,
              onChanged: (on) =>
                  unawaited(_setEpubLook(_epubLook.copyWith(showClock: on))),
            ),
          ),
          HighlightRow(
            key: SettingsKeys.epubStatusBattery,
            child: SettingsSwitchRow(
              title: AppStrings.epubStatusBatteryTitle,
              description: AppStrings.epubStatusSubtitle,
              value: _epubLook.showBattery,
              onChanged: (on) =>
                  unawaited(_setEpubLook(_epubLook.copyWith(showBattery: on))),
            ),
          ),
          // The desktops only (#1549): a phone and a tablet select by touch,
          // and show the boxes when they do.
          if (offersTreeBoxes)
            HighlightRow(
              key: SettingsKeys.treeBoxes,
              child: SettingsSwitchRow(
                title: AppStrings.treeBoxesTitle,
                description: AppStrings.treeBoxesSubtitle,
                value: _treeBoxes,
                onChanged: (value) => unawaited(_setTreeBoxes(enabled: value)),
              ),
            ),
          // The window's × (#209): the desktops only, where there is a
          // tray to hide into.
          if (_hasTray)
            HighlightRow(
              key: SettingsKeys.closeToTray,
              child: SettingsSwitchRow(
                title: AppStrings.closeToTrayTitle,
                description: AppStrings.closeToTraySubtitle,
                value: _closeToTray,
                onChanged: (value) =>
                    unawaited(_setCloseToTray(enabled: value)),
              ),
            ),
        ],
      ),
    );
  }
}

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/comic/comic_look.dart';
import 'package:niman/src/core/settings/library_config.dart';
import 'package:niman/src/core/week_start.dart';
import 'package:niman/src/epub/epub_look.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/ui/action_sheet.dart';
import 'package:niman/src/ui/comic_labels.dart';
import 'package:niman/src/ui/comic_look_sheet.dart';
import 'package:niman/src/ui/epub_look_sheet.dart';
import 'package:niman/src/ui/holidays/holiday_settings.dart';
import 'package:niman/src/ui/pointer_density.dart';
import 'package:niman/src/ui/settings_area.dart';
import 'package:niman/src/ui/settings_keys.dart';
import 'package:niman/src/ui/settings_rows.dart';
import 'package:niman/src/ui/settings_rows_section.dart';
import 'package:niman/src/ui/settings_slider_row.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/tree_boxes.dart';

/// The Look and reading area of the settings (issue #104): how large the
/// interface reads, the day the calendars start on, the books' own look (#280)
/// and the comics' (#1420). The library's, and all but the calendars' day kept
/// on this device: each section says which. The colors have their own area
/// (issue #269).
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
  WeekStart _weekStart = WeekStart.system;
  double _uiTextScale = defaultTextScale;
  EpubLook _epubLook = const EpubLook();
  ComicLook _comicLook = const ComicLook();
  bool _treeBoxes = false;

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
    final weekStart = await controller.librarySettings.weekStart;
    final uiTextScale = await controller.librarySettings.uiTextScale;
    final epubLook = await controller.librarySettings.epubLook;
    final comicLook = await controller.librarySettings.comicLook;
    final treeBoxes = await controller.librarySettings.treeBoxes;
    if (!mounted) return;
    setState(() {
      _weekStart = weekStart;
      _uiTextScale = uiTextScale;
      _epubLook = epubLook;
      _comicLook = comicLook;
      _treeBoxes = treeBoxes;
    });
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
      library: true,
      highlight: widget.highlight,
      body: ListView(
        padding: const EdgeInsets.only(bottom: 16),
        children: [
          SettingsRowsSection(
            title: AppStrings.themeEditorChrome,
            scope: SettingsScope.device,
            rows: [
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
              // The desktops only (#1549): a phone and a tablet select by
              // touch, and show the boxes when they do.
              if (offersTreeBoxes)
                HighlightRow(
                  key: SettingsKeys.treeBoxes,
                  child: SettingsSwitchRow(
                    title: AppStrings.treeBoxesTitle,
                    description: AppStrings.treeBoxesSubtitle,
                    value: _treeBoxes,
                    onChanged: (value) =>
                        unawaited(_setTreeBoxes(enabled: value)),
                  ),
                ),
            ],
          ),
          HolidaySettingsSection(controller: widget.controller),
          SettingsRowsSection(
            title: AppStrings.settingsSectionCalendars,
            scope: SettingsScope.library,
            rows: [
              HighlightRow(
                key: SettingsKeys.weekStart,
                child: SettingsValueRow(
                  title: AppStrings.weekStartTitle,
                  subtitle: AppStrings.weekStartSubtitle,
                  value: AppStrings.weekStartName(_weekStart),
                  onTap: () => unawaited(_chooseWeekStart()),
                ),
              ),
            ],
          ),
          SettingsRowsSection(
            title: AppStrings.tabShelf,
            scope: SettingsScope.device,
            rows: [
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
              // Full screen has no system status bar (#1414): the reader asks
              // here for the clock and the battery on the book instead.
              HighlightRow(
                key: SettingsKeys.epubStatusClock,
                child: SettingsSwitchRow(
                  title: AppStrings.epubStatusClockTitle,
                  description: AppStrings.epubStatusSubtitle,
                  value: _epubLook.showClock,
                  onChanged: (on) => unawaited(
                    _setEpubLook(_epubLook.copyWith(showClock: on)),
                  ),
                ),
              ),
              HighlightRow(
                key: SettingsKeys.epubStatusBattery,
                child: SettingsSwitchRow(
                  title: AppStrings.epubStatusBatteryTitle,
                  description: AppStrings.epubStatusSubtitle,
                  value: _epubLook.showBattery,
                  onChanged: (on) => unawaited(
                    _setEpubLook(_epubLook.copyWith(showBattery: on)),
                  ),
                ),
              ),
            ],
          ),
          SettingsRowsSection(
            title: AppStrings.shelfComics,
            scope: SettingsScope.device,
            rows: [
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
            ],
          ),
        ],
      ),
    );
  }
}

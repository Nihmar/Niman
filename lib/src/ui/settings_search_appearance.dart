import 'package:niman/src/core/theme.dart';
import 'package:niman/src/core/week_start.dart';
import 'package:niman/src/epub/epub_spacing.dart';
import 'package:niman/src/holidays/holiday.dart';
import 'package:niman/src/ui/comic_labels.dart';
import 'package:niman/src/ui/epub_look_sheet.dart';
import 'package:niman/src/ui/epub_look_slider.dart';
import 'package:niman/src/ui/holidays/holiday_decorations.dart';
import 'package:niman/src/ui/holidays/holiday_settings.dart';
import 'package:niman/src/ui/settings_areas.dart';
import 'package:niman/src/ui/settings_keys.dart';
import 'package:niman/src/ui/settings_search_row.dart';
import 'package:niman/src/ui/settings_search_scope.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/theme/theme_row.dart';
import 'package:niman/src/ui/tree_boxes.dart';

/// The settings search's rows of Look and reading and Themes (#104), in
/// the order the search lists them.
List<SettingsSearchRow> appearanceSearchRows(SettingsSearchScope scope) {
  final controller = scope.controller;
  return [
    SettingsSearchRow(
      title: AppStrings.weekStartTitle,
      keywords: WeekStart.values.map(AppStrings.weekStartName).join(', '),
      rowKey: SettingsKeys.weekStart,
      value: () async =>
          AppStrings.weekStartName(await controller.librarySettings.weekStart),
      areaId: SettingsAreaId.appearance,
    ),
    SettingsSearchRow(
      title: AppStrings.themeBrightnessTitle,
      keywords: [
        AppStrings.themeBrightnessDay,
        AppStrings.themeBrightnessNight,
      ].join(', '),
      rowKey: SettingsKeys.brightness,
      value: () async => switch (await controller.appSettings.themeBrightness) {
        AppBrightness.system => AppStrings.themeBrightnessSystem,
        AppBrightness.day => AppStrings.themeBrightnessDay,
        AppBrightness.night => AppStrings.themeBrightnessNight,
      },
      areaId: SettingsAreaId.themes,
    ),
    SettingsSearchRow(
      title: AppStrings.themeTitle,
      keywords: '${AppStrings.themeNewTitle}, ${AppStrings.themeImport}',
      rowKey: SettingsKeys.theme,
      value: () async => themeLabel(await controller.appSettings.theme),
      areaId: SettingsAreaId.themes,
    ),
    SettingsSearchRow(
      title: AppStrings.uiTextScaleTitle,
      keywords: AppStrings.settingsWordsTextSize,
      rowKey: SettingsKeys.uiTextScale,
      value: () async => AppStrings.textScaleValue(
        await controller.librarySettings.uiTextScale,
      ),
      areaId: SettingsAreaId.appearance,
    ),
    SettingsSearchRow(
      title: AppStrings.epubLookTitle,
      keywords:
          'font, ${AppStrings.settingsWordsThemes}, '
          '${AppStrings.settingsWordsTextSize}, '
          '${EpubMeasure.values.map(epubMeasureTitle).join(', ')}, '
          '${AppStrings.epubJustifyTitle}',
      rowKey: SettingsKeys.epubLook,
      value: () async =>
          epubLookSummary(await controller.librarySettings.epubLook),
      areaId: SettingsAreaId.appearance,
    ),
    SettingsSearchRow(
      title: AppStrings.epubStatusClockTitle,
      keywords: AppStrings.settingsWordsClock,
      rowKey: SettingsKeys.epubStatusClock,
      value: () async => scope.onOff(
        on: (await controller.librarySettings.epubLook).showClock,
      ),
      areaId: SettingsAreaId.appearance,
    ),
    SettingsSearchRow(
      title: AppStrings.epubStatusBatteryTitle,
      rowKey: SettingsKeys.epubStatusBattery,
      value: () async => scope.onOff(
        on: (await controller.librarySettings.epubLook).showBattery,
      ),
      areaId: SettingsAreaId.appearance,
    ),
    SettingsSearchRow(
      title: AppStrings.comicLookTitle,
      keywords: 'CBZ, CBR',
      rowKey: SettingsKeys.comicLook,
      value: () async =>
          comicLookSummary(await controller.librarySettings.comicLook),
      areaId: SettingsAreaId.appearance,
    ),
    SettingsSearchRow(
      title: AppStrings.holidaysShownTitle,
      keywords: Holiday.values.map(AppStrings.holidayName).join(', '),
      rowKey: SettingsKeys.holidays,
      value: () async => scope.onOff(on: HolidayDecorations.kept.shown),
      areaId: SettingsAreaId.appearance,
    ),
    SettingsSearchRow(
      title: AppStrings.holidaysMotionTitle,
      keywords: AppStrings.holidaysTitle,
      rowKey: SettingsKeys.holidayMotion,
      value: () async => scope.onOff(on: HolidayDecorations.kept.motion),
      areaId: SettingsAreaId.appearance,
    ),
    SettingsSearchRow(
      title: AppStrings.holidaysDaysTitle,
      keywords: AppStrings.holidaysTitle,
      rowKey: SettingsKeys.holidayDays,
      value: () async => holidayDaysValue(),
      areaId: SettingsAreaId.appearance,
    ),
    // The desktops only (#1549): elsewhere the selection brings its boxes.
    if (offersTreeBoxes)
      SettingsSearchRow(
        title: AppStrings.treeBoxesTitle,
        rowKey: SettingsKeys.treeBoxes,
        value: () async =>
            scope.onOff(on: await controller.librarySettings.treeBoxes),
        areaId: SettingsAreaId.appearance,
      ),
  ];
}

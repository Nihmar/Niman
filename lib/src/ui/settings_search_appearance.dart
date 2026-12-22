import 'dart:io';

import 'package:niman/src/core/theme.dart';
import 'package:niman/src/ui/comic_labels.dart';
import 'package:niman/src/ui/epub_look_sheet.dart';
import 'package:niman/src/ui/settings_areas.dart';
import 'package:niman/src/ui/settings_keys.dart';
import 'package:niman/src/ui/settings_search_row.dart';
import 'package:niman/src/ui/settings_search_scope.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/theme/theme_row.dart';
import 'package:niman/src/ui/tree_boxes.dart';

/// The settings search's rows of Appearance and Themes (#104), in the
/// order the search lists them.
List<SettingsSearchRow> appearanceSearchRows(SettingsSearchScope scope) {
  final controller = scope.controller;
  return [
    SettingsSearchRow(
      title: AppStrings.languageTitle,
      rowKey: SettingsKeys.language,
      value: () async =>
          AppStrings.languageName(await controller.appSettings.language),
      areaId: SettingsAreaId.appearance,
    ),
    SettingsSearchRow(
      title: AppStrings.weekStartTitle,
      rowKey: SettingsKeys.weekStart,
      value: () async =>
          AppStrings.weekStartName(await controller.librarySettings.weekStart),
      areaId: SettingsAreaId.appearance,
    ),
    SettingsSearchRow(
      title: AppStrings.themeBrightnessTitle,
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
      rowKey: SettingsKeys.theme,
      value: () async => themeLabel(await controller.appSettings.theme),
      areaId: SettingsAreaId.themes,
    ),
    SettingsSearchRow(
      title: AppStrings.uiTextScaleTitle,
      rowKey: SettingsKeys.uiTextScale,
      value: () async => AppStrings.textScaleValue(
        await controller.librarySettings.uiTextScale,
      ),
      areaId: SettingsAreaId.appearance,
    ),
    SettingsSearchRow(
      title: AppStrings.epubLookTitle,
      rowKey: SettingsKeys.epubLook,
      value: () async =>
          epubLookSummary(await controller.librarySettings.epubLook),
      areaId: SettingsAreaId.appearance,
    ),
    SettingsSearchRow(
      title: AppStrings.epubStatusClockTitle,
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
      rowKey: SettingsKeys.comicLook,
      value: () async =>
          comicLookSummary(await controller.librarySettings.comicLook),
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
    // The desktops only (#209): elsewhere there is no tray to close into.
    if (Platform.isLinux || Platform.isWindows)
      SettingsSearchRow(
        title: AppStrings.closeToTrayTitle,
        rowKey: SettingsKeys.closeToTray,
        value: () async =>
            scope.onOff(on: await controller.appSettings.closeToTray),
        areaId: SettingsAreaId.appearance,
      ),
  ];
}

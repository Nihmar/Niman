import 'package:niman/src/core/app_channel.dart';
import 'package:niman/src/core/changelog.dart';
import 'package:niman/src/ui/settings_areas.dart';
import 'package:niman/src/ui/settings_keys.dart';
import 'package:niman/src/ui/settings_search_row.dart';
import 'package:niman/src/ui/settings_search_scope.dart';
import 'package:niman/src/ui/strings.dart';

/// The settings search's rows of Updates — where the app updates itself
/// — and Diagnostics (#104), in the order the search lists them.
List<SettingsSearchRow> diagnosticsSearchRows(SettingsSearchScope scope) {
  final controller = scope.controller;
  return [
    if (appUpdatesItself) ...[
      SettingsSearchRow(
        title: AppStrings.autoUpdateTitle,
        rowKey: SettingsKeys.autoUpdate,
        value: () async =>
            scope.onOff(on: await controller.appSettings.autoUpdateEnabled),
        areaId: SettingsAreaId.updates,
      ),
      SettingsSearchRow(
        title: AppStrings.checkForUpdatesTitle,
        rowKey: SettingsKeys.checkUpdates,
        areaId: SettingsAreaId.updates,
      ),
    ] else if (updatesFromReleasePage)
      SettingsSearchRow(
        title: AppStrings.updateReleasePage,
        rowKey: SettingsKeys.releasePage,
        areaId: SettingsAreaId.updates,
      ),
    SettingsSearchRow(
      title: AppStrings.debugLogsTitle,
      keywords: 'log',
      rowKey: SettingsKeys.debugLogs,
      value: () async =>
          scope.onOff(on: await controller.appSettings.debugLogsEnabled),
      areaId: SettingsAreaId.diagnostics,
    ),
    SettingsSearchRow(
      title: AppStrings.exportLogTitle,
      keywords: 'log',
      rowKey: SettingsKeys.exportLog,
      areaId: SettingsAreaId.diagnostics,
    ),
    SettingsSearchRow(
      title: AppStrings.versionTitle,
      areaId: SettingsAreaId.diagnostics,
      rowKey: SettingsKeys.appVersion,
      value: appVersion,
    ),
    SettingsSearchRow(
      title: AppStrings.changelogTitle,
      rowKey: SettingsKeys.changelog,
      areaId: SettingsAreaId.diagnostics,
    ),
    SettingsSearchRow(
      title: AppStrings.cheatsheetTitle,
      rowKey: SettingsKeys.cheatsheet,
      areaId: SettingsAreaId.diagnostics,
    ),
    SettingsSearchRow(
      title: AppStrings.welcomeDeckCommand,
      rowKey: SettingsKeys.welcomeDeck,
      areaId: SettingsAreaId.diagnostics,
    ),
    SettingsSearchRow(
      title: AppStrings.welcomeTourCommand,
      rowKey: SettingsKeys.welcomeTour,
      areaId: SettingsAreaId.diagnostics,
    ),
  ];
}

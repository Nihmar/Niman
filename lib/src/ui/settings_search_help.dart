import 'package:niman/src/core/changelog.dart';
import 'package:niman/src/ui/settings_areas.dart';
import 'package:niman/src/ui/settings_keys.dart';
import 'package:niman/src/ui/settings_search_row.dart';
import 'package:niman/src/ui/settings_search_scope.dart';
import 'package:niman/src/ui/strings.dart';

/// The settings search's rows of Help and info (#104), in the order the search
/// lists them.
List<SettingsSearchRow> helpSearchRows(SettingsSearchScope scope) {
  final controller = scope.controller;
  return [
    SettingsSearchRow(
      title: AppStrings.commandsTitle,
      keywords: 'palette',
      rowKey: SettingsKeys.commands,
      areaId: SettingsAreaId.help,
    ),
    SettingsSearchRow(
      title: AppStrings.versionTitle,
      areaId: SettingsAreaId.help,
      rowKey: SettingsKeys.appVersion,
      value: appVersion,
    ),
    SettingsSearchRow(
      title: AppStrings.changelogTitle,
      rowKey: SettingsKeys.changelog,
      areaId: SettingsAreaId.help,
    ),
    SettingsSearchRow(
      title: AppStrings.cheatsheetTitle,
      rowKey: SettingsKeys.cheatsheet,
      areaId: SettingsAreaId.help,
    ),
    SettingsSearchRow(
      title: AppStrings.welcomeDeckCommand,
      rowKey: SettingsKeys.welcomeDeck,
      areaId: SettingsAreaId.help,
    ),
    SettingsSearchRow(
      title: AppStrings.welcomeTourCommand,
      rowKey: SettingsKeys.welcomeTour,
      areaId: SettingsAreaId.help,
    ),
    SettingsSearchRow(
      title: AppStrings.debugLogsTitle,
      keywords: 'log',
      rowKey: SettingsKeys.debugLogs,
      value: () async =>
          scope.onOff(on: await controller.appSettings.debugLogsEnabled),
      areaId: SettingsAreaId.help,
    ),
    SettingsSearchRow(
      title: AppStrings.exportLogTitle,
      keywords: 'log',
      rowKey: SettingsKeys.exportLog,
      areaId: SettingsAreaId.help,
    ),
  ];
}

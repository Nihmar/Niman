import 'package:niman/src/core/app_channel.dart';
import 'package:niman/src/ui/close_to_tray.dart';
import 'package:niman/src/ui/keep_open.dart';
import 'package:niman/src/ui/settings_areas.dart';
import 'package:niman/src/ui/settings_keys.dart';
import 'package:niman/src/ui/settings_search_row.dart';
import 'package:niman/src/ui/settings_search_scope.dart';
import 'package:niman/src/ui/strings.dart';

/// The settings search's rows of General (#104), in the order the search
/// lists them: the updates' as the build and the platform have them.
List<SettingsSearchRow> generalSearchRows(SettingsSearchScope scope) {
  final settings = scope.controller.appSettings;
  return [
    SettingsSearchRow(
      title: AppStrings.languageTitle,
      keywords: 'language',
      rowKey: SettingsKeys.language,
      value: () async => AppStrings.languageName(await settings.language),
      areaId: SettingsAreaId.general,
    ),
    if (CloseToTray.offered)
      SettingsSearchRow(
        title: AppStrings.closeToTrayTitle,
        keywords: 'tray, ${AppStrings.settingsWordsTray}',
        rowKey: SettingsKeys.closeToTray,
        value: () async => scope.onOff(on: await settings.closeToTray),
        areaId: SettingsAreaId.general,
      ),
    if (KeepOpen.offered)
      SettingsSearchRow(
        title: AppStrings.keepOpenTitle,
        keywords: 'background, notification',
        rowKey: SettingsKeys.keepOpen,
        value: () async => scope.onOff(on: await settings.keepOpen),
        areaId: SettingsAreaId.general,
      ),
    if (appUpdatesItself) ...[
      SettingsSearchRow(
        title: AppStrings.autoUpdateTitle,
        rowKey: SettingsKeys.autoUpdate,
        value: () async => scope.onOff(on: await settings.autoUpdateEnabled),
        areaId: SettingsAreaId.general,
      ),
      SettingsSearchRow(
        title: AppStrings.checkForUpdatesTitle,
        rowKey: SettingsKeys.checkUpdates,
        areaId: SettingsAreaId.general,
      ),
    ] else if (updatesFromReleasePage)
      SettingsSearchRow(
        title: AppStrings.updateReleasePage,
        keywords: AppStrings.settingsSectionUpdates,
        rowKey: SettingsKeys.releasePage,
        areaId: SettingsAreaId.general,
      ),
  ];
}

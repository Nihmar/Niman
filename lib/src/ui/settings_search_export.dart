import 'package:niman/src/ui/settings_areas.dart';
import 'package:niman/src/ui/settings_exports.dart';
import 'package:niman/src/ui/settings_keys.dart';
import 'package:niman/src/ui/settings_search_entry.dart';
import 'package:niman/src/ui/settings_search_scope.dart';
import 'package:niman/src/ui/strings.dart';

/// The settings search's rows of Export (#1285), in the order the search
/// lists them: the two exports (#1411) only where a shell gives [exports].
List<SettingsSearchEntry> exportSearchEntries(
  SettingsSearchScope scope, {
  SettingsExports? exports,
}) {
  final controller = scope.controller;
  return [
    if (exports != null) ...[
      SettingsSearchEntry(
        title: AppStrings.exportNoteTitle,
        area: AppStrings.settingsSectionExport,
        rowKey: SettingsKeys.exportNote,
        value: scope.noValue,
        areaId: SettingsAreaId.export,
        open: () =>
            scope.openArea(SettingsAreaId.export, SettingsKeys.exportNote),
      ),
      SettingsSearchEntry(
        title: AppStrings.exportLibraryTitle,
        area: AppStrings.settingsSectionExport,
        rowKey: SettingsKeys.exportLibrary,
        value: scope.noValue,
        areaId: SettingsAreaId.export,
        open: () =>
            scope.openArea(SettingsAreaId.export, SettingsKeys.exportLibrary),
      ),
    ],
    SettingsSearchEntry(
      title: AppStrings.pdfPaperTitle,
      area: AppStrings.settingsSectionExport,
      rowKey: SettingsKeys.pdfPaper,
      value: () async =>
          AppStrings.paperSizeName(await controller.appSettings.pdfPaper),
      areaId: SettingsAreaId.export,
      open: () => scope.openArea(SettingsAreaId.export, SettingsKeys.pdfPaper),
    ),
  ];
}

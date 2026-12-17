import 'package:niman/src/ui/settings_areas.dart';
import 'package:niman/src/ui/settings_convert.dart';
import 'package:niman/src/ui/settings_keys.dart';
import 'package:niman/src/ui/settings_search_entry.dart';
import 'package:niman/src/ui/settings_search_scope.dart';
import 'package:niman/src/ui/strings.dart';

/// The settings search's rows of Export (#1285), in the order the search
/// lists them: the two conversions (#1411, #1548) only where a shell gives
/// [convert].
List<SettingsSearchEntry> exportSearchEntries(
  SettingsSearchScope scope, {
  SettingsConvert? convert,
}) {
  final controller = scope.controller;
  return [
    if (convert != null) ...[
      SettingsSearchEntry(
        title: AppStrings.convertCommand,
        keywords: _exportWords,
        area: AppStrings.settingsSectionExport,
        rowKey: SettingsKeys.exportNote,
        value: scope.noValue,
        areaId: SettingsAreaId.export,
        open: () =>
            scope.openArea(SettingsAreaId.export, SettingsKeys.exportNote),
      ),
      SettingsSearchEntry(
        title: AppStrings.convertLibraryCommand,
        keywords: _exportWords,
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

/// What the rows were called when they were exports, in the words of the
/// language, and the formats they made: the search still finds them (#1548).
String get _exportWords =>
    '${AppStrings.exportNoteTitle} ${AppStrings.exportLibraryTitle} '
    '${AppStrings.exportFormatMarkdown} ${AppStrings.exportFormatEpub} '
    '${AppStrings.exportFormatPdf} ${AppStrings.exportFormatHtml} export';

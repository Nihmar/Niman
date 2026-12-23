import 'package:niman/src/ui/settings_areas.dart';
import 'package:niman/src/ui/settings_convert.dart';
import 'package:niman/src/ui/settings_keys.dart';
import 'package:niman/src/ui/settings_search_row.dart';
import 'package:niman/src/ui/settings_search_scope.dart';
import 'package:niman/src/ui/strings.dart';

/// The settings search's rows of Import, convert, export, in the order the
/// search lists them: the conversions (#1411, #1548) only where a shell gives
/// [convert].
List<SettingsSearchRow> transferSearchRows(
  SettingsSearchScope scope, {
  SettingsConvert? convert,
}) {
  final controller = scope.controller;
  return [
    SettingsSearchRow(
      title: AppStrings.notionImportTitle,
      rowKey: SettingsKeys.notionImport,
      areaId: SettingsAreaId.transfer,
    ),
    SettingsSearchRow(
      title: AppStrings.importFolderSettingsTitle,
      rowKey: SettingsKeys.importFolder,
      areaId: SettingsAreaId.transfer,
    ),
    if (convert != null) ...[
      SettingsSearchRow(
        title: AppStrings.convertCommand,
        keywords: _exportWords,
        rowKey: SettingsKeys.exportNote,
        areaId: SettingsAreaId.transfer,
      ),
      SettingsSearchRow(
        title: AppStrings.convertLibraryCommand,
        keywords: _exportWords,
        rowKey: SettingsKeys.exportLibrary,
        areaId: SettingsAreaId.transfer,
      ),
      SettingsSearchRow(
        title: AppStrings.convertBookCommand,
        keywords:
            '${AppStrings.epubConvertSettingsTitle}, '
            '${AppStrings.epubConvertCommand}, EPUB, Markdown',
        rowKey: SettingsKeys.epubConvert,
        areaId: SettingsAreaId.transfer,
      ),
      SettingsSearchRow(
        title: AppStrings.convertPageCommand,
        keywords:
            '${AppStrings.htmlConvertSettingsTitle}, '
            '${AppStrings.htmlConvertCommand}, HTML, Markdown, PDF, EPUB',
        rowKey: SettingsKeys.htmlConvert,
        areaId: SettingsAreaId.transfer,
      ),
    ],
    SettingsSearchRow(
      title: AppStrings.pdfPaperTitle,
      keywords: 'PDF',
      rowKey: SettingsKeys.pdfPaper,
      value: () async =>
          AppStrings.paperSizeName(await controller.appSettings.pdfPaper),
      areaId: SettingsAreaId.transfer,
    ),
  ];
}

/// What the rows were called when they were exports, in the words of the
/// language, and the formats they made: the search still finds them (#1548).
String get _exportWords =>
    '${AppStrings.exportNoteTitle}, ${AppStrings.exportLibraryTitle}, '
    '${AppStrings.exportFormatMarkdown}, ${AppStrings.exportFormatEpub}, '
    '${AppStrings.exportFormatPdf}, ${AppStrings.exportFormatHtml}, export';

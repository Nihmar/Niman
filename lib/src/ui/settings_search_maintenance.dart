import 'package:niman/src/ui/settings_keys.dart';
import 'package:niman/src/ui/settings_search_row.dart';
import 'package:niman/src/ui/strings.dart';

/// The settings search's rows of Maintenance (#104), in the order the
/// search lists them: switching and closing the library only with
/// [libraryRows], and the conversions of a book and a page only with
/// [convertRows].
List<SettingsSearchRow> maintenanceSearchRows({
  required bool libraryRows,
  required bool convertRows,
}) {
  return [
    // Maintenance lives on the home itself: opening one means clearing
    // the search and flashing the row in place.
    SettingsSearchRow.onHome(
      title: AppStrings.reindexTitle,
      keywords: AppStrings.settingsWordsIndex,
      rowKey: SettingsKeys.reindex,
    ),
    SettingsSearchRow.onHome(
      title: AppStrings.rebuildIndexTitle,
      keywords: AppStrings.settingsWordsIndex,
      rowKey: SettingsKeys.rebuildIndex,
    ),
    SettingsSearchRow.onHome(
      title: AppStrings.notionImportTitle,
      rowKey: SettingsKeys.notionImport,
    ),
    SettingsSearchRow.onHome(
      title: AppStrings.icsImportTitle,
      keywords: 'ICS',
      rowKey: SettingsKeys.icsImport,
    ),
    SettingsSearchRow.onHome(
      title: AppStrings.icsExportTitle,
      keywords: 'ICS',
      rowKey: SettingsKeys.icsExport,
    ),
    SettingsSearchRow.onHome(
      title: AppStrings.importFolderSettingsTitle,
      rowKey: SettingsKeys.importFolder,
    ),
    if (convertRows) ...[
      SettingsSearchRow.onHome(
        title: AppStrings.convertBookCommand,
        keywords:
            '${AppStrings.epubConvertSettingsTitle}, '
            '${AppStrings.epubConvertCommand}, EPUB, Markdown',
        rowKey: SettingsKeys.epubConvert,
      ),
      SettingsSearchRow.onHome(
        title: AppStrings.convertPageCommand,
        keywords:
            '${AppStrings.htmlConvertSettingsTitle}, '
            '${AppStrings.htmlConvertCommand}, HTML, Markdown, PDF, EPUB',
        rowKey: SettingsKeys.htmlConvert,
      ),
    ],
    if (libraryRows) ...[
      SettingsSearchRow.onHome(
        title: AppStrings.switchLibraryTitle,
        rowKey: SettingsKeys.switchLibrary,
      ),
      SettingsSearchRow.onHome(
        title: AppStrings.closeLibraryTitle,
        rowKey: SettingsKeys.closeLibrary,
      ),
    ],
  ];
}

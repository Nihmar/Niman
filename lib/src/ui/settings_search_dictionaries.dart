import 'package:niman/src/ui/settings_areas.dart';
import 'package:niman/src/ui/settings_keys.dart';
import 'package:niman/src/ui/settings_search_row.dart';
import 'package:niman/src/ui/strings.dart';

/// The settings search's rows of Dictionaries (#1382): the area itself,
/// where a dictionary is downloaded, and the note on a PDF's language.
///
/// None shows a value: what is installed is read from the folder, which a
/// search result has no business listing.
List<SettingsSearchRow> dictionarySearchRows() {
  return [
    SettingsSearchRow(
      title: AppStrings.settingsSectionDictionaries,
      rowKey: SettingsKeys.dictionaries,
      areaId: SettingsAreaId.dictionaries,
    ),
    SettingsSearchRow(
      title: AppStrings.dictionariesDownload,
      rowKey: SettingsKeys.dictionaryDownload,
      areaId: SettingsAreaId.dictionaries,
    ),
    SettingsSearchRow(
      title: AppStrings.dictionaryPdfLanguageTitle,
      rowKey: SettingsKeys.dictionaryPdfLanguage,
      areaId: SettingsAreaId.dictionaries,
    ),
  ];
}

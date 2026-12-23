import 'package:niman/src/ui/settings_keys.dart';
import 'package:niman/src/ui/settings_search_row.dart';
import 'package:niman/src/ui/strings.dart';

/// The settings search's rows of the settings home itself, after the areas
/// (#104): opening one clears the search and flashes the row in place.
List<SettingsSearchRow> homeSearchRows() => [
  SettingsSearchRow.onHome(
    title: AppStrings.switchLibraryTitle,
    rowKey: SettingsKeys.switchLibrary,
  ),
  SettingsSearchRow.onHome(
    title: AppStrings.closeLibraryTitle,
    rowKey: SettingsKeys.closeLibrary,
  ),
];

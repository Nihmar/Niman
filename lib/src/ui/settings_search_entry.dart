import 'package:flutter/foundation.dart';
import 'package:niman/src/ui/settings_areas.dart';
import 'package:niman/src/ui/settings_search_row.dart';
import 'package:niman/src/ui/strings.dart';

/// One answer of the settings search (issue #104): a [SettingsSearchRow] in
/// its place — what the search lists, and where it opens.
final class SettingsSearchEntry {
  /// [row] in [area], which belongs to the library named [libraryName] or
  /// to the app.
  new inArea(
    SettingsSearchRow row,
    SettingsArea area, {
    required String libraryName,
  }) : title = row.title,
       place = switch (area.group) {
         SettingsGroup.app => area.title,
         SettingsGroup.library =>
           '${AppStrings.settingsGroupLibrary(libraryName)} › ${area.title}',
       },
       areaId = area.id,
       rowKey = row.rowKey,
       value = row.value,
       keywords = row.keywords;

  /// [row] on the settings home, under Maintenance.
  new onHome(SettingsSearchRow row)
    : title = row.title,
      place = AppStrings.settingsGroupMaintenance,
      areaId = null,
      rowKey = row.rowKey,
      value = row.value,
      keywords = row.keywords;

  /// What it is called.
  final String title;

  /// Where it is ("Library X › Trash and history"), so nothing is changed
  /// by accident in the wrong place.
  final String place;

  /// The area it is in; null on the settings home.
  final SettingsAreaId? areaId;

  /// Its key: the highlight target on its screen.
  final Key rowKey;

  /// Reads its current value for the result line; null shows none.
  final Future<String?> Function()? value;

  /// Words that find it besides its title.
  final String keywords;

  /// Where the settings open for it.
  SettingsTarget get target => (area: areaId, row: rowKey);
}

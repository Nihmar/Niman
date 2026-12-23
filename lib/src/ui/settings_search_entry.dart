import 'package:flutter/material.dart';
import 'package:niman/src/ui/settings_areas.dart';
import 'package:niman/src/ui/settings_search_row.dart';
import 'package:niman/src/ui/settings_searchable.dart';
import 'package:niman/src/ui/strings.dart';

/// One answer of the settings search (issue #104): an area, or a
/// [SettingsSearchRow] in its place — what the search lists, and where it
/// opens.
final class SettingsSearchEntry implements SettingsSearchable {
  /// [area] itself, found by its name and by [keywords]; it belongs to the
  /// library named [libraryName] or to the app.
  new ofArea(
    SettingsArea area, {
    required this.keywords,
    required String libraryName,
  }) : title = area.title,
       areaTitle = area.title,
       place = switch (area.group) {
         SettingsGroup.app => AppStrings.settingsGroupApp,
         SettingsGroup.library => AppStrings.settingsGroupLibrary(libraryName),
       },
       icon = area.icon,
       areaId = area.id,
       isArea = true,
       rowKey = area.rowKey,
       value = (() async => area.enabled ? area.subtitle?.call() : null),
       disabledNote = area.enabled ? null : area.disabledNote ?? '';

  /// [row] in [area], which belongs to the library named [libraryName] or
  /// to the app.
  new inArea(
    SettingsSearchRow row,
    SettingsArea area, {
    required String libraryName,
  }) : title = row.title,
       areaTitle = area.title,
       place = switch (area.group) {
         SettingsGroup.app => area.title,
         SettingsGroup.library =>
           '${AppStrings.settingsGroupLibrary(libraryName)} › ${area.title}',
       },
       icon = area.icon,
       areaId = area.id,
       isArea = false,
       rowKey = row.rowKey,
       value = row.value,
       keywords = row.keywords,
       disabledNote = null;

  /// [row] on the settings home, among those of the library named
  /// [libraryName].
  new onHome(SettingsSearchRow row, {required String libraryName})
    : title = row.title,
      areaTitle = '',
      place = AppStrings.settingsGroupLibrary(libraryName),
      icon = (() => Icons.library_books_outlined),
      areaId = null,
      isArea = false,
      rowKey = row.rowKey,
      value = row.value,
      keywords = row.keywords,
      disabledNote = null;

  @override
  final String title;

  @override
  final String areaTitle;

  @override
  final String keywords;

  @override
  final bool isArea;

  /// Where it is ("Library X › Trash and history"), so nothing is changed
  /// by accident in the wrong place.
  final String place;

  /// The icon of its area, read at build as the area's own row reads it.
  final IconData Function() icon;

  /// The area it is, or is in; null on the settings home.
  final SettingsAreaId? areaId;

  /// Its key: the row to flash on its screen, or the area's in the list.
  final Key rowKey;

  /// Reads its current value for the result line; null shows none.
  final Future<String?> Function()? value;

  /// Why it cannot be opened here (the shortcuts without a keyboard); null
  /// when it can.
  final String? disabledNote;

  /// Where the settings open for it.
  SettingsTarget get target => (area: areaId, row: isArea ? null : rowKey);
}

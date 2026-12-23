import 'package:flutter/foundation.dart';
import 'package:niman/src/ui/settings_areas.dart';

/// One settings row as the lists of the settings search name it (issue
/// #104): what it is called, the area that draws it, its key and its value.
///
/// Where it is listed, how it opens and whether it is found at all come from
/// the area itself, so a row that moves changes its [areaId] and nothing
/// else.
final class SettingsSearchRow {
  /// The row titled [title] of the area [areaId].
  const new({
    required this.title,
    required SettingsAreaId this.areaId,
    required this.rowKey,
    this.value,
    this.keywords = '',
  });

  /// A row of the settings home itself, which no area holds: switching and
  /// closing the library.
  const new onHome({
    required this.title,
    required this.rowKey,
    this.keywords = '',
  }) : areaId = null,
       value = null;

  /// The row's title.
  final String title;

  /// The area that draws it; null only for a row of the settings home.
  final SettingsAreaId? areaId;

  /// The row's key: the highlight target on its screen.
  final Key rowKey;

  /// Reads the row's current value for the result line; null shows none.
  final Future<String?> Function()? value;

  /// What finds the row without being its title, in phrases separated by
  /// commas: the words people use for it, and what the entry it replaced was
  /// called (#1548). A result found through one shows it.
  final String keywords;
}

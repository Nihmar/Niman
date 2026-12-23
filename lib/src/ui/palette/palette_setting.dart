import 'package:flutter/foundation.dart';
import 'package:niman/src/ui/settings_areas.dart';
import 'package:niman/src/ui/settings_searchable.dart';

/// One place in the settings as the palette lists it (#229), an area or a
/// row of one: its title, where it is, and where to open.
@immutable
final class PaletteSetting implements SettingsSearchable {
  /// A row titled [title] of [area], at [target].
  const new({
    required this.title,
    required this.area,
    required this.target,
    String? areaTitle,
    this.keywords = '',
    this.isArea = false,
  }) : areaTitle = areaTitle ?? area;

  /// Its own title, as the settings screen reads it.
  @override
  final String title;

  @override
  final String keywords;

  @override
  final String areaTitle;

  @override
  final bool isArea;

  /// Where it lives, for the line under it.
  final String area;

  /// The area and row the settings open at.
  final SettingsTarget target;
}

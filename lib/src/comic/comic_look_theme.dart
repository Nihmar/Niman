/// The theme a comics' look names (#1420), as the comics are put on screen
/// with it.
library;

import 'package:niman/src/comic/comic_look.dart';
import 'package:niman/src/core/app_theme.dart';
import 'package:niman/src/core/custom_theme.dart';
import 'package:niman/src/core/theme_by_id.dart';

/// The theme [look] names: a shipped palette, or a custom theme of this
/// device's, found by [customTheme]. Null, the app's, when it names none, and
/// when it names a custom theme the device no longer holds.
Future<AppTheme?> resolveComicTheme(
  ComicLook look,
  Future<CustomTheme?> Function(String id) customTheme,
) => resolveThemeId(look.theme, customTheme);

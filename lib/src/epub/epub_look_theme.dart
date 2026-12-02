/// The theme a books' look names (#280), as the books are put on screen
/// with it.
library;

import 'package:niman/src/core/app_theme.dart';
import 'package:niman/src/core/custom_theme.dart';
import 'package:niman/src/epub/epub_look.dart';

/// The theme [look] names: a shipped palette, or a custom theme of this
/// device's, found by [customTheme]. Null, the app's, when it names none, and
/// when it names a custom theme the device no longer holds.
Future<AppTheme?> resolveEpubTheme(
  EpubLook look,
  Future<CustomTheme?> Function(String id) customTheme,
) async {
  final id = look.theme;
  if (id == null) return null;
  final customId = AppTheme.customIdIn(id);
  if (customId == null) return themeFromId(id);
  final custom = await customTheme(customId);
  return custom == null ? null : themeFromId(id, custom: custom);
}

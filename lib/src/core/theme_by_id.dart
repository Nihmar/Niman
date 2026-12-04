/// The theme an id names, for a look that wears one besides the app's
/// (#280, #1420).
library;

import 'package:niman/src/core/app_theme.dart';
import 'package:niman/src/core/custom_theme.dart';

/// The theme [id] names: a shipped palette, or a custom theme of this
/// device's, found by [customTheme]. Null, the app's, when [id] is null, and
/// when it names a custom theme the device no longer holds.
Future<AppTheme?> resolveThemeId(
  String? id,
  Future<CustomTheme?> Function(String id) customTheme,
) async {
  if (id == null) return null;
  final customId = AppTheme.customIdIn(id);
  if (customId == null) return themeFromId(id);
  final custom = await customTheme(customId);
  return custom == null ? null : themeFromId(id, custom: custom);
}

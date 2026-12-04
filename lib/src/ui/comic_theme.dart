/// The theme a comic is read in (#1420): the library's look for its comics
/// ([ComicLooks]) over the app's own, as `epub_theme.dart` does for books.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/comic/comic_looks.dart';
import 'package:niman/src/core/app_theme.dart';
import 'package:niman/src/core/theme.dart';
import 'package:niman/src/ui/theme/palettes.dart';

/// The theme a comic is read in at [context]: the comics' theme, or the
/// app's, at the comics' brightness, or the app's.
///
/// The app's own theme is kept as it is when the comics ask for nothing
/// else, so a comic on the app's colors is on exactly the note's.
ThemeData comicThemeOf(BuildContext context) {
  final app = Theme.of(context);
  final named = ComicLooks.theme;
  final brightness = switch (ComicLooks.look.brightness) {
    null => app.brightness,
    AppBrightness.day => Brightness.light,
    AppBrightness.night => Brightness.dark,
    AppBrightness.system => MediaQuery.platformBrightnessOf(context),
  };
  if (named == null && brightness == app.brightness) return app;
  return buildAppTheme(named ?? AppThemes.effective, brightness);
}

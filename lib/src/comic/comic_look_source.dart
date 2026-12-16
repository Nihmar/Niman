/// Where the comics' look is read from and kept, for the sheet that sets it
/// (#1420): the open library's, or this device's for a comic opened from
/// outside any library.
library;

import 'package:niman/src/comic/comic_look.dart';
import 'package:niman/src/core/custom_theme.dart';

/// A place the comics' look lives in.
abstract interface class ComicLookSource {
  /// The look now.
  Future<ComicLook> get look;

  /// Keeps [look], and puts it on screen with the theme it names.
  Future<void> setLook(ComicLook look);

  /// How wide the column is that these comics are read in unless told
  /// otherwise, in logical pixels; null where they fill the window.
  Future<double?> get automaticWidth;

  /// The custom themes this installation holds, by name: the themes a look
  /// may name besides the shipped ones.
  Future<List<CustomTheme>> customThemes();
}

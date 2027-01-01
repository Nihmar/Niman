/// Where the books' look is read from and kept, for the sheet that sets it
/// (#280): the open library's, or this device's for a book opened from
/// outside any library.
library;

import 'package:niman/src/core/custom_theme.dart';
import 'package:niman/src/epub/epub_look.dart';

/// A place the books' look lives in.
abstract interface class EpubLookSource {
  /// The look now.
  Future<EpubLook> get look;

  /// Keeps [look], and puts it on screen with the theme it names.
  Future<void> setLook(EpubLook look);

  /// How wide the notes' column is, which these books keep to unless told
  /// otherwise; null where they fill their window.
  Future<double?> get notesColumnWidth;

  /// The custom themes this installation holds, by name: the themes a look
  /// may name besides the shipped ones.
  Future<List<CustomTheme>> customThemes();
}

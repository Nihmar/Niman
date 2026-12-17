/// The comics' look of a session's library (#1420), for the look sheet.
library;

import 'package:niman/src/comic/comic_look.dart';
import 'package:niman/src/comic/comic_look_source.dart';
import 'package:niman/src/core/custom_theme.dart';
import 'package:niman/src/library/session.dart';

/// The look the library of [session] keeps, in its settings; the session puts
/// it on screen when it is set.
final class SessionComicLook implements ComicLookSource {
  /// The look of [session]'s library.
  const new(this.session);

  /// The session holding the settings.
  final LibrarySession session;

  @override
  Future<ComicLook> get look => session.librarySettings.comicLook;

  @override
  Future<void> setLook(ComicLook look) =>
      session.librarySettings.setComicLook(look);

  /// The notes' column, where the library keeps its notes to one.
  @override
  Future<double?> get automaticWidth async {
    final settings = session.librarySettings;
    return await settings.readableLineLength
        ? await settings.noteColumnWidth
        : null;
  }

  @override
  Future<List<CustomTheme>> customThemes() =>
      session.appSettings.customThemes();
}

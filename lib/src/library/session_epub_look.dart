/// The books' look of a session's library (#280), for the look sheet.
library;

import 'package:niman/src/core/custom_theme.dart';
import 'package:niman/src/epub/epub_look.dart';
import 'package:niman/src/epub/epub_look_source.dart';
import 'package:niman/src/library/session.dart';

/// The look the library of [session] keeps, in its settings; the session puts
/// it on screen when it is set.
final class SessionEpubLook implements EpubLookSource {
  /// The look of [session]'s library.
  const new(this.session);

  /// The session holding the settings.
  final LibrarySession session;

  @override
  Future<EpubLook> get look => session.librarySettings.epubLook;

  @override
  Future<void> setLook(EpubLook look) =>
      session.librarySettings.setEpubLook(look);

  @override
  Future<double?> get notesColumnWidth async {
    final settings = session.librarySettings;
    return await settings.readableLineLength
        ? await settings.noteColumnWidth
        : null;
  }

  @override
  Future<List<CustomTheme>> customThemes() =>
      session.appSettings.customThemes();
}

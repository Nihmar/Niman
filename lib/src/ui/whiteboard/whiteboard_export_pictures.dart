/// The whiteboards an export's notes embed, drawn for it (#1615).
library;

import 'package:niman/src/core/settings/library_features.dart';
import 'package:niman/src/export/whiteboard_pictures.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/links/library_links.dart';
import 'package:niman/src/links/resolver.dart';
import 'package:niman/src/ui/note_services.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_image.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_saving.dart';
import 'package:niman/src/whiteboard/whiteboard_read.dart';
import 'package:path/path.dart' as p;

/// Draws the whiteboards of [session]'s library, at [root], for paper; their
/// cards find their files through [links]. Null with the feature off. The
/// export disposes of the pictures.
WhiteboardPictures? whiteboardPicturesOf(
  LibrarySession session, {
  required String root,
  required LinkSource? links,
}) {
  final settings = session.librarySettings;
  if (!settings.features.value.isOn(LibraryFeature.whiteboards)) return null;
  final services = NoteServices(
    libraryRoot: root,
    linkSource: links is LibraryLinks ? links : null,
    bookAt: settings.shelf?.bookAt,
    bookCovers: settings.shelf?.covers.request,
  );
  return WhiteboardPictures((path) async {
    final read = await readWhiteboard(path);
    if (read is! WhiteboardLoaded) return null;
    return await whiteboardPng(
      read.document,
      theme: whiteboardPaperTheme(),
      path: p.posix.joinAll(p.split(p.relative(path, from: root))),
      services: services,
    );
  });
}

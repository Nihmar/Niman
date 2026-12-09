/// What a conversion or an import wrote into the library, told to its index:
/// a book's or a page's notes (#1138, #1294), an imported folder. Each moves
/// its result in with `dart:io`, behind the ops' back, and the watcher alone
/// did not see it — a folder moved in whole tells it of the folder, and
/// Android's shared storage may tell it nothing — so the notes waited for
/// the next full walk, or a re-index by hand.
library;

import 'package:niman/src/library/session.dart';
import 'package:path/path.dart' as p;

/// Tells [session]'s index what a conversion or an import made in the
/// library at [root]: [made], library-relative, is a folder, read whole,
/// or — when [note] — one note; with the attachments folder the pictures
/// went into, which is read again too.
///
/// Nothing is told when another library is open now: the one written into
/// reconciles with its disk when it opens again.
Future<void> indexLibraryWritten(
  LibrarySession session, {
  required String root,
  required String made,
  required bool note,
}) async {
  if (session.root != root) return;
  String inLibrary(String relative) =>
      p.joinAll([root, ...relative.split('/')]);
  final attachments = await session.ops?.attachmentsFolder;
  await session.wrote(
    files: [if (note) inLibrary(made)],
    folders: [
      if (!note) inLibrary(made),
      if (attachments != null && attachments.isNotEmpty) inLibrary(attachments),
    ],
  );
}

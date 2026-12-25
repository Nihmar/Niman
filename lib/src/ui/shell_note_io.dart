/// How an open note reaches the disk through the library (split out of
/// `shell.dart` for #710): the editor's whole and sliced writes, and the
/// note a dead link creates — each null while no library is ready.
library;

import 'package:niman/src/activity/activity_feed.dart';
import 'package:niman/src/core/files.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/library/note_save_result.dart';
import 'package:niman/src/library/note_writer.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/ui/note_view.dart';
import 'package:path/path.dart' as p;

/// The editor's write path into the open library: [NoteOperations.saveNote]
/// with the editor's absolute path turned library-relative. Null while no
/// library is ready, or for a note outside the library root — the editor
/// then writes the file itself.
///
/// With [mustExist] — the editor's save of a note it loaded — a note whose
/// file is gone is not created again but fails with `NoteGoneException`
/// (#1321). A write that has to leave the text on disk whatever became of the
/// file (a note switched away from, a save the user asked for again) asks for
/// the other: the one that creates.
NoteSaver? noteSaverFor(LibrarySession controller, {bool mustExist = false}) {
  final ops = controller.ops;
  final root = controller.root;
  if (ops == null || root == null) return null;
  return (path, content, {required editSession, expected}) {
    if (!p.isWithin(root, path)) {
      return writeNoteOffIsolate(path, content).then(
        (written) => NoteSaveResult(
          stamp: DiskStamp(
            size: written.bytes,
            modified: written.modified,
            taken: DateTime.now(),
            digest: written.sha256,
          ),
        ),
      );
    }
    return ops.saveNote(
      relPath(path, root),
      content,
      editSession: editSession,
      expected: expected,
      mustExist: mustExist,
    );
  };
}

/// The same write path for a note handed over in slices
/// (`NoteServices.saveNoteStream`): the joined twin above, without the join.
///
/// Null for a note outside the library root as well, which is the one
/// case the streaming write does not cover — [NoteView] then joins the
/// note and saves it through [noteSaverFor].
NoteStreamSaver? noteStreamSaverFor(
  LibrarySession controller, {
  bool mustExist = false,
}) {
  final ops = controller.ops;
  final root = controller.root;
  if (ops == null || root == null) return null;
  return (path, content, {required editSession, references, expected}) {
    if (!p.isWithin(root, path)) {
      return Future<NoteSaveResult?>.error(
        StateError('"$path" is outside the library'),
      );
    }
    return ops.saveNoteStream(
      relPath(path, root),
      content,
      editSession: editSession,
      references: references,
      expected: expected,
      mustExist: mustExist,
    );
  };
}

/// The dead-link note-creation path (issue #78): an empty note through
/// the library's own creation path, in a folder made first when the link
/// names one the library does not have (#847); null while no library is
/// ready, which keeps the dead-link snackbar instead of the offer.
Future<String> Function(String relPath)? missingNoteCreatorFor(
  LibrarySession controller,
) {
  final ops = controller.ops;
  if (ops == null) return null;
  return (relPath) async {
    // Folders on the way, through the library's own path for a folder: the
    // names were sanitized when the path was proposed, and the index hears of
    // every one made. A folder the library already has under another
    // spelling is that folder, and the note lands inside the spelled one
    // (#847), so the returned path is what names the parent from here on.
    var folder = parentOf(relPath);
    if (folder.isNotEmpty) folder = (await ops.ensureFolder(folder)).path;
    final note = await ops.createNote(
      parentPath: folder,
      name: p.basenameWithoutExtension(relPath),
    );
    ActivityFeed.noteMade(controller.root);
    return note.path;
  };
}

/// What offers the files of [controller]'s library changed last, by path.
Future<List<String>> Function() recentFilesOf(LibrarySession controller) =>
    () async => [
      for (final note
          in await controller.ops?.recentlyModified(limit: 20) ??
              const <Note>[])
        note.path,
    ];

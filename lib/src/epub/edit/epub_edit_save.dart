/// Saving the changes of a book: the book itself is written again.
///
/// The whole of it is two steps. In an isolate, the new book is written to a
/// temp file beside the old one and checked against it. Then the library's
/// own operation puts it in the old one's place (the trash copy, the flush,
/// the rename, the sync's hint, the index).
library;

import 'dart:io';
import 'dart:typed_data';

import 'package:niman/src/core/files.dart';
import 'package:niman/src/core/run_apart.dart';
import 'package:niman/src/epub/edit/epub_edit_prepare.dart';
import 'package:niman/src/epub/edit/epub_edit_verify.dart';
import 'package:niman/src/epub/edit/epub_save_failure.dart';
import 'package:niman/src/epub/edit/partial_file.dart';
import 'package:niman/src/epub/edit/zip_unsupported.dart';
import 'package:niman/src/library/note_op_seams.dart';

/// Puts the ready file [ready] in the place of the book that [opened]
/// stamped: `NoteOperations.replaceFileWith`, with the book's
/// library-relative path.
typedef EpubPublish = Future<FileReplacement> Function(
  File ready,
  DiskStamp opened,
);

/// Writes the book at [path] again with the entries of [replacements] (by
/// their names in the zip) holding the bytes they map to, and everything
/// else as it was. The files of [added] are put in and those of [removed]
/// taken out: a chapter's text needs neither, a cover may need both.
///
/// [opened] is the stamp of the book when it was opened: if the file is not
/// that one any more, nothing is written ([EpubChangedOnDisk]). The new
/// book is written beside the old one, checked against it and read as a
/// book ([verify], by default [verifyEpubReads]; a top-level function, as it
/// runs in an isolate), and only then handed to [publish], which replaces
/// the old one and says whether the old went to the trash.
///
/// An [ArgumentError] when [replacements] is empty: there is nothing to
/// save, and a copy of the book in the trash would be all it did.
///
/// Throws an [EpubSaveFailure] (not editable, not the file that was opened,
/// not what it should be) or [ZipEntryNotReplaceable] (a name that cannot be
/// replaced); either way the book is as it was and no temp file is left.
Future<FileReplacement> saveEpubEdits({
  required String path,
  required DiskStamp opened,
  required Map<String, Uint8List> replacements,
  required EpubPublish publish,
  Map<String, Uint8List> added = const {},
  Set<String> removed = const {},
  EpubVerifier? verify,
}) async {
  if (replacements.isEmpty) {
    throw ArgumentError.value(replacements, 'replacements', 'nothing to save');
  }
  // A link is written through: the temp is beside the file it points to.
  final target = await writeTargetOf(path);
  final temp = atomicTempPath(
    File(target),
    DateTime.now().microsecondsSinceEpoch,
  );
  final tempPath = temp.path;
  try {
    await runApart(
      () => prepareEpubEdit(
        path: path,
        opened: opened,
        replacements: replacements,
        temp: tempPath,
        added: added,
        removed: removed,
        verify: verify,
      ),
    );
    return await publish(temp, opened);
  } on Object {
    await dropPartialFile(tempPath);
    rethrow;
  }
}

/// What a conversion or an import wrote into the library, told to its index:
/// a book's or a page's notes (#1138, #1294), an imported folder. Each moves
/// its result in with `dart:io`, behind the ops' back, and the watcher alone
/// did not see it — a folder moved in whole tells it of the folder, and
/// Android's shared storage may tell it nothing — so the notes waited for
/// the next full walk, or a re-index by hand.
library;

import 'package:niman/src/core/logging.dart';
import 'package:niman/src/library/session.dart';
import 'package:path/path.dart' as p;

const AppLogger _log = AppLogger(name: 'library-written');

/// [done], answering once what it made is in the index as well: [index] is
/// run with the result before the future completes, so whatever waits on it
/// — a progress dialog — stays up while the index catches up, and the
/// result is shown only once it is in the tree (#1429). A failure of
/// [done] passes through untouched, and [index] is not run for it.
Future<R> indexedAfter<R>(
  Future<R> done,
  Future<void> Function(R result) index,
) async {
  final result = await done;
  await index(result);
  return result;
}

/// Tells [session]'s index what a conversion or an import made in the
/// library at [root]: [made], library-relative, is a folder, read whole,
/// or — when [note] — one note; with the library's [attachments] folder
/// (library-relative) when pictures went into it, which is read again too:
/// a null [attachments] leaves it alone, as a book kept in a folder of its
/// own has put nothing there (#1430).
///
/// Nothing is told when another library is open now (`LibrarySession.wrote`
/// sees to it, whenever the call is made): the one written into reconciles
/// with its disk when it opens again.
Future<void> indexLibraryWritten(
  LibrarySession session, {
  required String root,
  required String made,
  required bool note,
  String? attachments,
}) async {
  String inLibrary(String relative) =>
      p.joinAll([root, ...relative.split('/')]);
  try {
    await session.wrote(
      root: root,
      files: [if (note) inLibrary(made)],
      folders: [
        if (!note) inLibrary(made),
        if (attachments != null && attachments.isNotEmpty)
          inLibrary(attachments),
      ],
    );
  } on Object catch (error) {
    // What was made is on disk: the watcher, or the next walk, finds it.
    _log.warning('the index was not told of "$made": $error');
  }
}

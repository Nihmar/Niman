/// Setting the cover of a library's book: the picture goes into the book.
library;

import 'dart:io';
import 'dart:isolate';

import 'package:niman/src/core/disk_stamp.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/epub/cover/epub_cover_picture.dart';
import 'package:niman/src/epub/cover/epub_cover_plan.dart';
import 'package:niman/src/epub/cover/epub_cover_result.dart';
import 'package:niman/src/epub/draft/epub_drafts.dart';
import 'package:niman/src/epub/edit/epub_edit_check.dart';
import 'package:niman/src/epub/edit/epub_edit_refusal.dart';
import 'package:niman/src/epub/edit/epub_edit_save.dart';
import 'package:niman/src/epub/edit/epub_save_failure.dart';
import 'package:niman/src/epub/edit/zip_unsupported.dart';
import 'package:niman/src/epub/editing/epub_edit_session.dart';
import 'package:niman/src/epub/epub_archive.dart';
import 'package:niman/src/library/file_changed_on_disk.dart';
import 'package:niman/src/library/session.dart' show NoteOperations;
import 'package:path/path.dart' as p;

const AppLogger _log = AppLogger(name: 'epub-cover');

/// Writes [picture] into the book at [relativePath] of the library at [root],
/// as its cover.
///
/// The way there is the one of a book's text (`saveEpubEdits`): the new book
/// is written beside the old one, checked against it and put in its place
/// through [ops], which trashes the old one, tells the sync and has the book
/// indexed again. Its name does not change and no chapter's text does, so
/// where the reader is, the highlights and the links stay as they are.
///
/// A book being edited, or with a draft in [drafts], is left alone: the
/// draft is of the file as it is. Never throws: what went wrong is the
/// answer, and the book is then as it was.
Future<EpubCoverResult> setEpubCover({
  required String root,
  required String relativePath,
  required EpubCoverPicture picture,
  required NoteOperations ops,
  EpubDrafts drafts = const EpubDrafts.device(),
}) async {
  final path = p.joinAll([root, ...p.url.split(relativePath)]);
  try {
    if (await epubHasUnsavedChanges(root, relativePath, drafts)) {
      return const EpubCoverFailed(EpubCoverProblem.unsavedChanges);
    }
    final (:stamp, :plan) = await _prepared(path, picture);
    final published = await saveEpubEdits(
      path: path,
      opened: stamp,
      replacements: plan.replaced,
      added: plan.added,
      removed: plan.removed,
      publish: (ready, opened) =>
          ops.replaceFileWith(relativePath, ready, unchanged: opened),
    );
    return EpubCoverSet(trashed: published.trashed);
  } on EpubEditRefused catch (error) {
    return EpubCoverFailed(
      EpubCoverProblem.refused,
      refusal: error.reason,
      detail: '$error',
    );
  } on EpubRefused catch (error) {
    return EpubCoverFailed(
      EpubCoverProblem.refused,
      refusal: error.reason == EpubRefusal.protected
          ? EpubEditRefusal.protected
          : error.reason == EpubRefusal.notABook
          ? EpubEditRefusal.notABook
          : EpubEditRefusal.unsupportedZip,
      detail: '$error',
    );
  } on ZipEntryNotReplaceable catch (error) {
    return EpubCoverFailed(
      EpubCoverProblem.refused,
      refusal: EpubEditRefusal.unsupportedZip,
      detail: '$error',
    );
  } on EpubSaveUnverified catch (error) {
    return EpubCoverFailed(EpubCoverProblem.unverified, detail: '$error');
  } on EpubChangedOnDisk catch (error) {
    return EpubCoverFailed(EpubCoverProblem.changedOnDisk, detail: '$error');
  } on FileChangedOnDisk catch (error) {
    return EpubCoverFailed(EpubCoverProblem.changedOnDisk, detail: '$error');
  } on FileSystemException catch (error) {
    return EpubCoverFailed(EpubCoverProblem.unwritable, detail: '$error');
  } on Object catch (error, stack) {
    _log.error('setting a cover failed: $error\n$stack');
    return EpubCoverFailed(EpubCoverProblem.unexpected, detail: '$error');
  }
}

/// Whether the text of the book at [relativePath] of the library at [root]
/// is being edited, or was and is not saved into the book yet.
Future<bool> epubHasUnsavedChanges(
  String root,
  String relativePath,
  EpubDrafts drafts,
) async {
  if (EpubEditSession.editedElsewhere(root, relativePath)) return true;
  final draft = await drafts.read(root, relativePath);
  return draft != null && !draft.isEmpty;
}

typedef _Prepared = ({DiskStamp stamp, EpubCoverPlan plan});

/// [_prepare] on an isolate: a function of its own, so that the closure sent
/// holds nothing else.
Future<_Prepared> _prepared(String path, EpubCoverPicture picture) =>
    Isolate.run(() => _prepare(path, picture));

/// Reads the book and plans the change: the stamp is taken before anything is
/// read, so a book that changes after is told.
_Prepared _prepare(String path, EpubCoverPicture picture) {
  var stamp = DiskStamp.of(path);
  if (stamp == null) throw FileSystemException('no such file', path);
  if (stamp.isAmbiguous) {
    // Written a moment ago: only its content tells it from another write in
    // the same tick of the clock.
    stamp = stamp.withDigest(
      DiskStamp.digestOfBytes(File(path).readAsBytesSync()),
    );
  }
  // A read-only file could be replaced all the same where the folder can be
  // written: what its owner said of it holds.
  if (File(path).statSync().mode & _ownerWrites == 0) {
    throw FileSystemException('the file is read-only', path);
  }
  final check = checkEpubEdit(path);
  if (check.refusal case final reason?) {
    throw EpubEditRefused(reason, check.detail);
  }
  return (stamp: stamp, plan: planEpubCover(path, picture));
}

/// The owner's write bit of a file's mode; on Windows, clear for a file with
/// the read-only attribute.
const int _ownerWrites = 0x80;

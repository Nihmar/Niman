/// Writing a change into a library's book: the whole book is written again,
/// checked, and put in the old one's place.
library;

import 'dart:io';

import 'package:niman/src/core/disk_stamp.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/core/run_apart.dart';
import 'package:niman/src/epub/contents/contents_damaged.dart';
import 'package:niman/src/epub/draft/epub_drafts.dart';
import 'package:niman/src/epub/edit/epub_edit_check.dart';
import 'package:niman/src/epub/edit/epub_edit_refusal.dart';
import 'package:niman/src/epub/edit/epub_edit_save.dart';
import 'package:niman/src/epub/edit/epub_save_failure.dart';
import 'package:niman/src/epub/edit/zip_unsupported.dart';
import 'package:niman/src/epub/editing/epub_edit_session.dart';
import 'package:niman/src/epub/epub_archive.dart';
import 'package:niman/src/epub/rewrite/epub_rewrite_plan.dart';
import 'package:niman/src/epub/rewrite/epub_rewrite_result.dart';
import 'package:niman/src/library/file_changed_on_disk.dart';
import 'package:niman/src/library/session.dart' show NoteOperations;
import 'package:path/path.dart' as p;

const AppLogger _log = AppLogger(name: 'epub-rewrite');

/// Says what changes in the book at [path] (absolute). Synchronous: it runs
/// in an isolate, so a closure is made where nothing else is in scope.
typedef EpubPlanner = EpubRewritePlan Function(String path);

/// Writes what [plan] changes into the book at [relativePath] of the library
/// at [root].
///
/// The way there is the one of a book's text (`saveEpubEdits`): the new book
/// is written beside the old one, checked against it and put in its place
/// through [ops], which trashes the old one, tells the sync and has the book
/// indexed again. Nothing is written when nothing changes. The book's name
/// stays and, as no plan changes a chapter's text, so do the place the reader
/// is at, the highlights and the links.
///
/// A book being edited, or with a draft in [drafts], is left alone: the
/// draft is of the file as it is. Never throws: what went wrong is the
/// answer, and the book is then as it was.
Future<EpubRewriteResult> rewriteEpub({
  required String root,
  required String relativePath,
  required EpubPlanner plan,
  required NoteOperations ops,
  EpubDrafts drafts = const EpubDrafts.device(),
}) async {
  final path = epubPathIn(root, relativePath);
  try {
    if (await epubHasUnsavedChanges(root, relativePath, drafts)) {
      return const EpubNotRewritten(EpubRewriteProblem.unsavedChanges);
    }
    final (:stamp, plan: changes) = await _prepared(path, plan);
    if (changes.isEmpty) return const EpubRewritten(trashed: false);
    final published = await saveEpubEdits(
      path: path,
      opened: stamp,
      replacements: changes.replaced,
      added: changes.added,
      removed: changes.removed,
      verify: changes.verify,
      publish: (ready, opened) =>
          ops.replaceFileWith(relativePath, ready, unchanged: opened),
    );
    return EpubRewritten(trashed: published.trashed);
  } on Object catch (error, stack) {
    final failed = epubNotRewritten(error);
    if (failed.problem == EpubRewriteProblem.unexpected) {
      _log.error('a book was not written: $error\n$stack');
    }
    return failed;
  }
}

/// Why the book at [relativePath] of the library at [root] would not take a
/// change now, for its commands to be greyed with it; null when it would. Of
/// the book, only its zip's directory and its `META-INF/` are read. Never
/// throws.
Future<EpubNotRewritten?> epubRewriteBar({
  required String root,
  required String relativePath,
  EpubDrafts drafts = const EpubDrafts.device(),
}) async {
  try {
    if (await epubHasUnsavedChanges(root, relativePath, drafts)) {
      return const EpubNotRewritten(EpubRewriteProblem.unsavedChanges);
    }
    await _checked(epubPathIn(root, relativePath));
    return null;
  } on Object catch (error) {
    return epubNotRewritten(error);
  }
}

/// [mustBeRewritable] on an isolate: a function of its own, as [_prepared].
Future<void> _checked(String path) => runApart(() => mustBeRewritable(path));

/// The file of the book at [relativePath] of the library at [root].
String epubPathIn(String root, String relativePath) =>
    p.joinAll([root, ...p.url.split(relativePath)]);

/// What [error], thrown by reading a book or writing it, comes to.
EpubNotRewritten epubNotRewritten(Object error) {
  EpubNotRewritten refused(EpubEditRefusal reason) => EpubNotRewritten(
    EpubRewriteProblem.refused,
    refusal: reason,
    detail: '$error',
  );
  EpubNotRewritten failed(EpubRewriteProblem problem) =>
      EpubNotRewritten(problem, detail: '$error');
  return switch (error) {
    EpubEditRefused(:final reason) => refused(reason),
    EpubRefused(reason: EpubRefusal.protected) => refused(
      EpubEditRefusal.protected,
    ),
    EpubRefused(reason: EpubRefusal.notABook) => refused(
      EpubEditRefusal.notABook,
    ),
    EpubRefused() ||
    ZipEntryNotReplaceable() => refused(EpubEditRefusal.unsupportedZip),
    ContentsDamaged() => failed(EpubRewriteProblem.contentsDamaged),
    EpubSaveUnverified() => failed(EpubRewriteProblem.unverified),
    EpubChangedOnDisk() ||
    FileChangedOnDisk() => failed(EpubRewriteProblem.changedOnDisk),
    FileSystemException() => failed(EpubRewriteProblem.unwritable),
    _ => failed(EpubRewriteProblem.unexpected),
  };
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

/// Throws an [EpubEditRefused] when the book at [path] may not be written
/// again, or a [FileSystemException] when the file is read-only: it could be
/// replaced all the same where the folder can be written, but what its owner
/// said of it holds. Synchronous, for an isolate.
void mustBeRewritable(String path) {
  if (File(path).statSync().mode & _ownerWrites == 0) {
    throw FileSystemException('the file is read-only', path);
  }
  final check = checkEpubEdit(path);
  if (check.refusal case final reason?) {
    throw EpubEditRefused(reason, check.detail);
  }
}

typedef _Prepared = ({DiskStamp stamp, EpubRewritePlan plan});

/// [_prepare] on an isolate: a function of its own, so that the closure sent
/// holds nothing else.
Future<_Prepared> _prepared(String path, EpubPlanner plan) =>
    runApart(() => _prepare(path, plan));

/// Reads the book and plans the change: the stamp is taken before anything is
/// read, so a book that changes after is told.
_Prepared _prepare(String path, EpubPlanner plan) {
  var stamp = DiskStamp.of(path);
  if (stamp == null) throw FileSystemException('no such file', path);
  if (stamp.isAmbiguous) {
    // Written a moment ago: only its content tells it from another write in
    // the same tick of the clock.
    stamp = stamp.withDigest(
      DiskStamp.digestOfBytes(File(path).readAsBytesSync()),
    );
  }
  mustBeRewritable(path);
  return (stamp: stamp, plan: plan(path));
}

/// The owner's write bit of a file's mode; on Windows, clear for a file with
/// the read-only attribute.
const int _ownerWrites = 0x80;

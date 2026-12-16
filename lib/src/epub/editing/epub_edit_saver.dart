/// Saving the edits of a book into the book (#1535).
///
/// The order is the point. The draft is kept first; the chapters are
/// written back and checked ([reviewEdits], before this); the new book is
/// written beside the old one, checked against it and put in its place
/// through the library's own operation, which trashes the old one; only then
/// the notes that name the book follow its new text and the draft goes. A
/// failure before the book is put in place changes nothing: the draft is as
/// it was and the reason comes back. A failure after it — a note that could
/// not be written — is not a failure of the save: the book is saved, and the
/// plan is kept to be asked again.
///
/// If the app dies between the book and the end, the draft's chapters read as
/// the book's own at the next opening (`reconcileDraft`) and go by
/// themselves, and the marks are found by their quotes.
library;

import 'dart:io';

import 'package:niman/src/annotations/epub_place_follow.dart';
import 'package:niman/src/annotations/epub_place_plan.dart';
import 'package:niman/src/core/disk_stamp.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/epub/draft/epub_draft.dart';
import 'package:niman/src/epub/edit/epub_edit_save.dart';
import 'package:niman/src/epub/edit/epub_save_failure.dart';
import 'package:niman/src/epub/edit/zip_unsupported.dart';
import 'package:niman/src/epub/editing/epub_edit_review.dart';
import 'package:niman/src/epub/editing/epub_edit_session.dart';
import 'package:niman/src/library/file_changed_on_disk.dart';
import 'package:niman/src/library/note_op_seams.dart' show FileReplacement;
import 'package:niman/src/library/note_relocation.dart' show FlushOpenNotes;
import 'package:niman/src/library/session.dart' show NoteOperations;

/// What the library gives a save.
final class EpubSaveSeams {
  /// The library's operations, the way to follow the places of its notes
  /// ([follow], null for none), the saving of its open notes, and whether it
  /// syncs.
  const new({
    required this.ops,
    required this.follow,
    required this.flushOpen,
    required this.syncs,
  });

  /// Replaces the book, trashing the old one.
  final NoteOperations ops;

  /// Plans and carries out what the edit does to the notes and the reading
  /// position.
  final EpubPlaceFollow? follow;

  /// Saves the notes the editors hold unsaved text of.
  final FlushOpenNotes? flushOpen;

  /// Whether the library syncs: the whole file is sent again.
  final bool Function() syncs;
}

const AppLogger _log = AppLogger(name: 'epub-save');

/// Why a save did not happen.
enum EpubSaveProblem {
  /// The book is not the file the edits were made on.
  changedOnDisk,

  /// The new file did not check out against the old.
  unverified,

  /// The book may not be edited, or its zip cannot be written back safely.
  refused,

  /// The new file could not be written: no room, no permission.
  unwritable,

  /// The review is not of what the chapters say now.
  stale,

  /// Something not listed went wrong before the book was touched; it is in
  /// the log.
  unexpected,
}

/// What a save came to.
sealed class EpubSaveResult {
  const new();
}

/// The book was not changed.
final class EpubSaveFailed extends EpubSaveResult {
  /// Failed for [problem]; [detail] is for the log.
  const new(this.problem, [this.detail = '']);

  /// Why.
  final EpubSaveProblem problem;

  /// What exactly.
  final String detail;
}

/// The book was saved.
final class EpubSaved extends EpubSaveResult {
  /// Saved; [trashed] says whether the old book went to the trash, [plan]
  /// is what the notes had to follow (null for none) and [report] what was
  /// done of it, null when it could not be tried.
  const new({required this.trashed, this.plan, this.report});

  /// Whether the book as it was is in the trash.
  final bool trashed;

  /// What the notes follow.
  final EpubPlacePlan? plan;

  /// What was done of it.
  final EpubFollowReport? report;

  /// Whether everything is done: the notes and the reading position.
  bool get complete => plan == null || (report?.complete ?? false);
}

/// Saves the book of [session] with what [review] says, through [seams].
///
/// [plan] is what the edit does to the notes, made after the review; it is
/// carried out once the book is saved.
Future<EpubSaveResult> saveEpubBook({
  required EpubEditSession session,
  required EpubEditReview review,
  required EpubSaveSeams seams,
  EpubPlacePlan? plan,
}) async {
  final FileReplacement published;
  try {
    await session.settle();
    final stamp = session.stamp;
    if (stamp == null || !review.canSave) {
      return const EpubSaveFailed(EpubSaveProblem.stale);
    }
    if (!review.madeFrom(await session.editedChapters())) {
      return const EpubSaveFailed(EpubSaveProblem.stale);
    }
    published = await saveEpubEdits(
      path: session.path,
      opened: stamp,
      replacements: review.replacements,
      publish: (ready, opened) => seams.ops.replaceFileWith(
        session.relativePath,
        ready,
        unchanged: opened,
      ),
    );
  } on ChapterOpenException catch (error) {
    return EpubSaveFailed(
      error.failure == ChapterOpenFailure.bookChanged
          ? EpubSaveProblem.changedOnDisk
          : EpubSaveProblem.unexpected,
      '$error',
    );
  } on EpubChangedOnDisk catch (error) {
    return EpubSaveFailed(EpubSaveProblem.changedOnDisk, '$error');
  } on FileChangedOnDisk catch (error) {
    return EpubSaveFailed(EpubSaveProblem.changedOnDisk, '$error');
  } on EpubSaveUnverified catch (error) {
    return EpubSaveFailed(EpubSaveProblem.unverified, '$error');
  } on EpubEditRefused catch (error) {
    return EpubSaveFailed(EpubSaveProblem.refused, '$error');
  } on ZipEntryNotReplaceable catch (error) {
    return EpubSaveFailed(EpubSaveProblem.refused, '$error');
  } on FileSystemException catch (error) {
    return EpubSaveFailed(EpubSaveProblem.unwritable, '$error');
  } on Object catch (error, stack) {
    // Before the book was put in place: nothing changed.
    _log.error('saving the book failed: $error\n$stack');
    return EpubSaveFailed(EpubSaveProblem.unexpected, '$error');
  }
  // The book is the new one now. What is still to do is in the notes and in
  // the draft; a failure of either is not the save's.
  EpubFollowReport? report;
  if (plan != null) {
    try {
      report = await plan.apply(flushOpen: seams.flushOpen);
    } on Object catch (error, stack) {
      _log.error('following the notes failed: $error\n$stack');
    }
  }
  try {
    await _keepWhatIsLeft(session, review, published);
  } on Object catch (error, stack) {
    _log.error('could not keep what is left of the draft: $error\n$stack');
  }
  return EpubSaved(trashed: published.trashed, plan: plan, report: report);
}

/// Takes the saved chapters out of the draft, and keeps the paragraphs that
/// were not placed with the chapters as the book has them now.
Future<void> _keepWhatIsLeft(
  EpubEditSession session,
  EpubEditReview review,
  FileReplacement published,
) async {
  final written = {for (final c in review.chapters) c.file: c.markdown};
  final left = <String, DraftChapter>{};
  for (final MapEntry(:key, :value) in session.unplacedByChapter.entries) {
    final now =
        written[key] ??
        session.chapter(key)?.chapter.markdown ??
        session.draft?.chapters[key]?.original ??
        '';
    left[key] = DraftChapter(original: now, edited: now, unplaced: value);
  }
  final stamp = published.stamp ?? await DiskStamp.ofAsync(session.path);
  final draft = EpubDraft(
    root: session.root,
    path: session.relativePath,
    size: stamp?.size ?? 0,
    modifiedMs: stamp?.modified.millisecondsSinceEpoch ?? 0,
    chapters: left,
    savedAt: DateTime.now(),
  );
  await session.replaceWith(draft);
}

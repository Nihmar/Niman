/// The review before a save (#1535): what saving would change in the book,
/// worked out off the UI isolate, one row a change, each undoable; what it
/// does to the notes; and the save itself.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:niman/src/annotations/epub_place_plan.dart';
import 'package:niman/src/annotations/epub_place_rewrite.dart'
    show EpubPlaceChange;
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/epub/edit/chapter_changes.dart';
import 'package:niman/src/epub/edit/chapter_failure.dart';
import 'package:niman/src/epub/edit/epub_moves.dart';
import 'package:niman/src/epub/editing/epub_edit_review.dart';
import 'package:niman/src/epub/editing/epub_edit_saver.dart';
import 'package:niman/src/epub/editing/epub_edit_session.dart';

const AppLogger _log = AppLogger(name: 'epub-review');

/// Where the review is.
enum EpubReviewPhase {
  /// The changes are being read, written back and checked.
  working,

  /// There is a review to look at.
  ready,

  /// The book is being saved.
  saving,

  /// The book is saved.
  saved,

  /// The review could not be made: the book changed on disk, or a chapter
  /// could not be opened.
  broken,
}

/// One line of the review.
sealed class EpubReviewRow {
  const new();
}

/// The heading of a chapter.
final class EpubReviewChapterRow extends EpubReviewRow {
  /// A chapter with [count] changes.
  const new(this.file, this.count);

  /// The chapter's file in the zip.
  final String file;

  /// How many blocks change in it.
  final int count;
}

/// One block's change.
final class EpubReviewChangeRow extends EpubReviewRow {
  /// A change in the chapter [file].
  const new(this.file, this.change);

  /// The chapter.
  final String file;

  /// The change.
  final ChapterChange change;
}

/// A chapter that cannot be written.
final class EpubReviewFailureRow extends EpubReviewRow {
  /// The chapter [chapter] failed.
  const new(this.chapter);

  /// What failed.
  final ChapterReview chapter;
}

/// A paragraph of the draft that was not placed: it stays in the draft.
final class EpubReviewUnplacedRow extends EpubReviewRow {
  /// A paragraph of the chapter [file].
  const new(this.file, this.text);

  /// The chapter.
  final String file;

  /// The paragraph.
  final String text;
}

/// What the plan says of the notes for one change: the places that follow,
/// and the ones that are left with no place in the book.
typedef EpubChangeHint = ({int follow, int lost});

/// The review of the edits of one book.
final class EpubReviewController extends ChangeNotifier {
  /// Reviews the edits of [session], saving through [seams].
  new({required this.session, required this.seams});

  /// The edits.
  final EpubEditSession session;

  /// What the library gives the save.
  final EpubSaveSeams seams;

  EpubReviewPhase _phase = EpubReviewPhase.working;
  EpubEditReview? _review;
  EpubPlacePlan? _plan;
  List<EpubReviewRow> _rows = const [];
  bool _trashOn = true;
  bool _disposed = false;
  bool _reading = false;
  int _runs = 0;
  EpubSaveResult? _result;
  Map<String, List<EpubPlaceChange>> _byChapter = const {};

  /// Where it is.
  EpubReviewPhase get phase => _phase;

  /// The lines of the review.
  List<EpubReviewRow> get rows => _rows;

  /// What saving does to the book; null while it is worked out.
  EpubEditReview? get review => _review;

  /// What saving does to the notes; null when there are none to follow.
  EpubPlacePlan? get plan => _plan;

  /// Whether the old book goes to the trash.
  bool get trashOn => _trashOn;

  /// Whether the library syncs, and so sends the whole file again.
  bool get syncs => seams.syncs();

  /// The size of the file the sync sends again.
  int? get size => _review?.stamp.size;

  /// What the save came to, once it did.
  EpubSaveResult? get result => _result;

  /// How many blocks change.
  int get changeCount => _review?.changes ?? 0;

  /// How many paragraphs wait for a place.
  int get unplaced => session.unplacedParagraphs;

  bool _noWayBack = false;

  /// Whether the writer said, with the trash off, that there is to be no way
  /// back to the book as it was.
  bool get noWayBackConfirmed => _noWayBack;
  set noWayBackConfirmed(bool value) {
    _noWayBack = value;
    _notify();
  }

  /// Whether the review is being worked out again, after an undo: its rows
  /// are of the text before it, and neither Undo nor Save can be pressed.
  bool get reading => _reading;

  /// Whether a change can be undone now.
  bool get canUndo => _phase == EpubReviewPhase.ready && !_reading;

  /// Whether Save can be pressed: everything is written back and checked,
  /// and with the trash off the loss of the old book is confirmed.
  bool get canSave =>
      _phase == EpubReviewPhase.ready &&
      !_reading &&
      (_review?.canSave ?? false) &&
      (_trashOn || _noWayBack);

  /// Works the review out, from what the chapters say now.
  ///
  /// [quietly] keeps the rows on screen meanwhile (after an undo).
  Future<void> load({bool quietly = false}) async {
    final run = ++_runs;
    _reading = true;
    if (!quietly) {
      _phase = EpubReviewPhase.working;
    }
    _notify();
    try {
      final stamp = session.stamp;
      final edited = await session.editedChapters();
      if (stamp == null) throw const EpubReviewChanged('');
      final review = await reviewEdits(
        path: session.path,
        edited: edited,
        expected: stamp,
      );
      final plan = review.moves.isEmpty
          ? null
          : await seams.follow?.plan(session.relativePath, review.moves);
      final trash = await seams.ops.trashEnabled;
      if (_disposed || run != _runs) return;
      _review = review;
      _plan = plan;
      _trashOn = trash;
      _byChapter = _placesByChapter(review, plan);
      _rows = _rowsOf(review);
      _phase = EpubReviewPhase.ready;
      for (final chapter in review.refused) {
        if (chapter.failure?.reason == ChapterFailureReason.unreadable) {
          _log.warning(
            'a chapter could not be written back: ${chapter.file}: '
            '${chapter.failure?.detail}',
          );
        }
      }
    } on Object catch (error) {
      if (_disposed || run != _runs) return;
      _log.warning('the review could not be made: $error');
      _phase = EpubReviewPhase.broken;
      _failure = error;
    }
    _reading = false;
    _notify();
  }

  Object? _failure;

  /// What broke the review, for the log.
  Object? get failure => _failure;

  List<EpubReviewRow> _rowsOf(EpubEditReview review) {
    final rows = <EpubReviewRow>[];
    for (final chapter in review.chapters) {
      rows.add(EpubReviewChapterRow(chapter.file, chapter.changes.length));
      if (chapter.failure != null) {
        rows.add(EpubReviewFailureRow(chapter));
      }
      for (final change in chapter.changes) {
        rows.add(EpubReviewChangeRow(chapter.file, change));
      }
    }
    for (final MapEntry(:key, :value) in session.unplacedByChapter.entries) {
      for (final text in value) {
        rows.add(EpubReviewUnplacedRow(key, text));
      }
    }
    return rows;
  }

  Map<String, List<EpubPlaceChange>> _placesByChapter(
    EpubEditReview review,
    EpubPlacePlan? plan,
  ) {
    if (plan == null) return const {};
    final out = <String, List<EpubPlaceChange>>{};
    for (final note in plan.notes) {
      for (final change in note.own) {
        final name = change.spot.place.chapter;
        final key = review.moves.keys
            .where((k) => k == name || k.toLowerCase() == name.toLowerCase())
            .firstOrNull;
        if (key != null) out.putIfAbsent(key, () => []).add(change);
      }
    }
    return out;
  }

  /// What the notes do for [change] of the chapter [file]: how many of their
  /// places follow, and how many are left with no place.
  EpubChangeHint hintOf(String file, ChapterChange change) {
    final places = _byChapter[file];
    if (places == null || change.oldFirstLine < 0) return (follow: 0, lost: 0);
    var follow = 0;
    var lost = 0;
    for (final place in places) {
      final line = place.spot.place.line;
      if (line < change.oldFirstLine || line > change.oldLastLine) continue;
      if (place.move.kind == MoveKind.gone) {
        lost++;
      } else if (place.move.changes) {
        follow++;
      }
    }
    return (follow: follow, lost: lost);
  }

  /// Undoes [change] of the chapter [file]: the editor and the draft follow,
  /// and the review is read again. Not while it is being read: the rows on
  /// screen are of the text before.
  Future<void> undo(String file, ChapterChange change) async {
    if (!canUndo) return;
    _reading = true;
    _result = null;
    _notify();
    try {
      await session.revert(file, change);
    } on Object catch (error) {
      _log.warning('could not undo a change: $error');
    }
    await load(quietly: true);
  }

  /// Saves the book. Not twice: a press while it saves does nothing.
  Future<EpubSaveResult?> save() async {
    final review = _review;
    if (!canSave || review == null) return null;
    _result = null;
    _phase = EpubReviewPhase.saving;
    _notify();
    EpubSaveResult result;
    try {
      result = await saveEpubBook(
        session: session,
        review: review,
        seams: seams,
        plan: _plan,
      );
    } on Object catch (error, stack) {
      _log.error('the save ended in an error: $error\n$stack');
      result = EpubSaveFailed(EpubSaveProblem.unexpected, '$error');
    }
    _result = result;
    _phase = result is EpubSaved
        ? EpubReviewPhase.saved
        : EpubReviewPhase.ready;
    _notify();
    if (result is EpubSaveFailed && result.problem == EpubSaveProblem.stale) {
      // The rows are not what the chapters say: they are made again, to be
      // looked at before another press.
      unawaited(load(quietly: true));
    }
    return result;
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

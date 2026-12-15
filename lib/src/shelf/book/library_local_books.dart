/// The open library's books as their own pages show them (#1524): what the
/// index has of a book, the place and the origin from their files, and the
/// verdict and marks from its companion notes.
///
/// Writes to the notes run one after another, in the order asked: two quick
/// taps on the stars end on the second, and a review saved while a rating is
/// being written loses neither.
library;

import 'dart:async';

import 'package:niman/src/annotations/annotation_mark.dart';
import 'package:niman/src/annotations/file_verdict.dart';
import 'package:niman/src/annotations/verdict_notes.dart';
import 'package:niman/src/opds/download/book_origins.dart';
import 'package:niman/src/reading/reading_positions.dart';
import 'package:niman/src/shelf/book/local_book.dart';
import 'package:niman/src/shelf/book/local_book_source.dart';
import 'package:niman/src/shelf/grid/shelf_read_state.dart';
import 'package:niman/src/shelf/library_shelf.dart';

/// The books of one open library, read and written through explicit seams.
final class LibraryLocalBooks implements LocalBookSource {
  /// Books of whichever library the seams answer for.
  ///
  /// [shelf] is the open library's Shelf, null when none is; its `want` has
  /// completed before a book is asked for. [verdicts] are its verdict notes,
  /// null when there is no library or it does not annotate, and [annotates]
  /// says whether it does. [beforeWrite] runs before a note is written (the
  /// open editors save theirs), [onWritten] after one was, and [today] is the
  /// day a book is marked as read.
  new({
    required this.shelf,
    required this.verdicts,
    required this._annotates,
    this.beforeWrite,
    this.onWritten,
    this.today = DateTime.now,
  });

  /// The open library's Shelf, or null when none is.
  final LibraryShelf? Function() shelf;

  /// The open library's verdicts, or null when they are not to be read or
  /// written.
  final Future<VerdictNotes?> Function() verdicts;

  /// Runs before a note is written.
  final Future<void> Function()? beforeWrite;

  /// Runs after a note was written.
  final void Function()? onWritten;

  /// Today, local time.
  final DateTime Function() today;

  final bool Function() _annotates;
  Future<void> _tail = Future<void>.value();

  @override
  bool get annotates => _annotates();

  @override
  Future<LocalBook?> read(String path) async {
    final shelf = this.shelf();
    if (shelf == null) return null;
    final book = (await shelf.queries.byPaths([path]))[path];
    if (book == null) return null;
    final notes = annotates ? await verdicts() : null;
    final (place, origin, companions) = await (
      ReadingPositions(shelf.root).entryOf(path),
      BookOrigins(shelf.root).originOf(path),
      notes == null
          ? Future.value(const <String>[])
          : notes.companions.of(path),
    ).wait;
    var verdict = FileVerdict.none;
    var marks = const <AnnotationMark>[];
    if (notes != null && companions.isNotEmpty) {
      (verdict, marks) = await (
        notes.readIn(companions.first),
        notes.companions.marksIn(path, companions),
      ).wait;
    }
    return LocalBook(
      book,
      state: ShelfReadState.of(
        finished: verdict.isRead,
        placed: place != null,
        progress: place?.progress,
      ),
      progress: place?.progress,
      verdict: verdict,
      companion: companions.firstOrNull,
      catalogId: origin?.catalogId,
      marks: marks,
    );
  }

  @override
  Future<void> rate(String path, int? stars) =>
      _write((notes) => notes.setRating(path, stars));

  @override
  Future<void> markRead(String path, {required bool read}) => _write(
    (notes) => read
        ? notes.finishIfUnset(path, today())
        : notes.setFinished(path, null),
  );

  @override
  Future<void> writeReview(String path, String review) =>
      _write((notes) => notes.setReview(path, review));

  /// Runs [write] once the writes asked before it have ended, whether they
  /// succeeded or not.
  Future<void> _write(Future<Object?> Function(VerdictNotes notes) write) {
    final done = _tail.then((_) async {
      final notes = annotates ? await verdicts() : null;
      if (notes == null) {
        throw StateError('The library has no verdicts to write');
      }
      await beforeWrite?.call();
      await write(notes);
      onWritten?.call();
    });
    _tail = done.then<void>((_) {}, onError: (Object _) {});
    return done;
  }
}

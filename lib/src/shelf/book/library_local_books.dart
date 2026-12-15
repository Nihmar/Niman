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

/// The books of one library, read and written through explicit seams.
///
/// It is that library's for good: once it is closed ([LibraryShelf.isDisposed])
/// nothing is read, and a write fails rather than land in the notes of the
/// library opened after it.
final class LibraryLocalBooks implements LocalBookSource {
  /// The books of the library of [shelf].
  ///
  /// [verdicts] are its verdict notes, null when it is closed or does not
  /// annotate, and [annotates] says whether it does. [beforeWrite] runs before
  /// a book's companion note, library-relative, is written (an open editor of
  /// it saves first, or it would write its copy back over the change); not for
  /// a note that is made. [onWritten] runs after a write, with the note that
  /// was there, null for one made. [today] is the day a book is marked as
  /// read.
  new({
    required this.shelf,
    required this.verdicts,
    required this._annotates,
    this.beforeWrite,
    this.onWritten,
    this.today = DateTime.now,
  });

  /// The library's Shelf.
  final LibraryShelf shelf;

  /// The library's verdicts, or null when they are not to be read or written.
  final Future<VerdictNotes?> Function() verdicts;

  /// Runs before a companion note is written.
  final Future<void> Function(String companion)? beforeWrite;

  /// Runs after a companion note was written.
  final void Function(String? companion)? onWritten;

  /// Today, local time.
  final DateTime Function() today;

  final bool Function() _annotates;
  Future<void> _tail = Future<void>.value();

  @override
  bool get annotates => _annotates();

  @override
  Future<LocalBook?> read(String path) async {
    if (shelf.isDisposed) return null;
    await shelf.want();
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
      _write(path, (notes) => notes.setRating(path, stars));

  @override
  Future<void> markRead(String path, {required bool read}) => _write(
    path,
    (notes) => read
        ? notes.finishIfUnset(path, today())
        : notes.setFinished(path, null),
  );

  @override
  Future<void> writeReview(String path, String review) =>
      _write(path, (notes) => notes.setReview(path, review));

  /// Runs [write], of the book at [path], once the writes asked before it have
  /// ended, whether they succeeded or not.
  Future<void> _write(
    String path,
    Future<Object?> Function(VerdictNotes notes) write,
  ) {
    final done = _tail.then((_) async {
      final notes = annotates ? await verdicts() : null;
      final companions = await notes?.companions.of(path);
      // Asked last: the library may have closed on the way here, and the
      // verdicts be another's.
      if (notes == null || companions == null || shelf.isDisposed) {
        throw StateError('The library has no verdicts to write');
      }
      if (companions.firstOrNull case final note?) {
        await beforeWrite?.call(note);
      }
      await write(notes);
      onWritten?.call(companions.firstOrNull);
    });
    _tail = done.then<void>((_) {}, onError: (Object _) {});
    return done;
  }
}

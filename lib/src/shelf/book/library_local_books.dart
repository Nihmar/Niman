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
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/epub/draft/epub_drafts.dart';
import 'package:niman/src/epub/rewrite/epub_rewrite.dart';
import 'package:niman/src/epub/rewrite/epub_rewrite_result.dart';
import 'package:niman/src/opds/download/book_origins.dart';
import 'package:niman/src/reading/reading_positions.dart';
import 'package:niman/src/shelf/book/local_book.dart';
import 'package:niman/src/shelf/book/local_book_batch.dart';
import 'package:niman/src/shelf/book/local_book_source.dart';
import 'package:niman/src/shelf/book_kind.dart';
import 'package:niman/src/shelf/grid/shelf_read_state.dart';
import 'package:niman/src/shelf/library_shelf.dart';
import 'package:niman/src/shelf/shelf_book.dart';

/// The books of one library, read and written through explicit seams.
///
/// It is that library's for good: once it is closed ([LibraryShelf.isDisposed])
/// nothing is read, and a write fails rather than land in the notes of the
/// library opened after it.
final class LibraryLocalBooks implements LocalBookSource, LocalBookBatch {
  /// The books of the library of [shelf].
  ///
  /// [verdicts] are its verdict notes, null when it is closed or does not
  /// annotate, and [annotates] says whether it does. [beforeWrite] runs before
  /// a book's companion note, library-relative, is written (an open editor of
  /// it saves first, or it would write its copy back over the change); not for
  /// a note that is made. [onWritten] runs after a write, or once after the
  /// writes of a batch, with the notes that were there: one that was made is
  /// not among them. [today] is the day a book is marked as read, and
  /// [drafts] is where the changes of a book's text wait to be saved.
  new({
    required this.shelf,
    required this.verdicts,
    required this._annotates,
    this.beforeWrite,
    this.onWritten,
    this.today = DateTime.now,
    this.drafts = const EpubDrafts.device(),
  });

  /// The library's Shelf.
  final LibraryShelf shelf;

  /// The library's verdicts, or null when they are not to be read or written.
  final Future<VerdictNotes?> Function() verdicts;

  /// Runs before a companion note is written.
  final Future<void> Function(String companion)? beforeWrite;

  /// Runs after companion notes were written.
  final void Function(Set<String> companions)? onWritten;

  static const AppLogger _log = AppLogger(name: 'shelf');

  /// Today, local time.
  final DateTime Function() today;

  /// The changes of the books' texts that are not saved yet.
  final EpubDrafts drafts;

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
    final (place, origin, companions, bar) = await (
      ReadingPositions(shelf.root).entryOf(path),
      BookOrigins(shelf.root).originOf(path),
      notes == null
          ? Future.value(const <String>[])
          : notes.companions.of(path),
      book.kind == BookKind.epub
          ? rewriteBarOf(path)
          : Future<EpubNotRewritten?>.value(),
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
      // The page lists what was made of the book; its bookmarks are not yet
      // there (#1575).
      marks: [
        for (final mark in marks)
          if (!mark.isBookmark) mark,
      ],
      rewriteBar: bar,
    );
  }

  @override
  Stream<void> changesOf(String path) => EpubDrafts.changes.where(
    (draft) => draft.root == shelf.root && draft.path == path,
  );

  @override
  Future<EpubNotRewritten?> rewriteBarOf(String path) =>
      epubRewriteBar(root: shelf.root, relativePath: path, drafts: drafts);

  @override
  Future<String?> describe(ShelfBook book) async =>
      shelf.isDisposed ? null : await shelf.descriptions.of(book);

  @override
  Future<void> rate(String path, int? stars) =>
      _write(path, (notes) => notes.setRating(path, stars));

  @override
  Future<void> markRead(String path, {required bool read}) =>
      _write(path, (notes) => _mark(notes, path, read: read));

  Future<Object?> _mark(
    VerdictNotes notes,
    String path, {
    required bool read,
  }) =>
      read ? notes.finishIfUnset(path, today()) : notes.setFinished(path, null);

  @override
  Future<List<String>> rateAll(List<String> paths, int? stars) =>
      _writeAll(paths, (notes, path) => notes.setRating(path, stars));

  @override
  Future<List<String>> markAllRead(List<String> paths, {required bool read}) =>
      _writeAll(paths, (notes, path) => _mark(notes, path, read: read));

  @override
  Future<void> writeReview(String path, String review) =>
      _write(path, (notes) => notes.setReview(path, review));

  /// Runs [write], of the book at [path], once the writes asked before it have
  /// ended, whether they succeeded or not.
  Future<void> _write(
    String path,
    Future<Object?> Function(VerdictNotes notes) write,
  ) {
    return _queued(() async {
      final note = await _writeOne(
        annotates ? await verdicts() : null,
        path,
        write,
      );
      onWritten?.call({?note});
    });
  }

  /// Runs [write] over each of [paths], as one of the writes that wait for
  /// each other: the companions are looked up once, a book that cannot be
  /// written does not stop the others, and who looks at the library hears of
  /// it once, at the end. Answers the paths that were not written.
  Future<List<String>> _writeAll(
    List<String> paths,
    Future<Object?> Function(VerdictNotes notes, String path) write,
  ) => _queued(
    () => shelf.quietly(() async {
      final notes = annotates ? await (await verdicts())?.lookedUp() : null;
      final failed = <String>[];
      final written = <String>{};
      for (final path in paths) {
        try {
          final note = await _writeOne(
            annotates ? notes : null,
            path,
            (notes) => write(notes, path),
          );
          if (note != null) written.add(note);
        } on Object catch (error) {
          _log.warning('"$path" could not be written: $error');
          failed.add(path);
        }
      }
      if (failed.length < paths.length) onWritten?.call(written);
      return failed;
    }),
  );

  /// Writes the companion note of the book at [path] with [write]; resolves
  /// to the note that was there, null when there was none.
  Future<String?> _writeOne(
    VerdictNotes? notes,
    String path,
    Future<Object?> Function(VerdictNotes notes) write,
  ) async {
    final companions = await notes?.companions.of(path);
    // Asked last: the library may have closed on the way here, and the
    // verdicts be another's.
    if (notes == null || companions == null || shelf.isDisposed) {
      throw StateError('The library has no verdicts to write');
    }
    final note = companions.firstOrNull;
    if (note != null) await beforeWrite?.call(note);
    await write(notes);
    return note;
  }

  Future<T> _queued<T>(Future<T> Function() run) {
    final done = _tail.then((_) => run());
    _tail = done.then<void>((_) {}, onError: (Object _) {});
    return done;
  }
}

import 'dart:async';

import 'package:niman/src/annotations/file_verdict.dart';
import 'package:niman/src/shelf/book/local_book.dart';
import 'package:niman/src/shelf/book/local_book_source.dart';
import 'package:niman/src/shelf/book_kind.dart';
import 'package:niman/src/shelf/grid/shelf_read_state.dart';
import 'package:niman/src/shelf/shelf_book.dart';

/// The book `Books/Dune.epub` of a fake library.
ShelfBook fakeShelfBook({
  String path = 'Books/Dune.epub',
  String? title = 'Dune',
  List<String> authors = const ['Frank Herbert'],
  String? series,
  String? seriesIndex,
  int? year,
  String? publisher,
  String? language,
  String? fingerprint = 'f1',
  BookKind kind = BookKind.epub,
}) => ShelfBook(
  id: 1,
  path: path,
  kind: kind,
  title: title,
  authors: authors,
  series: series,
  seriesIndex: seriesIndex,
  year: year,
  publisher: publisher,
  language: language,
  fingerprint: fingerprint,
);

/// A write asked of [FakeLocalBookSource] and held: the test answers it.
final class FakeWrite {
  new(this.call);

  /// What was asked: `rate:3`, `rate:null`, `markRead:true`, `review:text`.
  final String call;

  /// Completes when the write does.
  final Completer<void> done = Completer<void>();
}

/// A library of one book, which a page reads and writes.
///
/// Reads and writes answer at once from [book]; held, each waits for the test.
/// A write that succeeds changes [book], as the note would.
final class FakeLocalBookSource implements LocalBookSource {
  new({this.annotates = true, this.book});

  @override
  final bool annotates;

  /// What [read] answers; null for a book the library has not.
  LocalBook? book;

  /// What [describe] answers.
  String? description;

  /// How many times the book was asked what it is about.
  int described = 0;

  /// Whether a read waits for the test.
  bool holdReads = false;

  /// Whether a write waits for the test.
  bool holdWrites = false;

  /// Thrown by every read, when set.
  Object? readFails;

  /// Thrown by every write, when set.
  Error? writeFails;

  /// How many times the book was read.
  int reads = 0;

  /// Every call, in order: `read`, then the writes as [FakeWrite.call].
  final List<String> calls = [];

  /// The reads asked for while held, each with the answer it will get.
  final List<Completer<LocalBook?>> pendingReads = [];

  /// The writes asked for while held.
  final List<FakeWrite> pendingWrites = [];

  /// The reviews written, in order.
  List<String> get reviews => [
    for (final call in calls)
      if (call.startsWith('review:')) call.substring('review:'.length),
  ];

  @override
  Future<LocalBook?> read(String path) {
    reads++;
    calls.add('read');
    if (readFails case final error?) return Future.error(error);
    if (holdReads) {
      final answer = Completer<LocalBook?>();
      pendingReads.add(answer);
      return answer.future;
    }
    return Future.value(book);
  }

  /// Says that the book may read otherwise, as its draft does.
  final StreamController<void> changes = StreamController.broadcast();

  @override
  Stream<void> changesOf(String path) => changes.stream;

  @override
  Future<String?> describe(ShelfBook book) {
    described++;
    return Future.value(description);
  }

  @override
  Future<void> rate(String path, int? stars) => _write(
    'rate:$stars',
    () => _verdict(
      FileVerdict(
        rating: stars,
        finished: book?.verdict.finished,
        review: book?.verdict.review ?? '',
      ),
    ),
  );

  @override
  Future<void> markRead(String path, {required bool read}) => _write(
    'markRead:$read',
    () => _verdict(
      FileVerdict(
        rating: book?.verdict.rating,
        finished: read ? FileVerdict.dayOf(DateTime(2026, 12, 15)) : null,
        review: book?.verdict.review ?? '',
      ),
      read: read,
    ),
  );

  @override
  Future<void> writeReview(String path, String review) => _write(
    'review:$review',
    () => _verdict(
      FileVerdict(
        rating: book?.verdict.rating,
        finished: book?.verdict.finished,
        review: review,
      ),
    ),
  );

  Future<void> _write(String call, void Function() apply) async {
    calls.add(call);
    if (holdWrites) {
      final write = FakeWrite(call);
      pendingWrites.add(write);
      await write.done.future;
    }
    if (writeFails case final error?) throw error;
    apply();
  }

  void _verdict(FileVerdict verdict, {bool? read}) {
    final was = book;
    if (was == null) return;
    book = LocalBook(
      was.book,
      state: switch (read) {
        true => ShelfReadState.read,
        false =>
          was.progress == null ? ShelfReadState.unread : ShelfReadState.reading,
        null => was.state,
      },
      progress: was.progress,
      verdict: verdict,
      companion: was.companion ?? 'Annotations/Dune - Annotation.md',
      catalogId: was.catalogId,
      marks: was.marks,
      rewriteBar: was.rewriteBar,
    );
  }
}

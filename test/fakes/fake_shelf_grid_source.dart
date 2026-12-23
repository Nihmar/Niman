import 'dart:async';

import 'package:niman/src/reading/reading_chapter.dart';
import 'package:niman/src/shelf/book_kind.dart';
import 'package:niman/src/shelf/grid/shelf_counts.dart';
import 'package:niman/src/shelf/grid/shelf_filter.dart';
import 'package:niman/src/shelf/grid/shelf_grid_source.dart';
import 'package:niman/src/shelf/grid/shelf_item.dart';
import 'package:niman/src/shelf/grid/shelf_name.dart';
import 'package:niman/src/shelf/grid/shelf_read_state.dart';
import 'package:niman/src/shelf/grid/shelf_sort.dart';
import 'package:niman/src/shelf/shelf_book.dart';

/// The book [i] of a fake library: `Book 000.epub`, by `Author 0`.
ShelfItem fakeShelfItem(
  int i, {
  BookKind kind = BookKind.epub,
  int? rating,
  double? progress,
  ShelfReadState state = ShelfReadState.unread,
  String? title,
  List<String>? authors,
  String? ext,
  String? path,
  String? catalogId,
  int? chapters,
  ReadingChapter? chapter,
}) {
  final n = i.toString().padLeft(3, '0');
  final extension =
      ext ??
      switch (kind) {
        BookKind.epub => 'epub',
        BookKind.pdf => 'pdf',
        BookKind.comic => 'cbz',
      };
  return ShelfItem(
    ShelfBook(
      id: i + 1,
      path: path ?? 'Book $n.$extension',
      kind: kind,
      title: title ?? 'Book $n',
      authors: authors ?? ['Author $i'],
      chapters: chapters,
      fingerprint: 'f$i',
    ),
    state: state,
    rating: rating,
    progress: progress,
    chapter: chapter,
    catalogId: catalogId,
  );
}

/// One page asked of [FakeShelfGridSource], answered by the test.
final class FakePageCall {
  new(this.filter, this.sort, this.after, this.limit, {this.descending});

  final ShelfFilter filter;
  final ShelfSort sort;
  final bool? descending;
  final ShelfGridCursor? after;
  final int limit;
  final Completer<ShelfGridPage> completer = Completer<ShelfGridPage>();
}

/// A source over a list of books. Held, every page waits for the test to
/// answer it; otherwise it answers at once, `next` being the number of books
/// gone through.
final class FakeShelfGridSource implements ShelfGridSource {
  new(this.books, {this.hold = false});

  List<ShelfItem> books;
  bool hold;
  Object? failWith;

  /// What [counts] answers; the books by kind when null.
  ShelfCounts? counted;
  final List<FakePageCall> calls = [];
  int countCalls = 0;

  /// How many times the Reading row's books were asked for; they are
  /// answered at once, held or not, and are not in [calls].
  int readingCalls = 0;

  List<ShelfItem> _passing(ShelfFilter filter) => [
    for (final item in books)
      if ((filter.text.isEmpty || item.book.name.contains(filter.text)) &&
          (filter.state == null || filter.state == item.state))
        item,
  ];

  @override
  Future<List<String>> paths({ShelfFilter filter = ShelfFilter.none}) async => [
    for (final item in _passing(filter)) item.book.path,
  ];

  /// What [page] answers for [call] now.
  ShelfGridPage answerFor(FakePageCall call) {
    final shown = _passing(call.filter);
    final start = call.after?.ranked ?? 0;
    final end = start + call.limit;
    return ShelfGridPage(
      shown.skip(start).take(call.limit).toList(),
      next: end < shown.length ? ShelfGridCursor(ranked: end) : null,
    );
  }

  @override
  Future<ShelfGridPage> page({
    ShelfFilter filter = ShelfFilter.none,
    ShelfSort sort = ShelfSort.lastRead,
    bool? descending,
    ShelfGridCursor? after,
    int limit = 60,
  }) {
    final call = FakePageCall(
      filter,
      sort,
      after,
      limit,
      descending: descending,
    );
    if (filter.state != null) {
      readingCalls++;
      return Future.value(answerFor(call));
    }
    calls.add(call);
    final error = failWith;
    if (error != null) {
      call.completer.completeError(error);
    } else if (!hold) {
      call.completer.complete(answerFor(call));
    }
    return call.completer.future;
  }

  @override
  Future<ShelfCounts> counts() async {
    countCalls++;
    return counted ?? ShelfCounts(kinds: {BookKind.epub: books.length});
  }

  @override
  Future<List<ShelfName>> authors({String matching = '', int limit = 200}) =>
      Future.value(const []);

  @override
  Future<List<ShelfName>> series({String matching = '', int limit = 200}) =>
      Future.value(const []);
}

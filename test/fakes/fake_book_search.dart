// A books search a widget test scripts (#1510): the books it finds, the places
// of each, and what it was asked.
import 'dart:async';

import 'package:niman/src/search/books/book_search.dart';
import 'package:niman/src/search/query/search_order.dart';
import 'package:niman/src/search/query/search_query.dart';

/// A [BookSearchSource] over books the test lists.
final class FakeBookSearch implements BookSearchSource {
  /// Finds [hits] for every words query.
  new({List<BookHit>? hits}) : hits = hits ?? [];

  /// What every words query finds.
  List<BookHit> hits;

  /// The places of each book, by its path.
  final Map<String, List<BookPlace>> placesOf = {};

  /// While set, a search waits for it.
  Completer<void>? searchGate;

  /// While set, the places of a book are never read.
  bool placesNever = false;

  /// The text of each query asked, in order, and the order it was asked in.
  final List<(String, SearchOrder)> asked = [];

  /// How many reads of places were started, the path of each, and the
  /// `current` each was given.
  int placeReads = 0;
  final List<String> placesAsked = [];
  final List<bool Function()> currents = [];

  final StreamController<String> _changes =
      StreamController<String>.broadcast();

  /// Announces that the book at [path] was read again.
  void change(String path) => _changes.add(path);

  @override
  Stream<String> get changes => _changes.stream;

  @override
  Future<List<BookHit>> search(
    SearchQuery query, {
    SearchOrder order = SearchOrder.relevance,
    int limit = 30,
    bool Function()? current,
  }) async {
    asked.add((query.text, order));
    final gate = searchGate;
    if (gate != null) await gate.future;
    if (!(current?.call() ?? true)) return const [];
    return hits;
  }

  @override
  Future<List<BookPlace>> places(
    BookHit hit,
    SearchQuery query, {
    bool Function()? current,
  }) {
    placeReads++;
    placesAsked.add(hit.path);
    if (current != null) currents.add(current);
    if (placesNever) return Completer<List<BookPlace>>().future;
    return Future.value(
      placesOf[hit.path] ??
          [BookPlace(place: hit.place, label: hit.label, passage: '')],
    );
  }
}

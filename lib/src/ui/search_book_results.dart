import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:niman/src/search/books/book_search.dart';
import 'package:niman/src/search/books/book_texts.dart';
import 'package:niman/src/search/query/search_order.dart';
import 'package:niman/src/search/query/search_query.dart';

/// The In books group of the search results (#1510): the books that hold the
/// words of the query on screen, and what each row shows of them.
///
/// It follows the notes' results: a words query that lands asks the books'
/// index for its group, a newer query takes the place of one still being
/// asked, and a query of another mode (Contains, filters, the retry inside
/// words) has no group. The places of a book and their passages are read from
/// its file when its row is built, once for each, and forgotten when the
/// results are other ones or the books' index changed under them.
final class SearchBookResults extends ChangeNotifier {
  /// A group over the search [source] gives; null while the switch is off.
  new(this.source);

  /// The books' search, or null when none is read.
  final Future<BookSearchSource?> Function() source;

  /// The books found.
  List<BookHit> get hits => _hits;
  List<BookHit> _hits = const [];

  SearchQuery _query = SearchQuery.none;
  String? _asked;
  int _generation = 0;
  BookSearchSource? _heard;
  StreamSubscription<String>? _changes;
  final Map<int, Future<List<BookPlace>>> _places = {};
  final Map<int, List<BookPlace>> _loaded = {};

  /// The file of each book asked about, to forget the books that changed.
  final Map<int, String> _files = {};
  final Set<int> _open = {};
  bool _disposed = false;

  /// Results landed for [query] in [mode] (`words`, `contains`, `filters`),
  /// [order]ed. A [fresh] result set — another query, not the same one run
  /// again — has every row closed.
  void landed({
    required SearchQuery query,
    required String mode,
    required SearchOrder order,
    required bool fresh,
  }) {
    final wants = mode == 'words' && query.hasWords;
    final key = wants ? '${order.name}:${query.text}' : null;
    // The same results landing again — the notes' retry inside words — keep
    // the answer the books already have or are being asked for.
    if (!fresh && key != null && key == _asked) return;
    final generation = ++_generation;
    _query = query;
    _asked = key;
    if (fresh) _forget();
    if (!wants) {
      _set(const []);
      return;
    }
    if (fresh && _hits.isNotEmpty) _set(const []);
    unawaited(_ask(generation, query, order));
  }

  Future<void> _ask(
    int generation,
    SearchQuery query,
    SearchOrder order,
  ) async {
    BookSearchSource? source;
    var found = const <BookHit>[];
    try {
      source = await this.source();
      if (source != null && generation == _generation) {
        _listen(source);
        found = await source.search(
          query,
          order: order,
          current: () => generation == _generation,
        );
      }
    } on Object {
      // The books went while they were asked: no group.
    }
    // Another query landed meanwhile: its answer is the one wanted.
    if (generation != _generation) return;
    _set(found);
  }

  void _listen(BookSearchSource source) {
    if (identical(_heard, source)) return;
    unawaited(_changes?.cancel());
    _heard = source;
    _changes = source.changes.listen((path) {
      // A book was read again: what was read of that one is old, and of the
      // others is not.
      final ids = {
        for (final entry in _files.entries)
          if (entry.value == path) entry.key,
      };
      _places.removeWhere((id, _) => ids.contains(id));
      _loaded.removeWhere((id, _) => ids.contains(id));
    });
  }

  void _set(List<BookHit> hits) {
    if (_disposed) return;
    if (hits.isEmpty && _hits.isEmpty) return;
    _hits = hits;
    notifyListeners();
  }

  void _forget() {
    _files.clear();
    _places.clear();
    _loaded.clear();
    _open.clear();
  }

  /// Leaves no group: the query on screen has none.
  void clear() {
    _generation++;
    _asked = null;
    _forget();
    _set(const []);
  }

  /// The places of [hit] with their passages, read from its file once for the
  /// words searched; empty when there is none to show.
  Future<List<BookPlace>> placesOf(BookHit hit) {
    final cached = _places[hit.id];
    if (cached != null) return cached;
    final generation = _generation;
    _files[hit.id] = hit.path;
    final read = _read(hit, () => generation == _generation).then((places) {
      // Only what was read for the results on screen is kept.
      if (generation == _generation) _loaded[hit.id] = places;
      return places;
    });
    return _places[hit.id] = read;
  }

  Future<List<BookPlace>> _read(BookHit hit, bool Function() current) async {
    final source = await this.source();
    if (source == null) return const [];
    return await source.places(hit, _query, current: current);
  }

  /// Whether the other places of [hit] are open.
  bool isOpen(BookHit hit) => _open.contains(hit.id);

  /// Opens or closes the other places of [hit].
  void toggle(BookHit hit) {
    if (!_open.remove(hit.id)) _open.add(hit.id);
    notifyListeners();
  }

  /// The word the reader's find is opened on for [place] of [hit]: the first
  /// word marked in its passage, as the book writes it, when the passage was
  /// read; else the first word of the query. Never waits for a read: a tap
  /// opens at once.
  String findFor(BookHit hit, String place) {
    for (final shown in _loaded[hit.id] ?? const <BookPlace>[]) {
      if (shown.place == place) {
        final word = firstMarkedWord(shown.passage);
        if (word != null) return word;
      }
    }
    return _query.branches.firstOrNull?.firstOrNull?.text ?? '';
  }

  @override
  void dispose() {
    _disposed = true;
    _generation++;
    unawaited(_changes?.cancel());
    super.dispose();
  }
}

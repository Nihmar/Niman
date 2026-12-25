import 'dart:async';

import 'package:niman/src/search/passage_needle.dart';
import 'package:niman/src/search/passage_set.dart';
import 'package:niman/src/search/query/query_compiler.dart';
import 'package:niman/src/search/query/search_order.dart';
import 'package:niman/src/search/query/search_query.dart';
import 'package:niman/src/search/search_repo.dart';
import 'package:niman/src/search/vocab/suggestion.dart';

/// In-memory [SearchSource] for widget tests.
///
/// [hits] is returned for every word query (non-empty); contains mode
/// filters hits whose title, path or snippet contain the pattern
/// (case-insensitive) — the UI behaviors under test: debounce, supersede,
/// rendering, mode toggle and open-on-click.
final class FakeSearchSource implements SearchSource {
  /// Creates a fake source over [hits].
  new({List<SearchHit>? hits}) : hits = hits ?? [];

  /// The hits every word query returns (writable, so tests can reshuffle).
  List<SearchHit> hits;

  /// While set, a word search waits for it to complete: a query that takes
  /// its time.
  Completer<void>? searchGate;

  /// Which queries have been started, in order (for debounce assertions).
  final List<String> queries = [];

  int _invocation = 0;

  @override
  int begin() => ++_invocation;

  @override
  bool isCurrent(int id) => id == _invocation;

  /// The order each search was asked for in.
  final List<SearchOrder> orders = [];

  /// The filters of every query of filters asked for, in order.
  final List<SearchQuery> filterQueries = [];

  @override
  Future<List<SearchHit>> search(
    SearchQuery query, {
    required int? id,
    int limit = 200,
    SearchOrder order = SearchOrder.relevance,
    SearchHit? after,
  }) async {
    // What the index would be asked: the full-text expression of the words,
    // or the typed text of a query of filters.
    queries.add(compileQuery(query).match ?? query.text.trim());
    orders.add(order);
    if (!query.hasWords) filterQueries.add(query);
    await searchGate?.future;
    if (id != null && !isCurrent(id)) return const [];
    if (query.isEmpty) return const [];
    if (query.hasWords) return hits;
    // A query of filters is paged by path, as the index pages it.
    final listed = [
      for (final hit in hits)
        if (after == null || hit.path.compareTo(after.path) > 0) hit,
    ]..sort((a, b) => a.path.compareTo(b.path));
    pagesRead++;
    return listed.take(limit).toList();
  }

  /// How many pages of queries of filters have been read.
  int pagesRead = 0;

  @override
  Future<int?> count(SearchQuery query, {required int? id}) async =>
      id != null && !isCurrent(id) ? null : hits.length;

  /// The frontmatter keys the fake says the library has.
  Set<String> keys = {};

  @override
  Future<Set<String>> fieldKeys() async => keys;

  @override
  Future<List<SearchHit>> searchContains(
    String pattern, {
    required int id,
    int limit = 200,
    SearchOrder order = SearchOrder.relevance,
    SearchQuery? within,
  }) async {
    queries.add(pattern);
    if (!isCurrent(id)) return const [];
    if (pattern.isEmpty) return const [];
    final lower = pattern.toLowerCase();
    return [
      for (final hit in hits)
        if (hit.title.toLowerCase().contains(lower) ||
            hit.path.toLowerCase().contains(lower) ||
            hit.snippet.toLowerCase().contains(lower))
          hit,
    ];
  }

  /// While set, the contains scan's events come from it: a scan that takes
  /// its time, which a test steps by hand.
  StreamController<ContainsProgress>? containsEvents;

  /// How many contains streams — the scan, or the index's answer to Contains —
  /// have been started.
  int containsStreams = 0;

  @override
  Stream<ContainsProgress> searchContainsStream(
    String pattern, {
    required int id,
    int limit = 200,
    SearchOrder order = SearchOrder.relevance,
    SearchQuery? within,
  }) async* {
    containsStreams++;
    final events = containsEvents;
    if (events != null) {
      queries.add(pattern);
      yield* events.stream;
      return;
    }
    final hits = await searchContains(
      pattern,
      id: id,
      limit: limit,
      within: within,
    );
    yield ContainsProgress(
      hits: hits,
      scanned: hits.length,
      total: hits.length,
      done: true,
    );
  }

  /// How many notes have each value of a field, by the field; none by default.
  final Map<String, List<({String? value, int count})>> tallies = {};

  @override
  Future<List<({String? value, int count})>> tally(
    SearchQuery query,
    String key, {
    int limit = 50,
  }) async => tallies[key] ?? const [];

  /// What the index announces when it changes: a test fires it.
  final StreamController<void> changesController =
      StreamController<void>.broadcast();

  @override
  Stream<void> get changes => changesController.stream;

  /// While set, the retry inside words (#1504) is answered from it, a step at
  /// a time; else it finds nothing at once.
  StreamController<ContainsProgress>? insideWordsEvents;

  @override
  Stream<ContainsProgress> searchInsideWords(
    SearchQuery query, {
    required int id,
    int limit = 200,
    SearchOrder order = SearchOrder.relevance,
  }) async* {
    queries.add(query.containsText);
    final events = insideWordsEvents;
    if (events != null) {
      yield* events.stream;
      return;
    }
    yield const ContainsProgress(hits: [], scanned: 0, total: 0, done: true);
  }

  /// What the vocabulary suggests for a word, by the word as it is asked for;
  /// nothing by default.
  final Map<String, List<Suggestion>> suggestions = {};

  /// The words suggestions were asked for, in order.
  final List<String> suggestAsks = [];

  @override
  Future<List<Suggestion>> suggest(String word, {bool prefix = false}) async {
    suggestAsks.add(prefix ? '$word*' : word);
    return suggestions[word] ?? const [];
  }

  /// The passages a result's row reads, by path; none by default.
  final Map<String, PassageSet> passageSets = {};

  /// Holds a path's passages until its completer completes (a big note
  /// takes its time to read); a path without a gate answers at once.
  final Map<String, Completer<void>> passageGates = {};

  /// Every read of passages asked for, in order: the path and the needles.
  final List<(String, List<PassageNeedle>)> passageAsks = [];

  @override
  Future<PassageSet?> passages(
    SearchHit hit,
    List<PassageNeedle> needles,
  ) async {
    passageAsks.add((hit.path, needles));
    await passageGates[hit.path]?.future;
    return passageSets[hit.path];
  }
}

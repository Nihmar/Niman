import 'package:niman/src/core/logging.dart';
import 'package:niman/src/search/query/search_order.dart';
import 'package:niman/src/search/query/search_query.dart';
import 'package:niman/src/search/search_repo.dart';
import 'package:niman/src/ui/search_inside_words_notice.dart';
import 'package:niman/src/ui/search_query_pager.dart';
import 'package:niman/src/ui/search_query_rules.dart';

/// Puts results on screen for a query issued as `id`, in `mode` (`words`,
/// `filters` or `contains`); with `scan` set, more are still to come (#1038);
/// `insideWords` says whether they are a word search's retry (#1504), and
/// `ordered` whether they are in the order asked for (#1506).
typedef SearchLanding = void Function({
  required int id,
  required String mode,
  required SearchQuery query,
  required List<SearchHit> results,
  required Stopwatch clock,
  QueryPager? pager,
  ContainsProgress? scan,
  InsideWords insideWords,
  bool ordered,
});

/// Runs a query against the source and hands what comes back to the screen:
/// a word search, a query of filters read a page at a time (#1037), a
/// Contains search as it goes (#1038), and the retry of a word search that
/// found nothing, inside words, from the index alone (#1504).
final class SearchRunner {
  /// Runs for a screen that takes results through [land].
  new({
    required this.land,
    required this.alive,
    required this.rebuild,
    required this.isShown,
    required this.groupRows,
    required this.retrying,
    required this.abandoned,
    required this.settled,
  });

  /// Puts results on screen.
  final SearchLanding land;

  /// Whether the screen is still there.
  final bool Function() alive;

  /// Redraws the screen.
  final void Function() rebuild;

  /// Whether the pages of a query of filters are the ones on screen.
  final bool Function(QueryPager pager) isShown;

  /// How many Tasks and events rows answer the query on screen.
  final int Function() groupRows;

  /// The retry inside words begins: the line and the bar go up at once.
  final void Function() retrying;

  /// The retry ended with nothing to show: the line and the bar come down.
  final void Function() abandoned;

  /// A word search is over, with whatever its retry found, and `id` is still
  /// the query wanted (#1503).
  final void Function(SearchSource source, int id, SearchQuery query) settled;

  /// Runs [query] on [source], in Contains mode when [contains], for its
  /// results in [order].
  Future<void> run(
    SearchSource source,
    SearchQuery query, {
    required bool contains,
    SearchOrder order = SearchOrder.relevance,
  }) async {
    final id = source.begin();
    final scan = scansNotes(query, contains: contains);
    final mode = scan
        ? 'contains'
        : query.hasWords
        ? 'words'
        : 'filters';
    const AppLogger(name: 'search.ui')
        .debug('issue id $id ($mode) "${query.text.trim()}"');
    final clock = Stopwatch()..start();
    if (scan) {
      await _contains(source, id, query, clock, order);
      return;
    }
    // A query of filters is read a page at a time (#1037).
    final pager = query.hasWords
        ? null
        : QueryPager(source, query, order: order);
    final results = pager != null
        ? await pager.first(id: id)
        : await source.search(query, id: id, order: order);
    if (!source.isCurrent(id) || !alive()) return;
    land(
      id: id,
      mode: mode,
      query: query,
      results: results,
      pager: pager,
      clock: clock,
    );
    if (pager != null && await pager.loadTotal() && alive()) {
      if (isShown(pager)) rebuild();
    }
    if (pager != null) return;
    // No whole word: each word looked for inside words, from the index
    // alone, with a line that says so (#1504).
    if (results.isEmpty && groupRows() == 0 && retriesInsideWords(query)) {
      retrying();
      await _insideWords(source, id, query, clock, order);
    }
    if (source.isCurrent(id) && alive()) settled(source, id, query);
  }

  /// The retry of a word search that found nothing: the index's answer, or
  /// the offer to read the notes when it has none (#1504). It never reads
  /// them by itself.
  Future<void> _insideWords(
    SearchSource source,
    int id,
    SearchQuery query,
    Stopwatch clock,
    SearchOrder order,
  ) async {
    var answered = false;
    await for (final progress in source.searchInsideWords(
      query,
      id: id,
      order: order,
    )) {
      if (!source.isCurrent(id) || !alive()) return;
      answered = progress.done;
      land(
        id: id,
        mode: 'contains',
        query: query,
        results: progress.hits,
        scan: progress.done ? null : progress,
        clock: clock,
        insideWords: progress.needsScan ? InsideWords.offer : InsideWords.retry,
      );
    }
    // Ended with nothing landed: the line has nothing to say.
    if (!answered && source.isCurrent(id) && alive()) abandoned();
  }

  /// A Contains search of [query]'s words: answered from the index's terms or
  /// by a scan of the notes, hits and progress shown as they come in, and
  /// Stop ends it with what it has (#1038). The filters narrow the notes.
  Future<void> _contains(
    SearchSource source,
    int id,
    SearchQuery query,
    Stopwatch clock,
    SearchOrder order,
  ) async {
    await for (final progress in source.searchContainsStream(
      query.containsText,
      id: id,
      order: order,
      within: query,
    )) {
      if (!source.isCurrent(id) || !alive()) return;
      land(
        id: id,
        mode: 'contains',
        query: query,
        results: progress.hits,
        scan: progress.done ? null : progress,
        clock: clock,
        ordered: progress.ordered || progress.looking,
      );
    }
  }
}

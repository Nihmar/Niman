/// FTS5 word search over the index's word index, and the contains scan
/// over the notes themselves (design.md: search/search_repo.dart).
///
/// The query is a parsed `SearchQuery` compiled to SQL (`search/query/`): the
/// typed text is never passed to the engine raw. Ranking is
/// `bm25` weighted by column (`db/notes_fts.dart`: title, aliases, headings and
/// tags above the body, lower is better); a query of filters alone lists its
/// notes in path order.
///
/// The index keeps no copy of the text (`IndexDatabase`), so what is read
/// out of a note — a word result's best passage (`passage_reader.dart`), a
/// contains match's excerpt (`search_excerpt.dart`) — is read from the note
/// on disk, off the UI isolate.
library;

import 'dart:async';
import 'dart:isolate';

import 'package:drift/drift.dart' show QueryRow;
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/search/contains_lookups.dart';
import 'package:niman/src/search/note_scan.dart';
import 'package:niman/src/search/passage_needle.dart';
import 'package:niman/src/search/passage_set.dart';
import 'package:niman/src/search/query/folder_index.dart';
import 'package:niman/src/search/query/query_compiler.dart';
import 'package:niman/src/search/query/query_languages.dart';
import 'package:niman/src/search/query/query_needles.dart';
import 'package:niman/src/search/query/query_note_source.dart';
import 'package:niman/src/search/query/query_stems.dart';
import 'package:niman/src/search/query/ranked_notes.dart';
import 'package:niman/src/search/query/search_order.dart';
import 'package:niman/src/search/query/search_query.dart';
import 'package:niman/src/search/search_excerpt.dart';
import 'package:niman/src/search/tokens/cjk_bigrams.dart';
import 'package:niman/src/search/tokens/stem_language.dart';
import 'package:niman/src/search/vocab/contains_expander.dart';
import 'package:niman/src/search/vocab/contains_plan.dart';
import 'package:niman/src/search/vocab/suggestion.dart';
import 'package:niman/src/search/vocab/vocabulary_cancelled.dart';
import 'package:niman/src/search/vocab/vocabulary_job.dart';
import 'package:niman/src/search/vocab/vocabulary_runner.dart';
import 'package:niman/src/search/vocab/word_suggester.dart';
import 'package:niman/src/search/whiteboard_passages.dart';
import 'package:path/path.dart' as p;

/// One ranked search hit.
final class SearchHit {
  /// Creates a hit.
  const new({
    required this.noteId,
    required this.path,
    required this.title,
    required this.snippet,
    this.orderKey,
  });

  /// The note row id (also the FTS rowid).
  final int noteId;

  /// Library-relative note path.
  final String path;

  /// The frontmatter title, or the name without its `.md` or `.canvas`.
  final String title;

  /// The text around the first match, with `<mark>`/`</mark>` around it;
  /// empty when there is none to show, or none yet — a word result's
  /// passage is read on demand ([SearchSource.passages]).
  final String snippet;

  /// The note's place in the list it was read from, for a list read a page
  /// at a time: what the next page starts after (`SearchSource.search`).
  final Object? orderKey;
}

/// How far a contains scan has got (#1038): the hits so far, in path
/// order, and how many of the library's notes it has read.
final class ContainsProgress {
  /// A scan that has read [scanned] of [total] notes and found [hits].
  const new({
    required this.hits,
    required this.scanned,
    required this.total,
    this.done = false,
    this.looking = false,
    this.needsScan = false,
    this.ordered = false,
  });

  /// Every hit found so far, in path order.
  final List<SearchHit> hits;

  /// How many notes have been read.
  final int scanned;

  /// How many notes the scan reads in all.
  final int total;

  /// Whether the scan is over: it found enough hits, or read every note.
  final bool done;

  /// Whether the index's terms are still being looked up, before any note is
  /// read (#1504): the answer is the index's, or else the scan starts.
  final bool looking;

  /// Whether the index could not answer, and nothing was read: only a scan of
  /// the notes can (`SearchSource.searchInsideWords`, #1504). Always with
  /// [done] and no hits.
  final bool needsScan;

  /// Whether [hits] are in the order asked for: the index's answer is, a scan
  /// of the notes gives them in path order as it reads.
  final bool ordered;
}

/// The search data source the UI talks to: FTS word search and the
/// contains scan, both with the invocation-id guard.
///
/// [SearchRepo] is the production implementation over drift; widget tests
/// inject a fake.
abstract interface class SearchSource {
  /// Starts a new query; the previous one's results are superseded.
  int begin();

  /// Whether [id] is still the latest query (results are still wanted).
  bool isCurrent(int id);

  /// The notes [query] names in [order]: with words, the first [limit] of
  /// them; without, the filters' notes, [limit] of them after [after], the
  /// last hit of the page before. [id] from [begin]; superseded queries return
  /// no hits. A null [id] is a read outside the typed sequence — the Home's
  /// search tile (#535) — which supersedes nothing and is never superseded.
  Future<List<SearchHit>> search(
    SearchQuery query, {
    required int? id,
    int limit = 200,
    SearchOrder order = SearchOrder.relevance,
    SearchHit? after,
  });

  /// How many notes a query of filters, without words, names in all; null
  /// when [id] — from [begin], or null for a read outside the typed sequence
  /// — is superseded before it runs or while it runs, or it fails.
  Future<int?> count(SearchQuery query, {required int? id});

  /// The frontmatter keys the notes of the library have, lowercased: the
  /// names a `name:value` of the query box can be a filter of.
  Future<Set<String>> fieldKeys();

  /// The contains-mode hits: notes whose text contains [pattern]
  /// (case- and accent-insensitive, a literal string), in path order, each
  /// with an excerpt cut around the first match; with [within], only the
  /// notes its filters and exclusions name. [id] from [begin]; superseded
  /// queries return no hits.
  Future<List<SearchHit>> searchContains(
    String pattern, {
    required int id,
    int limit = 200,
    SearchOrder order = SearchOrder.relevance,
    SearchQuery? within,
  });

  /// The contains scan as it goes (#1038): an event after each step with the
  /// hits found so far and how far the scan has read, the last one with
  /// [ContainsProgress.done]. Ends without one when [id] is superseded —
  /// by a new query, or by `begin()` as Stop — within a step of it.
  Stream<ContainsProgress> searchContainsStream(
    String pattern, {
    required int id,
    int limit = 200,
    SearchOrder order = SearchOrder.relevance,
    SearchQuery? within,
  });

  /// A word search that found nothing, run again inside words from the index
  /// alone (#1504): each positive word of [query] is looked up as its own
  /// piece among the index's terms, the notes holding all of them are ranked
  /// like a word search's, and the filters and exclusions narrow them. A word
  /// inside too many terms to list is looked for as typed beside the others. It
  /// never
  /// reads a note: when the index cannot answer for a word (punctuation, a
  /// piece too short, an unreadable vocabulary…) the one event is
  /// [ContainsProgress.needsScan], and the scan is the user's to ask for.
  /// Ends without one when [id] is superseded — by a new query, or by
  /// `begin()` as Stop — which also drops the lookup on.
  Stream<ContainsProgress> searchInsideWords(
    SearchQuery query, {
    required int id,
    int limit = 200,
    SearchOrder order = SearchOrder.relevance,
  });

  /// The best passage of [hit] for [needles], and how many matches it holds
  /// (#1505): read from the note when a row asks for it, so a search answers
  /// with its list and reads only the notes whose rows are shown. Null when
  /// the note has no match (the words are only in the title) or cannot be
  /// read.
  Future<PassageSet?> passages(SearchHit hit, List<PassageNeedle> needles);

  /// Fires when the index changed: notes were written, renamed or deleted.
  /// What was read of the notes for results on screen is old after it.
  Stream<void> get changes;

  /// The terms of the index's vocabulary near [word] (#1503), the nearest
  /// first, for a query that found little: none when the notes hold the word
  /// itself — as the start of a term when [prefix], the word still being
  /// typed — when nothing lies near it, when the vocabulary cannot be read,
  /// and when the question is dropped: a new `begin()` ends the ones on.
  Future<List<Suggestion>> suggest(String word, {bool prefix = false});
}

/// Runs the word search and drops the results of a superseded query.
///
/// The UI starts a new query per keystroke (debounced): it calls [begin],
/// awaits the repo, and discards the response when another `begin` has
/// been issued in the meantime — the invocation-id guard. Not stateful
/// beyond the counter, so one instance can back several screens.
final class SearchRepo implements SearchSource {
  /// Creates the repo over [IndexDatabase], for the library at [root] — the
  /// notes the excerpts and the contains scan are read from.
  ///
  /// With a [vocabulary] a Contains search is answered from the terms the
  /// index holds, and reads the notes only when that cannot (#1504); without
  /// one it always reads them. The index's [changes] drop what is kept of
  /// the index (the terms, the folders): [close] stops listening. They are
  /// announced on [SearchSource.changes] too.
  new(
    this._db, {
    required this.root,
    this.rankedMatches = 20000,
    VocabularyRunner? vocabulary,
    Stream<void>? changes,
    Set<StemLanguage> Function()? stemLanguages,
    this._now = DateTime.now,
  }) : _languages = QueryLanguages(_db, stemLanguages ?? _noLanguages),
       changes = changes ?? const Stream<void>.empty(),
       _lookups = vocabulary == null
           ? null
           : ContainsLookups(ContainsExpander(vocabulary)),
       _suggester = vocabulary == null ? null : WordSuggester(vocabulary) {
    _changes = changes?.listen((_) {
      _folders.invalidate();
      _languages.invalidate();
      _lookups?.invalidate();
    });
  }

  @override
  final Stream<void> changes;

  final IndexDatabase _db;

  /// The languages a word search also asks the stems of its words in.
  final QueryLanguages _languages;

  static Set<StemLanguage> _noLanguages() => const {};

  /// The clock the ranking tells a recent note by.
  final DateTime Function() _now;
  final ContainsLookups? _lookups;
  final WordSuggester? _suggester;
  final Set<VocabularyJob<WordCheck>> _suggesting = {};
  late final FolderIndex _folders = FolderIndex(_db, cached: true);
  StreamSubscription<void>? _changes;

  /// Absolute path of the library root.
  final String root;

  /// How many matches a word search ranks at most when its last term is a
  /// short prefix (#1039). `co*` over a large library has hundreds of
  /// thousands of matches, and bm25 is computed for each before the limit
  /// applies: such a query is ranked over the first [rankedMatches] of
  /// them, in the index's own order. A full word, or a longer prefix, is
  /// ranked over all its matches: the best title hit must not be dropped
  /// for sitting past the cap.
  final int rankedMatches;

  int _invocation = 0;

  /// The end of the line of queries waiting for the connection (see
  /// [_turn]).
  Future<void> _line = Future<void>.value();

  /// Stops listening to the index's changes and drops a lookup still on.
  Future<void> close() async {
    _dropVocabularyQuestions();
    await _changes?.cancel();
  }

  @override
  int begin() {
    // A new query is the end of the questions of the one before.
    _dropVocabularyQuestions();
    return ++_invocation;
  }

  void _dropVocabularyQuestions() {
    _lookups?.cancel();
    for (final job in [..._suggesting]) {
      job.cancel();
    }
    _suggesting.clear();
  }

  @override
  Future<List<Suggestion>> suggest(String word, {bool prefix = false}) async {
    final suggester = _suggester;
    // The terms of a CJK word are bigrams: nothing near it to suggest.
    if (suggester == null || hasCjk(word)) return const [];
    final job = suggester.check(word, prefix: prefix);
    _suggesting.add(job);
    try {
      return (await job.result).suggestions;
    } on Object catch (e) {
      // Dropped, or the vocabulary could not be read: no suggestion.
      if (e is! VocabularyCancelled) {
        const AppLogger(name: 'search').warning('suggestions for "$word": $e');
      }
      return const [];
    } finally {
      _suggesting.remove(job);
    }
  }

  /// Runs [run] in its turn: after every query before it has finished, and
  /// only if [id] is still the one wanted by then (#1039). The connection
  /// takes one statement at a time, so a statement sent while another runs
  /// only waits — and ran to the end even when the typist had moved on
  /// long before it started. A query that was superseded in the line never
  /// reaches SQLite; [skipped] is what it answers.
  Future<T> _turn<T>(int? id, T skipped, Future<T> Function() run) async {
    final before = _line;
    final done = Completer<void>();
    _line = done.future;
    try {
      await before;
      if (id != null && !isCurrent(id)) return skipped;
      return await run();
    } finally {
      done.complete();
    }
  }

  @override
  bool isCurrent(int id) => id == _invocation;

  @override
  Future<List<SearchHit>> search(
    SearchQuery query, {
    required int? id,
    int limit = 200,
    SearchOrder order = SearchOrder.relevance,
    SearchHit? after,
  }) async {
    if (query.isEmpty) return const [];
    const log = AppLogger(name: 'search');
    final clock = Stopwatch()..start();
    List<QueryRow>? rows;
    try {
      rows = await _turn<List<QueryRow>?>(id, null, () async {
        final compiled = await compileFor(
          _db,
          query,
          folders: _folders,
          stems: await _languages.stems(),
        );
        return compiled.match == null
            ? await runQueryStatement(
                _db,
                compiled.listed(
                  limit: limit,
                  order: order,
                  after: after == null ? null : _placeOf(after),
                ),
              )
            : await _matched(
                compiled,
                limit: limit,
                order: order,
                // Alternatives are no one name.
                name: query.branches.length == 1 ? query.containsText : '',
              );
      });
    } on Object catch (e) {
      log.warning('search failed for "${query.text}": $e');
      return const [];
    }
    if (rows == null) {
      log.debug(
        'search "${query.text}" (id $id): superseded in line — never run',
      );
      return const [];
    }
    if (id != null && !isCurrent(id)) {
      log.debug(
        'search "${query.text}" (id $id): superseded by id $_invocation '
        '— dropped',
      );
      return const [];
    }
    log.debug(
      'search "${query.text}" -> ${rows.length} hit(s) '
      'in ${clock.elapsedMilliseconds} ms',
    );
    return [for (final row in rows) _hitOf(row, snippet: '')];
  }

  @override
  Future<int?> count(SearchQuery query, {required int? id}) async {
    if (query.isEmpty) return 0;
    try {
      final rows = await _turn<List<QueryRow>?>(id, null, () async {
        final compiled = await compileFor(_db, query, folders: _folders);
        return await runQueryStatement(_db, compiled.count());
      });
      if (rows == null || (id != null && !isCurrent(id))) return null;
      return rows.single.read<int>('c');
    } on Object catch (e) {
      const AppLogger(name: 'search').warning('count failed: $e');
      return null;
    }
  }

  @override
  Future<Set<String>> fieldKeys() async {
    // A skip scan of `fields_key_value`: each step asks the index for the
    // next key past the last, so it reads one entry per key, not one per
    // field of every note.
    try {
      final rows = await _db
          .customSelect(
            'WITH RECURSIVE k(key) AS '
            '(SELECT min(key) FROM frontmatter_fields UNION ALL '
            'SELECT (SELECT min(key) FROM frontmatter_fields '
            'WHERE key > k.key) FROM k WHERE k.key IS NOT NULL) '
            'SELECT key FROM k WHERE key IS NOT NULL',
          )
          .get();
      return {for (final row in rows) row.read<String>('key')};
    } on Object catch (e) {
      const AppLogger(name: 'search').warning('field keys failed: $e');
      return const {};
    }
  }

  /// The notes the words of [compiled] match, at most [limit] in [order];
  /// [name] is the text a note named exactly so is put first for.
  Future<List<QueryRow>> _matched(
    CompiledQuery compiled, {
    required int limit,
    required SearchOrder order,
    required String name,
  }) => order == SearchOrder.relevance
      ? rankedNotes(
          _db,
          compiled,
          limit: limit,
          rankedMatches: rankedMatches,
          name: name,
          now: _now(),
        )
      : runQueryStatement(
          _db,
          compiled.stemmed == null
              ? compiled.ordered(order, limit: limit)
              : compiled.stemmedOrdered(order, limit: limit),
        );

  @override
  Future<PassageSet?> passages(
    SearchHit hit,
    List<PassageNeedle> needles,
  ) async {
    if (needles.isEmpty) return null;
    try {
      final stems = await _languages.stems();
      return await _passagesOf(p.join(root, hit.path), [
        for (final needle in needles) _withStems(needle, stems),
      ], _languages.library());
    } on Object catch (e) {
      const AppLogger(name: 'search').warning('passages of ${hit.path}: $e');
      return null;
    }
  }

  /// [needle] with the stems of its word in [stems]: a piece of text looked
  /// for inside words has none.
  static PassageNeedle _withStems(PassageNeedle needle, QueryStems stems) =>
      needle.mode == PassageMode.contains || stems.isEmpty
      ? needle
      : PassageNeedle(
          needle.text,
          mode: needle.mode,
          stems: stems.ofText(needle.text).toSet(),
        );

  @override
  Future<List<SearchHit>> searchContains(
    String pattern, {
    required int id,
    int limit = 200,
    SearchOrder order = SearchOrder.relevance,
    SearchQuery? within,
  }) async {
    var hits = const <SearchHit>[];
    await for (final progress in searchContainsStream(
      pattern,
      id: id,
      limit: limit,
      order: order,
      within: within,
    )) {
      hits = progress.hits;
    }
    return isCurrent(id) ? hits : const [];
  }

  @override
  Stream<ContainsProgress> searchContainsStream(
    String pattern, {
    required int id,
    int limit = 200,
    SearchOrder order = SearchOrder.relevance,
    SearchQuery? within,
  }) async* {
    // A scan of the notes themselves, in path order: the index keeps no
    // copy of their text to scan instead. The walk — the listing, the
    // isolates, the stopping — is `scanNotes`', shared with the replace; the
    // query is asked after each step whether it is still the one wanted, so
    // a keystroke stops the scan it replaces.
    if (foldForSearch(pattern).isEmpty) {
      yield const ContainsProgress(hits: [], scanned: 0, total: 0, done: true);
      return;
    }
    const log = AppLogger(name: 'search');
    final clock = Stopwatch()..start();
    if (_lookups != null) {
      // The index's terms first: they name the notes in one statement.
      yield const ContainsProgress(
        hits: [],
        scanned: 0,
        total: 0,
        looking: true,
      );
      final plan = await _lookups.plan(pattern);
      if (!isCurrent(id)) return;
      switch (plan) {
        // The piece is not wanted any more: the notes are not read for it.
        case ContainsFallback(reason: ContainsFallbackReason.cancelled):
          return;
        case ContainsExpansion():
          final expression = plan.expression;
          final found = expression == null
              ? const <SearchHit>[]
              : await _expansionHits(
                  expression,
                  within,
                  id,
                  limit: limit,
                  order: order,
                );
          if (!isCurrent(id)) return;
          if (found != null) {
            log.debug(
              'contains "$pattern" from the index -> ${found.length} hit(s) '
              'in ${clock.elapsedMilliseconds} ms',
            );
            yield ContainsProgress(
              hits: found,
              scanned: found.length,
              total: found.length,
              done: true,
              ordered: true,
            );
            return;
          }
        case ContainsFallback():
          break;
      }
      // Read the notes: the scan's own first sign.
      yield const ContainsProgress(hits: [], scanned: 0, total: 0);
    }
    final hits = <SearchHit>[];
    var read = 0;
    var total = 0;
    try {
      final steps = scanNotes<String?>(
        // Every note, or those the filters name.
        within == null || !within.hasRestrictions
            ? IndexNoteSource(_db, whiteboards: true)
            : QueryNoteSource(
                _db,
                await compileFor(_db, within.withoutWords, folders: _folders),
                whiteboards: true,
              ),
        // Every note only up to its first match, on an isolate.
        read: (rows) => _containsExcerpts([
          for (final row in rows) p.join(root, row.path),
        ], pattern),
        isCurrent: () => isCurrent(id),
      );
      await for (final step in steps) {
        read = step.scanned;
        total = step.total;
        for (final (row, excerpt) in step.results) {
          if (excerpt != null && hits.length < limit) {
            hits.add(_scanHit(row, snippet: excerpt));
          }
        }
        if (step.done || hits.length >= limit) break;
        // The first sign of the scan, and then after each step.
        yield ContainsProgress(
          hits: List.unmodifiable(hits),
          scanned: read,
          total: total,
        );
      }
    } on Object catch (e) {
      log.warning('contains search failed for "$pattern": $e');
      if (!isCurrent(id)) return;
    }
    if (!isCurrent(id)) {
      log.debug(
        'contains "$pattern" (id $id): superseded by id $_invocation '
        'after $read note(s) — dropped',
      );
      return;
    }
    log.debug(
      'contains "$pattern" -> ${hits.length} hit(s) from $read note(s) '
      'in ${clock.elapsedMilliseconds} ms',
    );
    yield ContainsProgress(
      hits: List.unmodifiable(hits),
      scanned: read,
      total: total,
      done: true,
    );
  }

  /// The notes [expression] names, ranked like a word search, narrowed by the
  /// filters and exclusions of [within]; null when the statement failed.
  Future<List<SearchHit>?> _expansionHits(
    String expression,
    SearchQuery? within,
    int id, {
    required int limit,
    required SearchOrder order,
  }) async {
    try {
      final rows = await _turn<List<QueryRow>?>(id, null, () async {
        final compiled = await compileFor(
          _db,
          (within ?? SearchQuery.none).withoutWords,
          folders: _folders,
          wordsExpression: expression,
        );
        return await _matched(
          compiled,
          limit: limit,
          order: order,
          name: within?.containsText ?? '',
        );
      });
      if (rows == null) return const [];
      return [for (final row in rows) _hitOf(row, snippet: '')];
    } on Object catch (e) {
      const AppLogger(name: 'search').warning('contains from the index: $e');
      return null;
    }
  }

  @override
  Stream<ContainsProgress> searchInsideWords(
    SearchQuery query, {
    required int id,
    int limit = 200,
    SearchOrder order = SearchOrder.relevance,
  }) async* {
    const unanswered = ContainsProgress(
      hits: [],
      scanned: 0,
      total: 0,
      done: true,
      needsScan: true,
    );
    final lookups = _lookups;
    final pieces = insideWordsOf(query);
    yield const ContainsProgress(hits: [], scanned: 0, total: 0, looking: true);
    if (lookups == null || pieces.isEmpty) {
      yield unanswered;
      return;
    }
    // One piece at a time: each is a lookup of its own among the terms, and
    // the one on is dropped by a new query.
    final expressions = <String>[];
    // Words inside too many terms to list (`di`, `the`), looked for as typed.
    final broad = <String>[];
    for (final piece in pieces) {
      final plan = await lookups.plan(piece);
      if (!isCurrent(id)) return;
      switch (plan) {
        case ContainsFallback(reason: ContainsFallbackReason.cancelled):
          return;
        case ContainsFallback(reason: ContainsFallbackReason.tooManyTerms):
          broad.add(piece);
        case ContainsFallback():
          yield unanswered;
          return;
        case ContainsExpansion(expression: null):
          // No term holds the word: no note does.
          yield const ContainsProgress(
            hits: [],
            scanned: 0,
            total: 0,
            done: true,
          );
          return;
        case ContainsExpansion(:final expression?):
          expressions.add(expression);
      }
    }
    if (expressions.isEmpty) {
      yield unanswered;
      return;
    }
    final found = await _expansionHits(
      [
        for (final expression in expressions) '($expression)',
        for (final piece in broad) wordMatch(piece),
      ].join(' AND '),
      query,
      id,
      limit: limit,
      order: order,
    );
    if (!isCurrent(id)) return;
    yield found == null || (found.isEmpty && broad.isNotEmpty)
        ? unanswered
        : ContainsProgress(
            hits: found,
            scanned: found.length,
            total: found.length,
            done: true,
            ordered: true,
          );
  }

  /// Where [hit] stands in the list it was read from.
  static OrderedRow _placeOf(SearchHit hit) =>
      (id: hit.noteId, orderKey: hit.orderKey ?? hit.path);

  static SearchHit _hitOf(QueryRow row, {required String snippet}) => _hit(
    id: row.read<int>('id'),
    path: row.read<String>('path'),
    name: row.read<String>('name'),
    title: row.read<String?>('title'),
    snippet: snippet,
    orderKey: row.data['order_key'],
  );

  static SearchHit _scanHit(ScanRow row, {required String snippet}) => _hit(
    id: row.id,
    path: row.path,
    name: row.name,
    title: row.title,
    snippet: snippet,
  );

  static SearchHit _hit({
    required int id,
    required String path,
    required String name,
    required String? title,
    required String snippet,
    Object? orderKey,
  }) => SearchHit(
    noteId: id,
    path: path,
    title: title ?? name.replaceFirst(_textExtension, ''),
    snippet: snippet,
    orderKey: orderKey,
  );
}

/// What a title leaves out of the name of a note or a whiteboard.
final RegExp _textExtension = RegExp(r'\.(md|canvas)$', caseSensitive: false);

// The isolate runs are top-level so each closure captures only the plain
// values it is handed: inside a method it would capture the method's
// context, which holds the async body's future and cannot be sent.

/// The passages of the note at [abs] for [needles], on an isolate.
Future<PassageSet?> _passagesOf(
  String abs,
  List<PassageNeedle> needles,
  Set<StemLanguage> library,
) => Isolate.run(
  () => passagesInNoteOrWhiteboard(abs, needles, library: library),
);

/// The contains excerpt of each note at [paths], null where it has none,
/// on an isolate.
Future<List<String?>> _containsExcerpts(List<String> paths, String pattern) =>
    Isolate.run(() async {
      final find = containsFinder(pattern);
      return [
        for (final path in paths) await excerptInNoteOrWhiteboard(path, find),
      ];
    });

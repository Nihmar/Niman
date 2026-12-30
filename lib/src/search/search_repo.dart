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

import 'package:drift/drift.dart' show QueryRow;
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/core/run_apart.dart';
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
import 'package:niman/src/search/search_source.dart';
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

export 'package:niman/src/search/search_source.dart';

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
        if (compiled.match == null && query.sort != null) {
          return await _sorted(compiled, limit: limit, after: after);
        }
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
  Future<List<({String? value, int count})>> tally(
    SearchQuery query,
    String key, {
    int limit = 50,
  }) async {
    if (query.isEmpty) return const [];
    final rows = await _turn(null, const <QueryRow>[], () async {
      final compiled = await compileFor(_db, query, folders: _folders);
      return await runQueryStatement(_db, compiled.tally(key, limit: limit));
    });
    return [
      for (final row in rows)
        (value: row.read<String?>('value'), count: row.read<int>('c')),
    ];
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
  }) => order == SearchOrder.relevance && compiled.query.sort == null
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

  /// The next [limit] notes of [compiled], a query of filters with an order of
  /// its own, after [after]: those that have what it orders by, whose place in
  /// the list is their `order_key`, and then the others, whose is their path.
  Future<List<QueryRow>> _sorted(
    CompiledQuery compiled, {
    required int limit,
    required SearchHit? after,
  }) async {
    final place = after?.orderKey;
    final skip = place is int ? place : 0;
    final having = place is String
        ? const <QueryRow>[]
        : await runQueryStatement(
            _db,
            compiled.sorted(limit: limit, skip: skip),
          );
    final lacking = having.length == limit
        ? const <QueryRow>[]
        : await runQueryStatement(
            _db,
            compiled.sorted(
              limit: limit - having.length,
              lacking: true,
              path: place is String ? place : null,
            ),
          );
    return [
      for (final (at, row) in having.indexed)
        QueryRow({...row.data, 'order_key': skip + at + 1}, _db),
      for (final row in lacking)
        QueryRow({...row.data, 'order_key': row.data['path']}, _db),
    ];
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
) => runApart(() => passagesInNoteOrWhiteboard(abs, needles, library: library));

/// The contains excerpt of each note at [paths], null where it has none,
/// on an isolate.
Future<List<String?>> _containsExcerpts(List<String> paths, String pattern) =>
    runApart(() async {
      final find = containsFinder(pattern);
      return [
        for (final path in paths) await excerptInNoteOrWhiteboard(path, find),
      ];
    });

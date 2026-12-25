// What the search's filters cost on a large index (#1502): every combination
// of a short prefix, a tag, a folder, a field, a date and a link goes through
// an index the tables already have — no statement reads `notes` whole — and
// answers in the time the design allows.
//
// The index is built directly in SQL, as `index_scale_test.dart` does: a
// million-note library is hours of filesystem work, and what decides the
// cost is what SQLite does with a million rows. Default scale is a twentieth
// of the gate; `NIMAN_SCALE=1000000` is the gate itself.
//
// Same shape as the other benchmarks: the plans are printed and asserted on
// every run (a plan is not a timing), the timings are printed and held to a
// backstop three times as wide on any host, and the design's ceilings only
// on a run that asks for them — `NIMAN_PERF=1 flutter test
// test/perf/search_query_perf_test.dart`.
// ignore_for_file: avoid_print
@Timeout(Duration(minutes: 15))
library;

import 'dart:io';

import 'package:drift/drift.dart' show Variable;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/frontmatter/fields.dart';
import 'package:niman/src/search/query/query_compiler.dart';
import 'package:niman/src/search/query/query_note_source.dart';
import 'package:niman/src/search/query/query_parser.dart';
import 'package:niman/src/search/query/query_stems.dart';
import 'package:niman/src/search/query/search_order.dart';
import 'package:niman/src/search/search_repo.dart';
import 'package:niman/src/search/tokens/stem_language.dart';

/// Notes in the synthetic index; `NIMAN_SCALE=1000000` is the gate.
final int scale =
    int.tryParse(Platform.environment['NIMAN_SCALE'] ?? '') ?? 50000;

/// Whether this run holds the design's ceilings.
final bool _referenceHost = Platform.environment['NIMAN_PERF'] == '1';

/// The bar [ceiling] is held to, in milliseconds.
double _bar(double ceiling) => _referenceHost ? ceiling : ceiling * 3;

/// The queries the plans and timings are read for, with the design's
/// ceiling for each at a million notes, in milliseconds.
const List<(String, double)> _queries = [
  // A short prefix with a filter that cuts it down.
  ('modified:>2026-06 co', 1500),
  ('created:2026 co', 1500),
  ('#rare co', 1500),
  ('in:f0005 co', 1500),
  ('status:draft co', 1500),
  ('has:link co', 1500),
  ('linksto:[[n7]] co', 1500),
  // Words with a filter.
  ('#work alpha', 1500),
  ('#big context', 1500),
  ('in:f0005 context', 1500),
  ('zebra modified:>2026-06', 1500),
  ('zebra #big status:draft in:f0007', 1500),
  // Chinese, Japanese and Korean words, as the bigrams the index holds them
  // as (#1509): a third of the notes hold 天気予報, one in a thousand a
  // sentence with 今日は天気.
  ('天気', 1500),
  ('天気予報', 1500),
  ('今日は天気', 1500),
  ('報', 1500),
  ('天', 1500),
  ('天気 #big', 1500),
  ('天気 context', 1500),
  // Exclusions.
  ('-zebra co', 1500),
  ('-#big context', 1500),
  // An exclusion alone, asked of the word index note by note down the list.
  ('-word7', 1000),
  ('-zebra', 1000),
  ('-context', 1000),
  ('#work -context', 1000),
  // The one that is not a page: no note passes, so every note is read. The
  // word index is asked once for it, not note by note, which took 31 s at a
  // million notes and held the connection.
  ('-alpha', 2000),
  // Filters alone: a page of a list in path order.
  ('modified:>2026-11', 1000),
  ('created:2026-11', 1000),
  ('#rare', 1000),
  ('#work', 1000),
  ('#big', 1000),
  ('in:f0005', 1000),
  ('status:draft', 1000),
  ('type:note', 1000),
  ('has:link', 1000),
  ('has:task', 1000),
  ('linksto:[[n7]]', 1000),
  ('-#big', 1000),
  ('#work status:draft modified:>2026-06', 1000),
  ('#big OR #work', 1000),
  // A property by its number or its day (#1598): few, half and nearly all of
  // the notes, and in its order.
  ('count:>998', 1000),
  ('count:>500', 1000),
  ('count:>1', 1000),
  ('count:18..30 #big', 1000),
  ('when:<101', 1000),
  ('when:300-06..300-07', 1000),
  ('words:>4990', 1000),
  ('words:>10', 1000),
  ('type:note sort:when', 1000),
  ('type:note sort:-count', 1000),
  ('count:>500 sort:-words', 1000),
  ('context sort:when', 1500),
];

/// The index each filter is answered through, by the query that has it: the
/// plan has to name it.
const Map<String, String> _through = {
  'created:2026-11': 'notes_created',
  'in:f0005': 'notes_dir_path',
  '#rare': 'sqlite_autoindex_note_tags_1',
  'status:draft': 'fields_key_value',
  'count:>998': 'fields_key_worth',
  'when:<101': 'fields_key_worth',
  'words:>4990': 'notes_words',
  'type:note sort:when': 'fields_key_worth',
  'has:link': 'sqlite_autoindex_note_links_1',
  'has:task': 'notes_tasks',
  'linksto:[[n7]]': 'links_to',
  '#work alpha': 'sqlite_autoindex_note_tags_1',
  'zebra #big status:draft in:f0007': 'fields_key_value',
  'zebra modified:>2026-06': 'notes_fts',
  '-zebra': 'notes_fts',
  '#work -context': 'notes_fts',
};

/// The queries that ask for the forms of their words (#1508), by a library
/// whose language is Italian. In the synthetic index `sun` is in the even
/// notes and `moon` in the odd ones, and a third of the notes hold a form of
/// each (`suns`, `moons` are in the stem table); `casa` is in one note of
/// 20 000 and a fifth of the notes hold another form of it (`case`); `context`
/// is in 60 % of them. A word with its forms is asked of two tables, and each
/// word of a query has to be found in one of them: the worst is two words
/// whose exact notes do not meet and whose forms are in most of the library.
const List<(String, double)> _stemQueries = [
  // Few exact notes, a fifth of the library by form.
  ('case', 1500),
  ('casa', 1500),
  ('case #big', 1500),
  ('case in:f0005', 1500),
  // A word in most notes, one in a fifth by form.
  ('context case', 1500),
  ('zebra case', 1500),
  // Two words whose exact notes never meet, the forms of both in a third.
  ('sun moon', 1500),
  ('moon casa', 1500),
  ('sun OR moon case', 1500),
  // The word being typed.
  ('cas', 1500),
  ('sun moo', 1500),
];

/// The orders other than relevance (#1506).
const List<SearchOrder> _orders = [SearchOrder.modified, SearchOrder.name];

/// The keys the synthetic library has.
const Set<String> _keys = {'status', 'type', 'count', 'when'};

void main() {
  late IndexDatabase db;
  late SearchRepo search;
  late SearchRepo stemSearch;

  /// The index: [scale] notes, in folders of a thousand, each with words,
  /// dates, and — in known shares — a tag, a field and a link.
  Future<void> build() async {
    final clock = Stopwatch()..start();
    final folders = (scale / 1000).ceil();
    await db.customStatement(
      'WITH RECURSIVE n(i) AS (SELECT 1 UNION ALL SELECT i + 1 FROM n '
      'WHERE i < $folders) '
      'INSERT INTO notes (id, path, parent, name, name_key, is_dir, size, '
      'modified, created, title) '
      "SELECT i + $scale, 'f' || substr('0000' || (i - 1), -4), 0, "
      "'f' || substr('0000' || (i - 1), -4), "
      "'f' || substr('0000' || (i - 1), -4), 1, 0, 1577836800, 1577836800, "
      'NULL FROM n',
    );
    // Dates spread over seven years, from the id: the same for every run.
    const spread = '(i * 7919 % 220752000)';
    await db.customStatement(
      'WITH RECURSIVE n(i) AS (SELECT 1 UNION ALL SELECT i + 1 FROM n '
      'WHERE i < $scale) '
      'INSERT INTO notes (id, path, parent, name, name_key, is_dir, size, '
      'modified, created, title, words, open_tasks) '
      "SELECT i, 'f' || substr('0000' || (i / 1000), -4) || '/n' || i || '.md', "
      "0, 'n' || i || '.md', 'n' || i || '.md', 0, 100, "
      '1577836800 + $spread, 1577836800 + ($spread * 3 % 220752000), '
      "'Note ' || i, i * 7919 % 5000, "
      'CASE WHEN i % 50 = 0 THEN 2 ELSE 0 END FROM n',
    );
    await db.customStatement(
      'WITH RECURSIVE n(i) AS (SELECT 1 UNION ALL SELECT i + 1 FROM n '
      'WHERE i < $scale) '
      'INSERT INTO notes_fts (rowid, title, body) '
      "SELECT i, 'Note ' || i, "
      "CASE WHEN i % 5 < 3 THEN 'common context code ' ELSE '' END || "
      "CASE WHEN i % 100 = 0 THEN 'zebra ' ELSE '' END || "
      "CASE WHEN i % 2 = 0 THEN 'sun ' ELSE 'moon ' END || "
      "CASE WHEN i % 20000 = 0 THEN 'casa ' ELSE '' END || "
      "CASE WHEN i % 3 = 0 THEN '天気 気予 予報 報 ' ELSE '' END || "
      "CASE WHEN i % 1000 = 0 THEN '今日 日は は天 天気 気 ' ELSE '' END || "
      "'alpha beta word' || (i % 1000) FROM n",
    );
    // The forms: `cas` (the stem of `case`, `casa`) in a fifth of the notes,
    // `sun` and `moon` (of `suns`, `moons`) in a third.
    await db.customStatement(
      'WITH RECURSIVE n(i) AS (SELECT 1 UNION ALL SELECT i + 1 FROM n '
      'WHERE i < $scale) '
      'INSERT INTO stems_fts (rowid, title_stem, headings_stem, body_stem) '
      "SELECT i, '', '', "
      "CASE WHEN i % 5 = 0 THEN 'cas ' ELSE '' END || "
      "CASE WHEN i % 3 = 0 THEN 'sun moon' ELSE '' END FROM n "
      'WHERE i % 5 = 0 OR i % 3 = 0',
    );
    await db.customStatement(
      'INSERT INTO tags (name) VALUES (?1), (?2), (?3)',
      ['big', 'work', 'rare'],
    );
    await db.customStatement(
      'WITH RECURSIVE n(i) AS (SELECT 1 UNION ALL SELECT i + 1 FROM n '
      'WHERE i < $scale) '
      'INSERT INTO note_tags (tag, note_id, is_frontmatter) '
      "SELECT CASE WHEN i % 1000 = 7 THEN 'rare' WHEN i % 20 = 4 THEN 'work' "
      "ELSE 'big' END, i, 1 FROM n "
      'WHERE i % 2 = 0 OR i % 20 = 4 OR i % 1000 = 7',
    );
    await db.customStatement(
      'WITH RECURSIVE n(i) AS (SELECT 1 UNION ALL SELECT i + 1 FROM n '
      'WHERE i < $scale) '
      'INSERT INTO frontmatter_fields (note_id, key, value) '
      "SELECT i, 'status', CASE WHEN i % 10 = 0 THEN 'draft' ELSE 'done' END "
      'FROM n WHERE i % 2 = 1 OR i % 10 = 0 UNION ALL '
      "SELECT i, 'type', 'note' FROM n",
    );
    // A number and a day of a story in nine notes of ten.
    await db.customStatement(
      'WITH RECURSIVE n(i) AS (SELECT 1 UNION ALL SELECT i + 1 FROM n '
      'WHERE i < $scale) '
      'INSERT INTO frontmatter_fields (note_id, key, value, number) '
      "SELECT i, 'count', i * 7919 % 1000, i * 7919 % 1000 FROM n "
      'WHERE i % 10 <> 3',
    );
    await db.customStatement(
      'WITH RECURSIVE n(i) AS (SELECT 1 UNION ALL SELECT i + 1 FROM n '
      'WHERE i < $scale) '
      'INSERT INTO frontmatter_fields (note_id, key, value, day) '
      "SELECT i, 'when', (100 + i * 7919 % 400) || '-06-11', "
      '((100 + i * 7919 % 400) * 10000 + 611) * 1441 FROM n '
      'WHERE i % 10 <> 3',
    );
    await db.customStatement(
      'WITH RECURSIVE n(i) AS (SELECT 1 UNION ALL SELECT i + 1 FROM n '
      'WHERE i < $scale) '
      'INSERT INTO note_links (from_note, to_note, kind) '
      "SELECT i, (i * 31 % $scale) + 1, 'wiki' FROM n "
      'WHERE i % 5 = 0 AND (i * 31 % $scale) + 1 <> i',
    );
    await db.customStatement(
      'WITH RECURSIVE n(i) AS (SELECT 1 UNION ALL SELECT i + 1 FROM n '
      'WHERE i < $scale) '
      'INSERT OR IGNORE INTO note_links (from_note, to_note, kind) '
      "SELECT i, 7, 'wiki' FROM n WHERE i % 1000 = 0",
    );
    await db.customStatement(
      'WITH RECURSIVE n(i) AS (SELECT 1 UNION ALL SELECT i + 1 FROM n '
      'WHERE i < $scale) '
      'INSERT INTO note_stems (stem, note_id, source) '
      "SELECT 'n' || i, i, 'file' FROM n",
    );
    await db.customStatement('PRAGMA optimize');
    print('built $scale notes in ${clock.elapsedMilliseconds} ms');
  }

  setUpAll(() async {
    db = IndexDatabase(NativeDatabase.memory());
    search = SearchRepo(db, root: Directory.systemTemp.path);
    stemSearch = SearchRepo(
      db,
      root: Directory.systemTemp.path,
      stemLanguages: () => {StemLanguage.italian},
    );
    await build();
  });

  tearDownAll(() => db.close());

  /// The plan of every statement the query runs, as one list of lines.
  Future<List<String>> plansOf(String text) async {
    final compiled = await compileFor(db, parseQuery(text, fieldKeys: _keys));
    final statements = <QueryStatement>[
      if (compiled.match != null) ...[
        compiled.best(limit: 400, upTo: scale),
        ?compiled.near([1, 2, 3], upTo: scale),
        compiled.named(compiled.query.containsText, limit: 50),
        for (final order in _orders) compiled.ordered(order, limit: 200),
        if (compiled.endsInShortPrefix) compiled.edge(20000),
        compiled.paths(),
      ] else ...[
        compiled.listed(limit: 500),
        compiled.listed(
          limit: 500,
          after: (id: 3000, orderKey: 'f0003/n3000.md'),
        ),
        for (final order in _orders) compiled.listed(limit: 500, order: order),
        compiled.count(),
        if (compiled.query.sort != null) ...[
          compiled.sorted(limit: 500),
          compiled.sorted(limit: 500, lacking: true),
        ],
      ],
    ];
    return [
      for (final statement in statements)
        for (final row in await runQueryStatement(db, (
          sql: 'EXPLAIN QUERY PLAN ${statement.sql}',
          args: statement.args,
        )))
          row.read<String>('detail'),
    ];
  }

  test('no statement reads the whole of `notes`', () async {
    for (final (text, _) in _queries) {
      final plan = await plansOf(text);
      print('--- $text');
      for (final line in plan) {
        print('    $line');
      }
      // A walk of the table in id order, with no index, is the scan this
      // forbids; a scan of an index to read a path-ordered page is a walk
      // that stops at its limit, and so is a search of the full-text table.
      final scans = [
        for (final line in plan)
          if (RegExp(r'^SCAN notes( |$)').hasMatch(line) &&
              !line.contains('USING'))
            line,
      ];
      expect(scans, isEmpty, reason: '$text reads `notes` whole');
      if (_through[text] case final index?) {
        expect(
          plan.any((line) => line.contains(index)),
          isTrue,
          reason: '$text is not answered through $index',
        );
      }
    }
  });

  test('the queries answer in the time the design allows', () async {
    final slow = <String>[];
    for (final (text, ceiling) in _queries) {
      final query = parseQuery(text, fieldKeys: _keys);
      // A first run warms the page cache; the second is the one timed.
      await search.search(query, id: null);
      final clock = Stopwatch()..start();
      final hits = await search.search(query, id: null);
      final rankedMs = clock.elapsedMilliseconds;
      var countMs = 0;
      if (!query.hasWords) {
        clock
          ..reset()
          ..start();
        await search.count(query, id: null);
        countMs = clock.elapsedMilliseconds;
      }
      print(
        '${text.padRight(40)} ${hits.length.toString().padLeft(4)} hits '
        '${rankedMs.toString().padLeft(6)} ms'
        '${countMs > 0 ? '  count $countMs ms' : ''}',
      );
      if (rankedMs > _bar(ceiling)) slow.add('$text: $rankedMs ms');
      for (final order in _orders) {
        await search.search(query, id: null, order: order);
        clock
          ..reset()
          ..start();
        await search.search(query, id: null, order: order);
        final ms = clock.elapsedMilliseconds;
        print('    by ${order.name}: $ms ms');
        if (ms > _bar(ceiling)) slow.add('$text by ${order.name}: $ms ms');
      }
    }
    expect(slow, isEmpty);
  });

  test(
    'a `view` block is asked in the time the design allows (#1599)',
    () async {
      // What a block asks: a page of notes with their fields, or its counts.
      final slow = <String>[];
      final fields = FieldRepo(db);
      final clock = Stopwatch();
      void took(String text, double ceiling) {
        final ms = clock.elapsedMilliseconds;
        print('${text.padRight(48)} ${ms.toString().padLeft(6)} ms');
        if (ms > _bar(ceiling)) slow.add('$text: $ms ms');
      }

      for (final (text, limit) in const [
        ('type:note in:f0005 sort:when', 51),
        ('type:note sort:when', 501),
        ('status:draft sort:-count', 51),
      ]) {
        final query = parseQuery(text, fieldKeys: _keys);
        clock
          ..reset()
          ..start();
        final hits = await search.search(query, id: null, limit: limit);
        final rows = await fields.notesOf(
          [for (final hit in hits) hit.noteId],
          const {'when', 'status', 'count'},
        );
        took('$text, $limit rows', 1000);
        expect(rows, hasLength(hits.length));
        expect(rows.every((row) => row.fields.isNotEmpty), isTrue);
      }
      for (final text in const ['type:note in:f0005', 'type:note', '#big']) {
        final query = parseQuery(text, fieldKeys: _keys);
        clock
          ..reset()
          ..start();
        final counts = await search.tally(query, 'status');
        took('counts of $text by status', 3000);
        expect(counts, isNotEmpty);
      }
      expect(slow, isEmpty);
    },
  );

  test(
    'the forms of the words are asked through the full-text indexes',
    () async {
      for (final (text, _) in _stemQueries) {
        final compiled = await compileFor(
          db,
          parseQuery(text, fieldKeys: _keys),
          stems: QueryStems([StemLanguage.italian]),
        );
        final stemmed = compiled.stemmed;
        expect(stemmed, isNotNull, reason: '$text has no stems');
        final statements = [
          stemmed!.best(limit: 400, exclude: const [], cap: 20000),
          for (final order in _orders)
            compiled.stemmedOrdered(order, limit: 200),
        ];
        print('--- $text');
        for (final statement in statements) {
          final plan = [
            for (final row in await runQueryStatement(db, (
              sql: 'EXPLAIN QUERY PLAN ${statement.sql}',
              args: statement.args,
            )))
              row.read<String>('detail'),
          ];
          for (final line in plan) {
            print('    $line');
          }
          // Each table is asked once for its matches, and the notes are read
          // by their key: never a walk of `notes`, never a question per note.
          expect(
            plan.where(
              (line) =>
                  RegExp(r'^SCAN notes( |$)').hasMatch(line) &&
                  !line.contains('USING'),
            ),
            isEmpty,
            reason: '$text reads `notes` whole',
          );
          expect(
            plan.any((line) => line.contains('stems_fts')),
            isTrue,
            reason: '$text does not ask the stem table',
          );
        }
      }
    },
  );

  test('the forms of the words answer in the time the design allows', () async {
    final slow = <String>[];
    final clock = Stopwatch();
    for (final (text, ceiling) in _stemQueries) {
      final query = parseQuery(text, fieldKeys: _keys);
      for (final order in [SearchOrder.relevance, ..._orders]) {
        await stemSearch.search(query, id: null, order: order);
        clock
          ..reset()
          ..start();
        final hits = await stemSearch.search(query, id: null, order: order);
        final ms = clock.elapsedMilliseconds;
        print(
          '${text.padRight(24)} ${order.name.padRight(9)} '
          '${hits.length.toString().padLeft(4)} hits '
          '${ms.toString().padLeft(6)} ms',
        );
        if (ms > _bar(ceiling)) slow.add('$text by ${order.name}: $ms ms');
      }
    }
    expect(slow, isEmpty);
  });

  test('the keys and the folders are read through their indexes', () async {
    Future<List<String>> plan(String sql, List<Object?> args) async => [
      for (final row in await runQueryStatement(db, (
        sql: 'EXPLAIN QUERY PLAN $sql',
        args: args,
      )))
        row.read<String>('detail'),
    ];
    const keysSql =
        'WITH RECURSIVE k(key) AS (SELECT min(key) FROM frontmatter_fields '
        'UNION ALL SELECT (SELECT min(key) FROM frontmatter_fields '
        'WHERE key > k.key) FROM k WHERE k.key IS NOT NULL) '
        'SELECT key FROM k WHERE key IS NOT NULL';
    final keysPlan = await plan(keysSql, const []);
    print(keysPlan.join('\n'));
    expect(keysPlan.any((l) => l.contains('fields_key_value')), isTrue);
    expect(keysPlan.where((l) => l.startsWith('SCAN frontmatter')), isEmpty);
    final clock = Stopwatch()..start();
    expect(await search.fieldKeys(), _keys);
    print('field keys: ${clock.elapsedMilliseconds} ms');
    expect(clock.elapsedMilliseconds, lessThan(_bar(100)));

    const foldersSql =
        'SELECT path FROM notes WHERE is_dir = 1 '
        'AND path = ?1 COLLATE NOCASE';
    final foldersPlan = await plan(foldersSql, ['F0005']);
    print(foldersPlan.join('\n'));
    expect(foldersPlan.any((l) => l.contains('notes_dir_path')), isTrue);
    clock
      ..reset()
      ..start();
    final folders = await resolveFolders(db, parseQuery('in:F0005'));
    print('folders: ${clock.elapsedMilliseconds} ms');
    expect(folders, {
      'F0005': ['f0005'],
    });
    expect(clock.elapsedMilliseconds, lessThan(_bar(100)));
  });

  test('a hit of a words query is a note of the library', () async {
    final hits = await search.search(parseQuery('zebra #big'), id: null);
    expect(hits, isNotEmpty);
    final row = await db
        .customSelect(
          'SELECT count(*) AS c FROM notes WHERE path = ?1',
          variables: [Variable<String>(hits.first.path)],
        )
        .getSingle();
    expect(row.read<int>('c'), 1);
  });
}

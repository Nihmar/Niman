// T-M3-04 AC: word search ranks (bm25, title over body), its passages read
// from the notes; #tag search answers from tags/note_tags, never FTS;
// superseded queries are dropped by invocation id; MATCH vs contains.
import 'dart:io';

import 'package:drift/drift.dart'
    show ApplyInterceptor, QueryExecutor, QueryInterceptor, Variable;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/name_sort_key.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/search/passage_needle.dart';
import 'package:niman/src/search/query/query_parser.dart';
import 'package:niman/src/search/search_repo.dart';
import 'package:niman/src/search/tag_repo.dart';
import 'package:path/path.dart' as p;

void main() {
  late Directory root;
  late IndexDatabase db;
  late SearchRepo search;
  late TagRepo tags;

  Future<void> indexNote(String path, String title, String body) async {
    File(p.join(root.path, path)).writeAsStringSync(body);
    await db.customStatement(
      'INSERT INTO notes '
      '(path, parent, name, name_key, is_dir, size, modified, created, '
      'title) VALUES (?1, 0, ?2, ?5, 0, ?3, 0, 0, ?4)',
      [
        path,
        path.split('/').last,
        body.length,
        title,
        nameSortKey(path.split('/').last),
      ],
    );
    final row = await db
        .customSelect(
          'SELECT id FROM notes WHERE path = ?1',
          variables: [Variable<String>(path)],
        )
        .getSingle();
    await db.customStatement(
      'INSERT INTO notes_fts (rowid, title, body) VALUES (?1, ?2, ?3)',
      [row.read<int>('id'), title, body],
    );
  }

  setUp(() async {
    root = Directory.systemTemp.createTempSync('niman_search_');
    addTearDown(() => root.deleteSync(recursive: true));
    db = IndexDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    search = SearchRepo(db, root: root.path);
    tags = TagRepo(db);
    await indexNote('zebra.md', 'Zebra study', 'zebra facts in the text');
    await indexNote(
      'apple.md',
      'Apple',
      'zebra attacks the apple and '
          'the quick brown fox jumps over it',
    );
    await indexNote(
      'deep.md',
      'Deep note',
      'plain words only, and hello for the contains test',
    );
    await db.into(db.tags).insert(TagsCompanion.insert(name: 'work'));
    await db.into(db.tags).insert(TagsCompanion.insert(name: 'ideas'));
    for (final (note, tag) in [
      ('apple.md', 'work'),
      ('deep.md', 'work'),
      ('deep.md', 'ideas'),
    ]) {
      final row = await db
          .customSelect(
            'SELECT id FROM notes WHERE path = ?1',
            variables: [Variable<String>(note)],
          )
          .getSingle();
      await db
          .into(db.noteTags)
          .insert(
            NoteTagsCompanion.insert(
              tag: tag,
              noteId: row.read<int>('id'),
              isFrontmatter: true,
            ),
          );
    }
  });

  test('word search: ranked bm25 with title over body', () async {
    final id = search.begin();
    final hits = await search.search(parseQuery('zebra'), id: id);
    expect(hits, hasLength(2));
    // "Zebra study" hits the title (weight 10) — it must rank first.
    expect(hits.first.title, 'Zebra study');
    // The passage is read from the note when its row asks.
    expect(hits.first.snippet, isEmpty);
    final first = await search.passages(hits.first, prefixNeedlesOf('zebra'));
    expect(first?.best, '<mark>zebra</mark> facts in the text');
    expect(first?.count, 1);
    // A prefix marks the word it starts; the cut is marked where it is not
    // the note's edge.
    final prefix = await search.passages(hits.last, prefixNeedlesOf('zeb'));
    expect(prefix?.best, startsWith('<mark>zebra</mark> attacks the apple'));
    expect(prefix?.best, endsWith('…'));
  });

  test('the index keeps no copy of the text', () async {
    final rows = await db
        .customSelect('SELECT title, body FROM notes_fts')
        .get();
    expect(rows, hasLength(3));
    expect(rows.map((r) => r.read<String?>('body')), everyElement(isNull));
  });

  test('a passage matches a word by its start, accents folded', () async {
    await indexNote(
      'it.md',
      'It',
      'Un “Perché” detto piano, poi un altro perché ancora',
    );
    final hit = (await search.search(
      parseQuery('perche'),
      id: search.begin(),
    )).single;
    expect(hit.path, 'it.md');
    // Both `perché`, the first after an opening quote: a quote starts a word.
    final found = await search.passages(hit, prefixNeedlesOf('perche'));
    expect(found?.best, startsWith('Un “<mark>Perché</mark>” detto piano'));
    expect(found?.count, 2);
  });

  test('superseded queries return no results', () async {
    final early = search.begin();
    final late = search.begin();
    final hits = await search.search(parseQuery('zebra'), id: early);
    expect(hits, isEmpty);
    final current = await search.search(parseQuery('zebra'), id: late);
    expect(current, isNotEmpty);
  });

  // #1039: the connection takes one statement at a time, so a query sent
  // while another runs only waits. One superseded while it waits must not
  // reach SQLite when its turn comes.
  test('five queries in a row run only the last', () async {
    final log = _MatchLog();
    final counted = IndexDatabase(NativeDatabase.memory().interceptWith(log));
    addTearDown(counted.close);
    final repo = SearchRepo(counted, root: root.path);
    await counted.customStatement(
      'INSERT INTO notes '
      '(path, parent, name, name_key, is_dir, size, modified, created) '
      "VALUES ('a.md', 0, 'a.md', 'a.md', 0, 1, 0, 0)",
    );
    await counted.customStatement(
      'INSERT INTO notes_fts (rowid, title, body) '
      "VALUES (1, 'a', 'configuration')",
    );
    log.matches.clear();

    final answers = <Future<List<SearchHit>>>[];
    for (final text in ['co', 'con', 'conf', 'confi', 'configuration']) {
      answers.add(repo.search(parseQuery(text), id: repo.begin()));
    }
    final hits = await Future.wait(answers);

    expect(hits.take(4).expand((h) => h), isEmpty, reason: 'superseded');
    expect(hits.last.single.path, 'a.md');
    expect(log.matches, ['"configuration"*'], reason: 'only the last ran');
  });

  // The count of a list of filters waits in the same line: one superseded
  // there is never run, and one that is superseded while it runs answers
  // nothing.
  test('a superseded count is never run', () async {
    final log = _CountLog();
    final counted = IndexDatabase(NativeDatabase.memory().interceptWith(log));
    addTearDown(counted.close);
    final repo = SearchRepo(counted, root: root.path);
    await counted.customStatement(
      'INSERT INTO notes '
      '(path, parent, name, name_key, is_dir, size, modified, created) '
      "VALUES ('a.md', 0, 'a.md', 'a.md', 0, 1, 0, 0)",
    );
    log.counts = 0;

    final first = parseQuery('in:a');
    final answers = <Future<int?>>[
      for (var i = 0; i < 5; i++) repo.count(first, id: repo.begin()),
    ];
    final totals = await Future.wait(answers);

    expect(totals.take(4), everyElement(isNull), reason: 'superseded');
    expect(totals.last, 0);
    expect(log.counts, 1, reason: 'only the last ran');

    // Superseded while it ran: the answer is dropped.
    final id = repo.begin();
    final late = repo.count(first, id: id);
    repo.begin();
    expect(await late, isNull);
  });

  test('the word index keeps the short prefixes', () async {
    final row = await db
        .customSelect("SELECT sql FROM sqlite_master WHERE name = 'notes_fts'")
        .getSingle();
    expect(row.read<String>('sql'), contains("prefix = '2 3 4'"));
    // And a two-letter prefix finds the word.
    final id = search.begin();
    expect(await search.search(parseQuery('ze'), id: id), hasLength(2));
  });

  test('a full word is ranked over all its matches, past the cap', () async {
    final bounded = SearchRepo(db, root: root.path, rankedMatches: 2);
    await indexNote('p1.md', 'One', 'a project here');
    await indexNote('p2.md', 'Two', 'another project there');
    await indexNote('p3.md', 'Three', 'the project again');
    // The best hit — the word in the title — has the highest rowid.
    await indexNote('best.md', 'Project plan', 'about the project');

    var id = bounded.begin();
    final hits = await bounded.search(parseQuery('project'), id: id);
    expect(hits.first.path, 'best.md');
    expect(hits, hasLength(4));

    // A short prefix of the same word is the case that is bounded.
    id = bounded.begin();
    final short = await bounded.search(parseQuery('pro'), id: id);
    expect(short, hasLength(2));
  });

  test('a broad query is ranked over a bounded set of matches', () async {
    final bounded = SearchRepo(db, root: root.path, rankedMatches: 2);
    // `zebra` is in two notes, the cap is two: both are ranked, as ever.
    var id = bounded.begin();
    expect(await bounded.search(parseQuery('zebra'), id: id), hasLength(2));
    // `the` is in four: the cap leaves the rest unranked.
    await indexNote('the-third.md', 'The third', 'the third note');
    id = bounded.begin();
    final broad = await bounded.search(parseQuery('the'), id: id);
    expect(broad, hasLength(2));
    // The unbounded repo keeps all of them.
    id = search.begin();
    expect(await search.search(parseQuery('the'), id: id), hasLength(4));
  });

  test('a query token that never appears returns nothing', () async {
    final id = search.begin();
    final hits = await search.search(parseQuery('missingword'), id: id);
    expect(hits, isEmpty);
  });

  test(
    'MATCH word mode does not find intra-word substrings (unlike LIKE)',
    () async {
      // 'ell' is inside 'hello' but is never a term; a LIKE %ell% would hit.
      final id = search.begin();
      final hits = await search.search(parseQuery('ell'), id: id);
      expect(hits, isEmpty);
      // A real word behaves: 'plain' finds the deep note.
      final hits2 = await search.search(parseQuery('plain'), id: id);
      expect(hits2.map((h) => h.path), ['deep.md']);
    },
  );

  test('punctuation in the query is literal, not FTS syntax', () async {
    final id = search.begin();
    // 'zebra (attacks)' — the parens are quoted; the terms still match.
    final hits = await search.search(parseQuery('zebra (attacks)'), id: id);
    expect(hits, isNotEmpty);
    expect(hits.map((h) => h.path), contains('apple.md'));
  });

  test('tag counts: distinct notes per tag, most used first', () async {
    final counts = await tags.tagCounts();
    expect(counts.map((c) => '${c.name}:${c.count}').toList(), [
      'work:2',
      'ideas:1',
    ]);
  });

  test('#tag search: tag mode, notes in path order, never FTS', () async {
    final notes = await tags.notesWithTag('work');
    expect(notes.map((n) => n.path).toList(), ['apple.md', 'deep.md']);
  });

  // #1038: the scan reports as it goes and ends when told to.
  group('the contains scan as a stream', () {
    setUp(() async {
      // Enough notes for several steps of four batches of 200 each.
      for (var i = 0; i < 2000; i++) {
        final name = 'n${i.toString().padLeft(4, '0')}.md';
        final body = switch (i) {
          10 || 450 || 850 || 1900 => 'a quokka here',
          _ => 'nothing',
        };
        await indexNote(name, name, body);
      }
    });

    test('progress comes first, then hits in path order, then done', () async {
      final id = search.begin();
      final events = await search
          .searchContainsStream('quokka', id: id)
          .toList();

      expect(events.first.scanned, 0);
      expect(events.first.hits, isEmpty);
      expect(events.first.total, 2003, reason: 'every note counts');
      expect(events.length, greaterThan(2), reason: 'more than one step');
      expect(events.last.done, isTrue);
      expect(events.last.scanned, 2003);
      expect(events.last.hits.map((h) => h.path), [
        'n0010.md',
        'n0450.md',
        'n0850.md',
        'n1900.md',
      ]);
      // The hits only grow, and a step shows them before the scan ends.
      for (var i = 1; i < events.length; i++) {
        expect(
          events[i].hits.length,
          greaterThanOrEqualTo(events[i - 1].hits.length),
        );
      }
      expect(events.any((e) => !e.done && e.hits.isNotEmpty), isTrue);
    });

    test('begin() stops the scan within one step', () async {
      final id = search.begin();
      final seen = <ContainsProgress>[];
      await for (final event in search.searchContainsStream('quokka', id: id)) {
        seen.add(event);
        // Stop, as the button does, after the first step has landed.
        if (seen.length == 2) search.begin();
      }
      expect(seen, hasLength(2), reason: 'nothing after the stop');
      expect(seen.last.scanned, lessThan(2003));
    });
  });

  group('contains mode (searchContains)', () {
    test('finds intra-word substrings, unlike MATCH; path order', () async {
      final id = search.begin();
      // 'ell' is inside 'hello' but never a term: contains finds it,
      // word mode does not.
      final hits = await search.searchContains('ell', id: id);
      expect(hits.map((h) => h.path).toList(), ['deep.md']);
      // Same input in word mode: nothing (ell is not a term).
      final words = await search.search(parseQuery('ell'), id: id);
      expect(words, isEmpty);
    });

    test('case-insensitive, with the match marked in the excerpt', () async {
      final id = search.begin();
      final hits = await search.searchContains('ATTACK', id: id);
      expect(hits, hasLength(1));
      final hit = hits.single;
      expect(hit.path, 'apple.md');
      expect(hit.snippet, contains('<mark>attack</mark>'));
      expect(hit.snippet, endsWith('…'));
    });

    test('accents are folded, as the word search folds them', () async {
      await indexNote('acc.md', 'Acc', 'la città è grande');
      final hits = await search.searchContains('CITTA', id: search.begin());
      expect(hits.single.snippet, 'la <mark>città</mark> è grande');
    });

    test('a match past the first slice of a long note is found', () async {
      final long = '${'x ' * 200000}needle here';
      await indexNote('long.md', 'Long', long);
      final hits = await search.searchContains('needle', id: search.begin());
      expect(hits.single.path, 'long.md');
      expect(hits.single.snippet, endsWith('<mark>needle</mark> here'));
      expect(hits.single.snippet, startsWith('…'));
    });

    test('wildcards in the pattern are literal', () async {
      final id = search.begin();
      expect(await search.searchContains('%', id: id), isEmpty);
      expect(await search.searchContains('_', id: id), isEmpty);
      // A real underscore never matches as a wildcard either.
      final real = await search.searchContains('quick', id: id);
      expect(real.map((h) => h.path), contains('apple.md'));
    });

    test('empty pattern returns nothing; superseded result dropped', () async {
      final early = search.begin();
      final late = search.begin();
      expect(await search.searchContains('', id: late), isEmpty);
      expect(await search.searchContains('zebra', id: early), isEmpty);
      expect(await search.searchContains('zebra', id: late), isNotEmpty);
    });
  });
}

/// The FTS MATCH expressions the database was asked for, in order.
final class _MatchLog extends QueryInterceptor {
  final matches = <String>[];

  @override
  Future<List<Map<String, Object?>>> runSelect(
    QueryExecutor executor,
    String statement,
    List<Object?> args,
  ) {
    if (statement.contains('notes_fts MATCH')) {
      final first = args.first;
      if (first is String && !matches.contains(first)) matches.add(first);
    }
    return executor.runSelect(statement, args);
  }
}

/// Counts the `count(*)` statements the database is asked.
final class _CountLog extends QueryInterceptor {
  int counts = 0;

  @override
  Future<List<Map<String, Object?>>> runSelect(
    QueryExecutor executor,
    String statement,
    List<Object?> args,
  ) {
    if (statement.contains('count(*)')) counts++;
    return executor.runSelect(statement, args);
  }
}

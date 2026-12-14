// The prototype of the search rework's vocabulary engines (#1503, #1504):
// `fts5vocab` works on the contentless `notes_fts` as the app creates it —
// through a connection of its own, with no new table in the index file —
// and follows the index's rewrites and deletions.
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/search/vocab/inline_vocabulary.dart';
import 'package:niman/src/search/vocab/isolate_vocabulary.dart';
import 'package:niman/src/search/vocab/vocabulary_cancelled.dart';
import 'package:niman/src/search/vocab/vocabulary_requests.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite;

import 'vocab_fixture_support.dart';

/// `term:docs/occurrences` of every term the connection's vocabulary lists.
List<String> _terms(sqlite.Database db) {
  ensureVocabulary(db);
  return [
    for (final row in db.select(
      'SELECT term, doc, cnt FROM $vocabularyTable ORDER BY term',
    ))
      '${row['term']}:${row['doc']}/${row['cnt']}',
  ];
}

void main() {
  late VocabFixture lib;

  setUp(() async {
    lib = await VocabFixture.open();
    addTearDown(lib.close);
  });

  test(
    'it lists the terms of the title and the text, counted by note',
    () async {
      await lib.addNote('a.md', 'Hello world, hello', title: 'Greeting');
      await lib.addNote('b.md', 'Hello there', title: 'Other');
      final read = lib.openRead();
      addTearDown(read.close);

      expect(_terms(read), [
        'greeting:1/1',
        'hello:2/3',
        'other:1/1',
        'there:1/1',
        'world:1/1',
      ]);
    },
  );

  test('it folds as the index does, and lists no prefix of a term', () async {
    await lib.addNote('a.md', 'Résumé of the NAÏVE café');
    final read = lib.openRead();
    addTearDown(read.close);

    // `prefix = '2 3 4'` keeps lists for `re`, `res`, `resu`: not terms.
    expect(_terms(read), [
      'a:1/1',
      'cafe:1/1',
      'naive:1/1',
      'of:1/1',
      'resume:1/1',
      'the:1/1',
    ]);
  });

  test('a note rewritten or deleted takes its terms off the counts', () async {
    await lib.addNote('a.md', 'alpha beta', title: 'A');
    await lib.addNote('b.md', 'alpha gamma', title: 'B');
    final read = lib.openRead();
    addTearDown(read.close);
    expect(_terms(read), contains('alpha:2/2'));

    await lib.rewriteNote('b.md', 'delta');
    expect(_terms(read), [
      'a:1/1',
      'alpha:1/1',
      'b:1/1',
      'beta:1/1',
      'delta:1/1',
    ]);

    await lib.deleteNote('a.md');
    expect(_terms(read), ['b:1/1', 'delta:1/1']);

    await lib.deleteNote('b.md');
    expect(_terms(read), isEmpty);
  });

  test('a term range reads only the terms in it', () async {
    await lib.addNote('a.md', 'apple apricot banana berry cherry');
    final read = lib.openRead();
    addTearDown(read.close);
    ensureVocabulary(read);

    final rows = read.select(
      'SELECT term FROM $vocabularyTable '
      "WHERE term >= 'b' AND term <= 'b${String.fromCharCode(0x10FFFF)}'",
    );
    expect([for (final row in rows) row['term']], ['banana', 'berry']);
    final plan = read
        .select(
          'EXPLAIN QUERY PLAN SELECT term FROM $vocabularyTable '
          "WHERE term >= 'b' AND term <= 'c'",
        )
        .map((row) => row['detail'])
        .join(' ');
    // The virtual table is handed the bounds (an index number, not a bare
    // scan): see docs/design/search/vocabulary.md.
    expect(plan, matches(RegExp(r'VIRTUAL TABLE INDEX \d+')));
    expect(plan, isNot(contains('INDEX 0')));
  });

  test(
    'the vocabulary table lives on the connection, not in the file',
    () async {
      await lib.addNote('a.md', 'alpha');
      final before = lib.db
          .customSelect('SELECT count(*) AS n FROM sqlite_master')
          .getSingle();
      final tables = (await before).read<int>('n');
      final read = lib.openRead();
      ensureVocabulary(read);
      ensureVocabulary(read);
      read.close();

      final after = await lib.db
          .customSelect('SELECT count(*) AS n FROM sqlite_master')
          .getSingle();
      expect(after.read<int>('n'), tables);
      final main = await lib.db
          .customSelect(
            "SELECT name FROM sqlite_master WHERE name LIKE '%vocab%'",
          )
          .get();
      expect(main, isEmpty);
    },
  );

  test('an isolate of its own answers, the index open for writing', () async {
    await lib.addNote('a.md', 'hello bello cellula');
    final runner = IsolateVocabulary(lib.indexFile.path);

    final job = runner.start(const TermsRequest('ell', TermMatch.contains, 10));
    expect(await job.result, ['bello', 'cellula', 'hello']);

    // A note written after the first question is there for the next one.
    await lib.addNote('b.md', 'jello');
    final again = runner.start(
      const TermsRequest('ell', TermMatch.contains, 10),
    );
    expect(await again.result, ['bello', 'cellula', 'hello', 'jello']);
  });

  test('a cancelled job fails at once, and its walk stops by itself', () async {
    await lib.addNote('a.md', 'hello');
    final job = IsolateVocabulary(
      lib.indexFile.path,
    ).start(const TermsRequest('ell', TermMatch.contains, 10))..cancel();

    await expectLater(job.result, throwsA(isA<VocabularyCancelled>()));

    // The same on the calling isolate: the walk stops between two slices.
    final read = lib.openRead();
    addTearDown(read.close);
    final inline = InlineVocabulary(
      read,
    ).start(const TermsRequest('ell', TermMatch.contains, 10))..cancel();
    await expectLater(inline.result, throwsA(isA<VocabularyCancelled>()));
  });

  test('a cancel inside one big slice stops the walk early', () async {
    // 20000 terms in one slice, every one a match: the walk is a cursor,
    // and looks for a cancellation every cancelCheckRows rows.
    await lib.addNote(
      'a.md',
      [for (var i = 0; i < 20000; i++) 'w${i.toRadixString(36)}x'].join(' '),
    );
    final read = lib.openRead();
    addTearDown(read.close);
    var looks = 0;

    const request = TermsRequest(
      'x',
      TermMatch.contains,
      100000,
      slices: [('w', 'x')],
    );
    final walk = request.run(read, () => ++looks >= 3);

    await expectLater(walk, throwsA(isA<VocabularyCancelled>()));
    // The walk's own look at the start, then two stretches of rows: not the
    // five a walk of all 20000 rows makes.
    expect(looks, 3);
    var all = 0;
    final whole = await request.run(read, () => ++all < 0);
    expect(whole, hasLength(20000));
    expect(all, greaterThan(looks));
  });

  test('the slices cover every term once, whatever its script', () async {
    const terms = [
      'a',
      'ab',
      'a1',
      'za',
      'zzza',
      'z9a',
      '0a',
      '9a',
      'ea',
      'eba',
      '1a2',
      'e',
      '日本語a',
      '한국어a',
      'приветa',
      '𝐚a',
      'ελλάδα',
      'ça',
      'Ωa',
    ];
    await lib.addNote('a.md', terms.join(' '));
    final read = lib.openRead();
    addTearDown(read.close);

    final sliced = await const TermsRequest(
      'a',
      TermMatch.contains,
      1000,
    ).run(read, () => false);
    final whole = await const TermsRequest(
      'a',
      TermMatch.contains,
      1000,
      slices: [('', '\u{10FFFF}')],
    ).run(read, () => false);

    expect(sliced, whole);
    // The two terms of CJK characters are cut into bigrams now (#1509), and
    // `a` is what is left of each: the other scripts keep their words.
    expect(sliced.length, greaterThan(12));
  });

  test('an index with no word table answers an error, not a hang', () async {
    final db = sqlite.sqlite3.openInMemory();
    addTearDown(db.close);

    final job = InlineVocabulary(db)
        .start(const TermsRequest('ell', TermMatch.contains, 10));
    await expectLater(job.result, throwsA(anything));
  });
}

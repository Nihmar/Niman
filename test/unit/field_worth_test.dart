// #1598: what a property is worth, and the notes a comparison finds and an
// order lists.
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/db/dao.dart';
import 'package:niman/src/db/index_content_store.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/frontmatter/field_worth.dart';
import 'package:niman/src/search/query/query_parser.dart';
import 'package:niman/src/search/search_repo.dart';

void main() {
  test('days grow with the calendar, whatever their year', () {
    final days = [
      '-12-03-01',
      '-1-12-30',
      '1-01-01',
      '312-08-17',
      '312-08-17 00:00',
      '312-08-17 14:30',
      '312-08-18',
      '2026-11-03',
    ].map(fieldDay).toList();
    expect(days, everyElement(isNotNull));
    expect([...days]..sort((a, b) => a!.compareTo(b!)), days);
    expect(fieldDay('soon'), isNull);
    expect(fieldNumber('312-08-17'), isNull);
    expect(fieldNumber(' 1200 '), 1200);
    expect(fieldNumber('NaN'), isNull);
  });

  test('a range is a comparison or two ends', () {
    expect(parseFieldRange('>1000')!.number, (
      from: 1000,
      to: null,
      withFrom: false,
      withTo: true,
    ));
    expect(parseFieldRange('>1000')!.day!.from, dayWorth(1001));
    expect(parseFieldRange('<312-08')!.number, isNull);
    expect(parseFieldRange('<312-08')!.day!.until, dayWorth(312, 8));
    expect(parseFieldRange('<=312-08')!.day!.until, dayWorth(312, 9));
    expect(parseFieldRange('18..30')!.number!.to, 30);
    expect(parseFieldRange('..30')!.number!.from, isNull);
    for (final text in [
      'draft',
      '18',
      '..',
      '>soon',
      '1..soon',
      '1...',
      '-3',
    ]) {
      expect(parseFieldRange(text), isNull, reason: text);
    }
  });

  group('in a library', () {
    late SearchRepo search;

    setUp(() async {
      final db = IndexDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      search = SearchRepo(db, root: Directory.systemTemp.path);
      final store = IndexContentStore(db, NoteDao(db));
      final notes = <(String, int, Map<String, List<String>>)>[
        (
          'Fog',
          900,
          {
            'when': ['312-08-17'],
            'age': ['9'],
          },
        ),
        (
          'Lamp',
          1200,
          {
            'when': ['312-08-17 21:00'],
            'age': ['30'],
          },
        ),
        (
          'Return',
          1500,
          {
            'when': ['-4-01-02'],
            'age': ['about 20'],
          },
        ),
        (
          'Salt',
          40,
          {
            'when': ['312-09-01'],
            'age': ['18', '7.5'],
          },
        ),
        (
          'Aside',
          2000,
          {
            'who': ['nobody'],
          },
        ),
      ];
      for (final (at, (name, words, fields)) in notes.indexed) {
        await db.customStatement(
          'INSERT INTO notes (id, path, parent, name, name_key, is_dir, size, '
          'modified, created, words) '
          'VALUES (?1, ?2, 0, ?2, ?2, 0, 1, 0, 0, ?3)',
          [at + 1, '$name.md', words],
        );
        await db.customStatement(
          "INSERT INTO notes_fts (rowid, title, body) VALUES (?1, ?2, 'tide')",
          [at + 1, name],
        );
        await store.writeFields(
          at + 1,
          fields: fields,
          date: null,
          pinned: false,
        );
      }
    });

    Future<List<String>> found(String text, {int limit = 200}) async {
      final query = parseQuery(text, fieldKeys: {'when', 'age', 'who'});
      final hits = await search.search(query, id: null, limit: limit);
      return [for (final hit in hits) hit.title];
    }

    test('numbers and days are compared; other text is not', () async {
      expect(await found('age:>=18'), ['Lamp', 'Salt']);
      expect(await found('age:18..29'), ['Salt']);
      expect(await found('age:<8'), ['Salt']);
      expect(await found('when:<1'), ['Return']);
      expect(await found('when:312-08'), isEmpty);
      expect(await found('when:=312-08'), ['Fog', 'Lamp']);
      expect(await found('when:>312-08-17'), ['Salt']);
      expect(await found('words:>1000'), ['Aside', 'Lamp', 'Return']);
      expect(await found('words:>1000 -age:>=18'), ['Aside', 'Return']);
      expect(await found('age:>"18"'), isEmpty);
    });

    test('the order asked for, those without it last, page by page', () async {
      const byDay = ['Return', 'Fog', 'Lamp', 'Salt', 'Aside'];
      expect(await found('-zebra sort:when'), byDay);
      expect(await found('-zebra sort:-when'), [
        ...byDay.take(4).toList().reversed,
        'Aside',
      ]);
      expect(await found('tide sort:when'), byDay);
      expect(await found('tide sort:-words'), [
        'Aside',
        'Return',
        'Lamp',
        'Fog',
        'Salt',
      ]);
      expect((await found('-zebra sort:-words')).first, 'Aside');
      final query = parseQuery('-zebra sort:when', fieldKeys: {'when'});
      final read = <SearchHit>[];
      while (read.length < byDay.length) {
        final page = await search.search(
          query,
          id: null,
          limit: 2,
          after: read.lastOrNull,
        );
        expect(page, isNotEmpty);
        read.addAll(page);
      }
      expect([for (final hit in read) hit.title], byDay);
      // A word like any other, for a key no note has.
      expect(parseQuery('sort:nothing').sort, isNull);
    });
  });

  test('modified: takes two ends too', () {
    final filter = parseQuery('modified:2026-01..2026-03').filters.single;
    expect(filter.from, DateTime(2026));
    expect(filter.until, DateTime(2026, 4));
    expect(parseQuery('modified:..2026-13').filters, isEmpty);
  });
}

// The order of the word search's results (#1506): a small library whose
// expected orders are written down, so a change of weight that makes the
// ranking worse fails here.
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/name_sort_key.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/search/query/note_rank.dart';
import 'package:niman/src/search/query/query_compiler.dart';
import 'package:niman/src/search/query/query_note_source.dart';
import 'package:niman/src/search/query/query_parser.dart';
import 'package:niman/src/search/query/search_order.dart';
import 'package:niman/src/search/search_repo.dart';

final DateTime _now = DateTime(2026, 12);

void main() {
  late IndexDatabase db;
  late SearchRepo search;

  /// Adds a note as the indexer does, modified [daysAgo] days before now.
  Future<int> note(
    String name,
    String body, {
    String? title,
    List<String> aliases = const [],
    int daysAgo = 900,
    String folder = '',
  }) async {
    final id = await db
        .into(db.notes)
        .insert(
          NotesCompanion.insert(
            path: '$folder$name.md',
            parent: 0,
            name: '$name.md',
            nameKey: nameSortKey('$name.md'),
            isDir: false,
            size: body.length,
            modified: _now.subtract(Duration(days: daysAgo)),
            created: _now,
            title: Value(title),
          ),
        );
    await db.customStatement(
      'INSERT INTO notes_fts (rowid, title, body) VALUES (?, ?, ?)',
      [id, title ?? name, body],
    );
    if (title != null) {
      await db
          .into(db.frontmatterFields)
          .insert(
            FrontmatterFieldsCompanion.insert(
              noteId: id,
              key: 'title',
              value: title,
            ),
          );
    }
    for (final (stem, source) in [
      (name, 'file'),
      for (final alias in aliases) (alias, 'alias'),
    ]) {
      await db
          .into(db.noteStems)
          .insert(
            NoteStemsCompanion.insert(
              stem: stem.toLowerCase(),
              noteId: id,
              source: source,
            ),
          );
    }
    return id;
  }

  Future<void> link(int from, int to) => db
      .into(db.noteLinks)
      .insert(
        NoteLinksCompanion.insert(fromNote: from, toNote: to, kind: 'md'),
      );

  Future<List<String>> found(
    String text, {
    SearchOrder order = SearchOrder.relevance,
    int limit = 200,
  }) async => [
    for (final hit in await search.search(
      parseQuery(text),
      id: null,
      order: order,
      limit: limit,
    ))
      hit.path,
  ];

  setUp(() {
    db = IndexDatabase(NativeDatabase.memory());
    search = SearchRepo(db, root: '.', now: () => _now);
  });

  tearDown(() => db.close());

  group('an exact name goes first', () {
    test(
      'a title, over a title that says more and a body full of it',
      () async {
        await note(
          'a',
          'budget budget budget budget',
          title: 'Budget budget 25',
        );
        await note('b', 'budget ' * 40);
        await note('c', 'nothing here', title: 'Budget');
        expect((await found('budget')).first, 'c.md');
      },
    );

    test('a file name, case, accents and dashes aside', () async {
      await note('Caffè-del-mattino', 'x');
      await note('b', 'caffe del mattino ' * 20, title: 'Caffe del mattino 2');
      expect((await found('caffe del mattino')).first, 'Caffè-del-mattino.md');
    });

    test('an alias, though its text does not hold the word', () async {
      await note('b', 'jd ' * 20);
      await note('John Doe', 'a friend', aliases: ['JD']);
      expect((await found('jd')).first, 'John Doe.md');
    });

    test('not when a filter or an exclusion leaves it out', () async {
      await note('Budget', 'draft', folder: 'old/');
      await note('b', 'budget');
      expect(await found('budget in:new'), isEmpty);
      expect(await found('budget -draft'), ['b.md']);
    });

    test('past the cut of a short prefix', () async {
      search = SearchRepo(db, root: '.', rankedMatches: 2, now: () => _now);
      for (var i = 0; i < 6; i++) {
        await note('n$i', 'code $i');
      }
      await note('Co', 'x');
      expect((await found('co')).first, 'Co.md');
    });

    test('alternatives are no name', () async {
      await note('a', 'x', aliases: ['red OR blue']);
      await note('b', 'red');
      expect(await found('red OR blue'), ['b.md']);
    });
  });

  group('small signals settle near ties', () {
    test('the note modified lately', () async {
      await note('old', 'garden plan');
      await note('new', 'garden plan', daysAgo: 2);
      expect(await found('garden'), ['new.md', 'old.md']);
    });

    test('the note many others link to', () async {
      await note('lone', 'garden plan');
      final hub = await note('hub', 'garden plan');
      for (var i = 0; i < 10; i++) {
        await link(await note('from$i', 'x'), hub);
      }
      expect(await found('garden'), ['hub.md', 'lone.md']);
    });

    test('the note with the words close together', () async {
      final filler = 'filler ' * 30;
      await note('apart', 'garden $filler plan');
      await note('close', 'garden plan $filler');
      expect(await found('garden plan'), ['close.md', 'apart.md']);
      // The last word as it grows, too.
      expect(await found('garden pla'), ['close.md', 'apart.md']);
    });

    test('never a passing mention over a title', () async {
      final filler = 'filler ' * 60;
      await note('about', filler, title: 'The garden plan for spring');
      final hub = await note('hub', 'garden plan $filler', daysAgo: 0);
      for (var i = 0; i < 80; i++) {
        await link(await note('from$i', 'x'), hub);
      }
      expect(await found('garden plan'), ['about.md', 'hub.md']);
    });
  });

  test('a limit keeps the best', () async {
    for (var i = 0; i < 10; i++) {
      await note('n$i', 'garden ${'filler ' * i}');
    }
    await note('z', 'garden', title: 'Garden');
    final hits = await found('garden', limit: 3);
    expect(hits, hasLength(3));
    expect(hits.first, 'z.md');
  });

  test('a list by name is read off its index, not sorted', () async {
    final statement = compileQuery(parseQuery('-#big')).listed(
      limit: 500,
      order: SearchOrder.name,
      after: (id: 3, orderKey: 'b'),
    );
    Future<String> plan() async => [
      for (final row in await runQueryStatement(db, (
        sql: 'EXPLAIN QUERY PLAN ${statement.sql}',
        args: statement.args,
      )))
        row.read<String>('detail'),
    ].join('\n');
    expect(await plan(), contains('notes_name'));
    expect(await plan(), isNot(contains('TEMP B-TREE')));
    // A file from before the index answers without it, and gets it.
    await db.customStatement('DROP INDEX notes_name');
    expect(await plan(), isNot(contains('notes_name')));
    await db.ensureNameIndex();
    expect(await plan(), contains('notes_name'));
  });

  group('orders', () {
    setUp(() async {
      await note('b10', 'garden garden', daysAgo: 1);
      await note('a', 'garden', daysAgo: 3);
      await note('b9', 'garden', daysAgo: 2);
    });

    test('words by date and by name', () async {
      expect(await found('garden', order: SearchOrder.modified), [
        'b10.md',
        'b9.md',
        'a.md',
      ]);
      expect(await found('garden', order: SearchOrder.name), [
        'a.md',
        'b9.md',
        'b10.md',
      ]);
    });

    test('filters a page at a time, though a note moves between', () async {
      for (final (order, names) in [
        (SearchOrder.relevance, ['a.md', 'b10.md', 'b9.md']),
        (SearchOrder.modified, ['b10.md', 'b9.md', 'a.md']),
        (SearchOrder.name, ['a.md', 'b9.md', 'b10.md']),
      ]) {
        final query = parseQuery('-zebra');
        final paths = <String>[];
        SearchHit? last;
        for (var page = 0; page < 3; page++) {
          final hits = await search.search(
            query,
            id: null,
            limit: 1,
            order: order,
            after: last,
          );
          last = hits.single;
          paths.add(last.path);
          // Edited since its page was read: it goes to the top of the list
          // by date, and the next page still starts after where it was.
          await db.customStatement(
            'UPDATE notes SET modified = modified + 8640000 WHERE id = ?',
            [last.noteId],
          );
        }
        expect(paths, names, reason: order.name);
        await db.customStatement(
          'UPDATE notes SET modified = modified - 8640000',
        );
      }
    });
  });

  test('relevance: the signals add up to less than another half and more', () {
    NoteRank rank({bool near = false, int links = 0, int days = 9999}) =>
        NoteRank(
          id: 1,
          score: 2,
          near: near,
          links: links,
          modified: _now.subtract(Duration(days: days)),
        );
    expect(rank().relevance(_now), closeTo(2, 1e-6));
    expect(
      rank(near: true, links: 5000, days: -3).relevance(_now),
      closeTo(2 * (1 + nearWeight + recentWeight + linkWeight), 1e-9),
    );
    expect(rank(days: 30).relevance(_now), closeTo(2 + recentWeight, 1e-9));
  });
}

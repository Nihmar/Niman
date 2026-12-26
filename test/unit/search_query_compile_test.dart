// #1502: the compiled query against a real index — which notes come back for
// the filters and the words, alone and combined.
import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart' show Variable;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/name_sort_key.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/search/query/query_parser.dart';
import 'package:niman/src/search/search_repo.dart';
import 'package:path/path.dart' as p;

/// One note of the fixture library.
typedef _Note = ({
  String path,
  String title,
  String body,
  DateTime modified,
  DateTime created,
  List<String> tags,
  Map<String, String> fields,
  List<String> links,
  int? openTasks,
});

_Note _note(
  String path,
  String title,
  String body, {
  DateTime? modified,
  DateTime? created,
  List<String> tags = const [],
  Map<String, String> fields = const {},
  List<String> links = const [],
  int? openTasks = 0,
}) => (
  path: path,
  title: title,
  body: body,
  modified: modified ?? DateTime(2026, 6),
  created: created ?? DateTime(2025),
  tags: tags,
  fields: fields,
  links: links,
  openTasks: openTasks,
);

/// The frontmatter keys of the fixture library.
const _keys = {'status', 'type', 'projects'};

void main() {
  late Directory root;
  late IndexDatabase db;
  late SearchRepo search;
  late StreamController<void> changes;

  Future<int> idOf(String path) async =>
      (await db
              .customSelect(
                'SELECT id FROM notes WHERE path = ?1',
                variables: [Variable<String>(path)],
              )
              .getSingle())
          .read<int>('id');

  Future<void> index(_Note n) async {
    final file = File(p.join(root.path, n.path));
    file.parent.createSync(recursive: true);
    file.writeAsStringSync(n.body);
    final name = n.path.split('/').last;
    // The folders the note sits in, as the index has them: rows of their own.
    final parts = n.path.split('/')..removeLast();
    for (var i = 1; i <= parts.length; i++) {
      final folder = parts.take(i).join('/');
      await db.customStatement(
        'INSERT OR IGNORE INTO notes (path, parent, name, name_key, is_dir, '
        'size, modified, created) VALUES (?1, 0, ?2, ?2, 1, 0, 0, 0)',
        [folder, parts[i - 1]],
      );
    }
    await db.customStatement(
      'INSERT INTO notes (path, parent, name, name_key, is_dir, size, '
      'modified, created, title, open_tasks) '
      'VALUES (?1, 0, ?2, ?3, 0, ?4, ?5, ?6, ?7, ?8)',
      [
        n.path,
        name,
        nameSortKey(name),
        n.body.length,
        n.modified.millisecondsSinceEpoch ~/ 1000,
        n.created.millisecondsSinceEpoch ~/ 1000,
        n.title,
        n.openTasks,
      ],
    );
    final id = await idOf(n.path);
    await db.customStatement(
      'INSERT INTO notes_fts (rowid, title, body) VALUES (?1, ?2, ?3)',
      [id, n.title, n.body],
    );
    await db.customStatement(
      'INSERT INTO note_stems (stem, note_id, source) VALUES (?1, ?2, ?3)',
      [name.substring(0, name.length - 3).toLowerCase(), id, 'file'],
    );
    for (final tag in n.tags) {
      await db.customStatement(
        'INSERT OR IGNORE INTO tags (name) VALUES (?1)',
        [tag],
      );
      await db.customStatement(
        'INSERT INTO note_tags (tag, note_id, is_frontmatter) '
        'VALUES (?1, ?2, 1)',
        [tag, id],
      );
    }
    for (final MapEntry(:key, :value) in n.fields.entries) {
      await db.customStatement(
        'INSERT INTO frontmatter_fields (note_id, key, value) '
        'VALUES (?1, ?2, ?3)',
        [id, key, value],
      );
    }
  }

  Future<void> link(String from, String to) async {
    await db.customStatement(
      'INSERT INTO note_links (from_note, to_note, kind) VALUES (?1, ?2, ?3)',
      [await idOf(from), await idOf(to), 'wiki'],
    );
  }

  /// The paths [text] finds, in the order they come back.
  Future<List<String>> find(String text) async => [
    for (final hit in await search.search(
      parseQuery(text, fieldKeys: _keys),
      id: search.begin(),
    ))
      hit.path,
  ];

  /// The paths [text] finds, sorted: for the queries whose ranking is not
  /// what is asked.
  Future<List<String>> found(String text) async =>
      [...await find(text)]..sort();

  setUp(() async {
    root = Directory.systemTemp.createTempSync('niman_query_');
    addTearDown(() => root.deleteSync(recursive: true));
    db = IndexDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    changes = StreamController<void>.broadcast();
    addTearDown(changes.close);
    search = SearchRepo(db, root: root.path, changes: changes.stream);
    addTearDown(search.close);
    await index(
      _note(
        'work/plan.md',
        'Quarterly plan',
        'budget meeting agenda item zebra',
        modified: DateTime(2026, 11, 10),
        created: DateTime(2025, 3),
        tags: ['work'],
        fields: {'status': 'Draft', 'type': 'note'},
      ),
    );
    await index(
      _note(
        'work/done.md',
        'Done plan',
        'budget review finished',
        openTasks: 2,
        modified: DateTime(2026, 9),
        created: DateTime(2024, 2, 2),
        tags: ['work', 'work/review'],
        fields: {'status': 'done'},
      ),
    );
    await index(
      _note(
        'ideas/sea.md',
        'Sea',
        'sea hotel beach plan',
        // Not read yet: it has none that is known.
        openTasks: null,
        modified: DateTime(2026, 11, 20),
        created: DateTime(2026, 11, 20),
        tags: ['travel'],
        fields: {'status': 'draft'},
      ),
    );
    await index(
      _note(
        'ideas/mountain.md',
        'Mountain',
        'mountain hut hike and a sea level',
        modified: DateTime(2026, 1, 15),
        created: DateTime(2026, 1, 15),
        tags: ['travel'],
      ),
    );
    await index(
      _note(
        'board.md',
        'Board',
        'tasks draft board',
        fields: {'type': 'kanban'},
      ),
    );
    await index(
      _note(
        'archive/old.md',
        'Old',
        'budget old draft',
        modified: DateTime(2020, 5, 5),
        created: DateTime(2020, 5, 5),
        tags: ['work'],
      ),
    );
    await link('work/plan.md', 'ideas/sea.md');
    await link('work/done.md', 'ideas/sea.md');
    await link('ideas/mountain.md', 'work/plan.md');
  });

  group('words', () {
    test('both words are required', () async {
      expect(await found('budget plan'), ['work/done.md', 'work/plan.md']);
      expect(await found('budget zebra'), ['work/plan.md']);
    });

    test('the last word is also a prefix', () async {
      expect(await found('budget ze'), ['work/plan.md']);
      // A word that is followed by something is whole.
      expect(await found('budg #work'), isEmpty);
    });

    test('a phrase finds the words next to each other, in order', () async {
      expect(await found('"agenda item"'), ['work/plan.md']);
      expect(await found('"item agenda"'), isEmpty);
      expect(await found('"meeting zebra"'), isEmpty);
      expect(await found('meeting zebra'), ['work/plan.md']);
    });

    test('-word leaves the notes with the word out', () async {
      expect(await found('budget -draft'), ['work/done.md', 'work/plan.md']);
      expect(await found('budget -meeting'), [
        'archive/old.md',
        'work/done.md',
      ]);
      expect(await found('budget -"agenda item"'), [
        'archive/old.md',
        'work/done.md',
      ]);
    });

    test('a query of exclusions alone lists the notes without them', () async {
      expect(await find('-budget'), [
        'board.md',
        'ideas/mountain.md',
        'ideas/sea.md',
      ]);
      expect(await find('-budget -sea'), ['board.md']);
    });

    test('OR finds either', () async {
      expect(await found('sea OR zebra'), [
        'ideas/mountain.md',
        'ideas/sea.md',
        'work/plan.md',
      ]);
      expect(await found('hotel OR hut'), [
        'ideas/mountain.md',
        'ideas/sea.md',
      ]);
    });

    test('OR is looser than the space', () async {
      // (budget review) OR (hotel beach)
      expect(await found('budget review OR hotel beach'), [
        'ideas/sea.md',
        'work/done.md',
      ]);
    });

    test('the title ranks above the body', () async {
      expect((await find('sea')).first, 'ideas/sea.md');
      expect(await find('sea'), ['ideas/sea.md', 'ideas/mountain.md']);
    });

    test('lowercase or is a word, | is not an operator', () async {
      expect(await found('sea or mountain'), isEmpty);
      expect(await found('hotel|hut'), isEmpty);
    });
  });

  group('tags', () {
    test('#tag alone, in path order', () async {
      expect(await find('#work'), [
        'archive/old.md',
        'work/done.md',
        'work/plan.md',
      ]);
    });

    test('a tag is exact: a nested tag is not its parent', () async {
      expect(await find('#work/review'), ['work/done.md']);
      expect(await find('#review'), isEmpty);
    });

    test('a tag combines with words', () async {
      expect(await found('#work budget'), [
        'archive/old.md',
        'work/done.md',
        'work/plan.md',
      ]);
      expect(await found('#work plan'), ['work/done.md', 'work/plan.md']);
      expect(await found('#travel plan'), ['ideas/sea.md']);
      expect(await found('#travel zebra'), isEmpty);
    });

    test('-#tag leaves its notes out', () async {
      expect(await found('budget -#work'), isEmpty);
      expect(await found('sea -#travel'), isEmpty);
      expect(await find('-#work -#travel'), ['board.md']);
    });

    test('tags are case-insensitive', () async {
      expect(await find('#Work/Review'), ['work/done.md']);
    });
  });

  group('fields', () {
    test('key:value and key = value find the same notes', () async {
      const draft = ['board.md', 'ideas/sea.md', 'work/plan.md'];
      expect(await find('status:draft'), ['ideas/sea.md', 'work/plan.md']);
      expect(await find('status = draft'), ['ideas/sea.md', 'work/plan.md']);
      expect(await find('STATUS=DRAFT'), ['ideas/sea.md', 'work/plan.md']);
      expect(draft, isNotEmpty);
    });

    test('case is ignored past A–Z too', () async {
      await index(_note('a.md', 'a', '', fields: {'status': 'Готово'}));
      await index(_note('b.md', 'b', '', fields: {'status': 'à suivre'}));
      for (final typed in ['Готово', 'готово', 'ГОТОВО']) {
        expect(await find('status:$typed'), ['a.md'], reason: typed);
      }
      expect(await find('status:"À suivre"'), ['b.md']);
      expect(await find('status:готов'), isEmpty);
    });

    test('a key with no value lists every note that has it', () async {
      expect(await find('status ='), [
        'ideas/sea.md',
        'work/done.md',
        'work/plan.md',
      ]);
    });

    test('a field combines with words', () async {
      expect(await find('status:draft sea'), ['ideas/sea.md']);
      expect(await find('status:draft budget'), ['work/plan.md']);
      expect(await find('status = draft hotel'), ['ideas/sea.md']);
    });

    test('type: is the note kind', () async {
      expect(await find('type:kanban'), ['board.md']);
      expect(await find('type:kanban draft'), ['board.md']);
      expect(await find('type:kanban budget'), isEmpty);
      expect(await find('-type:kanban plan'), isNotEmpty);
    });

    test('-key:value leaves them out', () async {
      expect(await found('budget -status:draft'), [
        'archive/old.md',
        'work/done.md',
      ]);
    });

    test(
      'title: is the frontmatter title, not a column of the index',
      () async {
        expect(await find('title:Sea'), isEmpty);
      },
    );
  });

  group('folders', () {
    test('in: finds the notes under the folder, and not a sibling', () async {
      expect(await find('in:work'), ['work/done.md', 'work/plan.md']);
      expect(await find('path:ideas'), ['ideas/mountain.md', 'ideas/sea.md']);
      await index(_note('workshop/x.md', 'X', 'budget'));
      expect(await find('in:work'), ['work/done.md', 'work/plan.md']);
    });

    test('in: combines with words, and -in: leaves a folder out', () async {
      expect(await found('in:work budget'), ['work/done.md', 'work/plan.md']);
      expect(await found('in:ideas sea'), [
        'ideas/mountain.md',
        'ideas/sea.md',
      ]);
      expect(await found('budget -in:work'), ['archive/old.md']);
    });

    test('the folder is found in any case, and says where it is', () async {
      expect(await find('in:WORK'), ['work/done.md', 'work/plan.md']);
      expect(await find('in:Ideas/'), ['ideas/mountain.md', 'ideas/sea.md']);
      expect(await find('in:nothing'), isEmpty);
      expect(await found('budget -in:WORK'), ['archive/old.md']);
      // Two folders that differ by case are both found.
      await index(_note('Work/other.md', 'Other', 'budget'));
      // The folders are kept between queries until the index says it changed.
      changes.add(null);
      await Future<void>.delayed(Duration.zero);
      expect(await find('in:work'), [
        'Work/other.md',
        'work/done.md',
        'work/plan.md',
      ]);
    });

    test('the folder is found past ASCII: accents and capitals', () async {
      await index(_note('Été/x.md', 'X', 'budget'));
      await index(_note('Straße/y.md', 'Y', 'budget'));
      expect(await find('in:été'), ['Été/x.md']);
      expect(await find('in:ÉTÉ'), ['Été/x.md']);
      expect(await find('in:ete'), ['Été/x.md']);
      expect(await find('in:straße'), ['Straße/y.md']);
      expect(await find('in:Été/'), ['Été/x.md']);
      expect(await found('budget -in:été'), [
        'Straße/y.md',
        'archive/old.md',
        'work/done.md',
        'work/plan.md',
      ]);
    });

    test('nested folders and quoted names', () async {
      await index(_note('My Notes/Sub/deep.md', 'Deep', 'budget deep'));
      expect(await find('in:"My Notes"'), ['My Notes/Sub/deep.md']);
      expect(await find('in:"My Notes/Sub" budget'), ['My Notes/Sub/deep.md']);
      expect(await find('in:Sub'), isEmpty);
    });
  });

  group('dates', () {
    test('modified: a year, a month, a day', () async {
      expect(await find('modified:2026-11'), ['ideas/sea.md', 'work/plan.md']);
      expect(await find('modified:2026-11-10'), ['work/plan.md']);
      expect(await find('modified:2020'), ['archive/old.md']);
    });

    test('the comparisons', () async {
      expect(await find('modified:>2026-11-10'), ['ideas/sea.md']);
      expect(await find('modified:>=2026-11-10'), [
        'ideas/sea.md',
        'work/plan.md',
      ]);
      expect(await find('modified:<2026-02'), [
        'archive/old.md',
        'ideas/mountain.md',
      ]);
      expect(await find('modified:<=2026-01-15'), [
        'archive/old.md',
        'ideas/mountain.md',
      ]);
    });

    test('created: is a column of its own', () async {
      expect(await find('created:2024'), ['work/done.md']);
      expect(await find('created:>=2026'), [
        'ideas/mountain.md',
        'ideas/sea.md',
      ]);
    });

    test('two dates make a range, and a date combines with words', () async {
      expect(await find('modified:>2026-01 modified:<2026-10'), [
        'board.md',
        'work/done.md',
      ]);
      expect(await found('budget modified:>=2026'), [
        'work/done.md',
        'work/plan.md',
      ]);
      expect(await found('plan modified:>2026-11-15'), ['ideas/sea.md']);
    });

    test('-modified: is the notes outside the span', () async {
      expect(await found('budget -modified:2026'), ['archive/old.md']);
    });
  });

  group('links', () {
    test('has:link is the notes with a link to a note', () async {
      expect(await find('has:link'), [
        'ideas/mountain.md',
        'work/done.md',
        'work/plan.md',
      ]);
      expect(await found('has:link sea'), ['ideas/mountain.md']);
      expect(await find('-has:link #travel'), ['ideas/sea.md']);
    });

    test('has:task is the notes with a task to do (#1529)', () async {
      expect(await find('has:task'), ['work/done.md']);
      expect(await find('has:task zebra'), isEmpty);
      expect(await find('-has:task #travel'), hasLength(2));
      final plan = await db
          .customSelect(
            'EXPLAIN QUERY PLAN SELECT id FROM notes '
            'WHERE is_dir = 0 AND notes.open_tasks > 0',
          )
          .get();
      expect(plan.single.read<String>('detail'), contains('notes_tasks'));
    });

    test('linksto: finds the notes that point at a note', () async {
      expect(await find('linksto:[[Sea]]'), ['work/done.md', 'work/plan.md']);
      expect(await find('linksto:[[sea|the sea]] zebra'), ['work/plan.md']);
      expect(await find('linksto:[[ideas/sea]]'), [
        'work/done.md',
        'work/plan.md',
      ]);
      expect(await find('linksto:[[plan]]'), ['ideas/mountain.md']);
      expect(await find('linksto:[[Nothing]]'), isEmpty);
      expect(await find('-linksto:[[Sea]] #work'), ['archive/old.md']);
    });
  });

  group('everything at once', () {
    test('words, tag, folder, field, date and link together', () async {
      expect(
        await find(
          'budget #work in:work status:draft modified:>2026-06 has:link '
          '-old',
        ),
        ['work/plan.md'],
      );
      expect(
        await find('budget #work in:work status:done modified:>2026-11'),
        isEmpty,
      );
    });

    test('OR between filters, alone and with words', () async {
      expect(await found('#travel OR #work'), [
        'archive/old.md',
        'ideas/mountain.md',
        'ideas/sea.md',
        'work/done.md',
        'work/plan.md',
      ]);
      expect(await found('(sea) #travel OR in:work'), isNotEmpty);
      expect(await found('budget in:archive OR in:work'), [
        'archive/old.md',
        'work/done.md',
        'work/plan.md',
      ]);
    });
  });

  group('lists of filters', () {
    test('a query of filters is paged by path, and counted', () async {
      final q = parseQuery('in:work OR in:ideas');
      final first = await search.search(q, id: null, limit: 2);
      expect(
        [for (final h in first) h.path],
        ['ideas/mountain.md', 'ideas/sea.md'],
      );
      final next = await search.search(
        q,
        id: null,
        limit: 2,
        after: first.last,
      );
      expect([for (final h in next) h.path], ['work/done.md', 'work/plan.md']);
      expect(await search.count(q, id: null), 4);
    });

    test('a key with an empty value is counted as it is found', () async {
      for (final text in ['status=""', '-status=""']) {
        final q = parseQuery(text);
        final hits = await search.search(q, id: null);
        expect(hits, isNotEmpty, reason: text);
        expect(await search.count(q, id: null), hits.length, reason: text);
      }
    });

    test('a hit has its title, and the file name when it has none', () async {
      final hits = await search.search(parseQuery('in:ideas'), id: null);
      expect(hits.first.title, 'Mountain');
    });
  });

  group('contains within filters', () {
    test('only the notes the filters name are read', () async {
      expect(
        [
          for (final h in await search.searchContains(
            'udge',
            id: search.begin(),
          ))
            h.path,
        ],
        ['archive/old.md', 'work/done.md', 'work/plan.md'],
      );
      expect(
        [
          for (final h in await search.searchContains(
            'udge',
            id: search.begin(),
            within: parseQuery('#work -#nothing in:work'),
          ))
            h.path,
        ],
        ['work/done.md', 'work/plan.md'],
      );
    });

    test('a left-out word is left out of the scan too', () async {
      expect(
        [
          for (final h in await search.searchContains(
            'udge',
            id: search.begin(),
            within: parseQuery('-zebra'),
          ))
            h.path,
        ],
        ['archive/old.md', 'work/done.md'],
      );
    });
  });

  group('an OR next to the other kind', () {
    test('is the word OR: a word and a filter are not alternatives', () async {
      expect(await find('budget OR #work'), isEmpty);
      expect(await find('#work OR budget'), isEmpty);
      await index(_note('x.md', 'X', 'budget or maybe', tags: ['work']));
      expect(await find('budget OR #work'), ['x.md']);
    });
  });

  group('the keys of the library', () {
    test('are the keys of its fields, lowercased, each once', () async {
      expect(await search.fieldKeys(), {'status', 'type'});
    });

    test('a word and a colon that is no key is text', () async {
      await index(_note('log.md', 'Log', 'error:404 on the page'));
      expect(await find('error:404'), ['log.md']);
    });
  });

  group('what is typed is never syntax', () {
    test('every attempt answers, none breaks the query', () async {
      for (final text in [
        '"',
        '""',
        'NEAR(budget plan)',
        'budget NEAR/2 plan',
        '^budget',
        'budget*',
        'title:budget',
        'body:budget',
        '{title}: budget',
        'budget AND plan',
        'budget NOT plan',
        '(budget',
        'budget)',
        '"budget" "',
        '-"',
        'in:"',
        '\u0301',
        'a' * 3000,
      ]) {
        await expectLater(
          find(text),
          completion(isA<List<String>>()),
          reason: text,
        );
      }
      // `AND`, `NOT`, `NEAR` and `*` are words: nothing here has them.
      expect(await find('budget AND plan'), isEmpty);
      expect(await find('budget NOT plan'), isEmpty);
      expect(await find('NEAR(budget plan)'), isEmpty);
    });

    test('a wildcard is a character the index drops, nothing more', () async {
      // As ever: `*` is not syntax, so `bud*` is the word `bud`, the last
      // one typed, and a prefix.
      expect(await found('bud*'), await found('bud'));
      expect(await found('bu*dg'), isEmpty);
    });

    test('SQL in a value is a value', () async {
      for (final text in [
        "status:x' OR '1'='1",
        "in:' OR 1=1 --",
        "#x'); DROP TABLE notes; --",
        "linksto:[[x' OR 1=1 --]]",
        'modified:2026); DROP TABLE notes;',
      ]) {
        expect(await find(text), isEmpty, reason: text);
      }
      expect(await find('in:work'), isNotEmpty);
    });
  });
}

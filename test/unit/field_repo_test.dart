// T-M4-02/03: the frontmatter fields index — what the pinned section and
// the `key = value` filter read — and the index file's upgrade rule.
import 'dart:io';

import 'package:drift/drift.dart'
    show
        ApplyInterceptor,
        QueryExecutor,
        QueryInterceptor,
        Value,
        Variable,
        driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/name_sort_key.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/db/indexer.dart';
import 'package:niman/src/frontmatter/fields.dart';
import 'package:path/path.dart' as p;

void main() {
  // The upgrade test opens the same file twice on purpose.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late Directory root;
  late IndexDatabase db;
  late Indexer indexer;
  late FieldRepo repo;

  setUp(() async {
    root = await Directory.current.createTemp('niman_fields_');
    db = IndexDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    indexer = Indexer(db);
    repo = FieldRepo(db);
  });

  tearDown(() async {
    await root.delete(recursive: true);
  });

  void write(String name, String content) {
    File(p.join(root.path, name)).writeAsStringSync(content);
  }

  test('typedNotes gives the notes of some kinds with their properties, '
      'under a folder alone', () async {
    Directory(p.join(root.path, 'Book')).createSync();
    Directory(p.join(root.path, 'Book2')).createSync();
    write(
      p.join('Book', 'One.md'),
      '---\ntype: Scene\ncharacters: ["[[Zoe]]", "[[Ann]]"]\n---\ntwo words',
    );
    write(p.join('Book', 'Two.md'), '---\ntype: kanban\n---\n');
    write(p.join('Book2', 'Three.md'), '---\ntype: scene\n---\n');
    write('Plain.md', 'none');
    await indexer.fullScan(root.path);

    final inBook = await repo.typedNotes({'scene', 'place'}, folder: 'Book');
    expect(inBook.single.path, 'Book/One.md');
    expect(inBook.single.type, 'scene');
    expect(inBook.single.name, 'One');
    expect(inBook.single.row.words, 2);
    // As they are written, not in the order of the index's key.
    expect(inBook.single.fields['characters'], ['[[Zoe]]', '[[Ann]]']);
    expect(
      [
        for (final note in await repo.typedNotes({'scene'})) note.path,
      ],
      ['Book/One.md', 'Book2/Three.md'],
    );
  });

  test('filesUnder gives the files of a folder by their extension', () async {
    Directory(p.join(root.path, 'Book', 'Boards')).createSync(recursive: true);
    Directory(p.join(root.path, 'Book2')).createSync();
    write(p.join('Book', 'Boards', 'Plot.CANVAS'), '{}');
    write(p.join('Book', 'One.canvas'), '{}');
    write(p.join('Book', 'One.md'), 'canvas');
    write(p.join('Book2', 'Other.canvas'), '{}');
    await indexer.fullScan(root.path);

    expect(
      (await repo.filesUnder('Book', '.canvas')).map((note) => note.path),
      ['Book/Boards/Plot.CANVAS', 'Book/One.canvas'],
    );
  });

  group('pinnedNotes', () {
    test('lists the pinned notes in path order, folders excluded', () async {
      write('b.md', '---\npinned: true\n---\nb');
      write('a.md', '---\npinned: true\n---\na');
      write('c.md', '---\npinned: false\n---\nc');
      write('d.md', 'no frontmatter');
      Directory(p.join(root.path, 'folder')).createSync();
      await indexer.fullScan(root.path);

      expect((await repo.pinnedNotes()).map((n) => n.path), ['a.md', 'b.md']);
    });

    test('reads the notes_pinned index, not the whole table (#1065)', () async {
      for (var i = 0; i < 200; i++) {
        write('n$i.md', i == 7 ? '---\npinned: true\n---\nx' : 'plain $i');
      }
      await indexer.fullScan(root.path);

      final generated = repo.pinnedQuery().constructQuery();
      final plan = await db
          .customSelect(
            'EXPLAIN QUERY PLAN ${generated.sql}',
            variables: generated.introducedVariables,
          )
          .get();
      final detail = plan.map((r) => r.read<String>('detail')).join('\n');

      // A walk of the partial index is the pinned rows alone, in path order.
      expect(detail, contains('USING INDEX notes_pinned'));
      expect(detail, isNot(contains('notes_dir_path')));
      expect(detail, isNot(contains('TEMP B-TREE')));
    });

    test('a file from before the index builds it when asked (#1065)', () async {
      Future<bool> hasIndex() async =>
          (await db
                  .customSelect(
                    "SELECT 1 FROM sqlite_master WHERE name = 'notes_pinned'",
                  )
                  .get())
              .isNotEmpty;
      expect(await hasIndex(), isTrue, reason: 'a new file has it');
      await db.customStatement('DROP INDEX notes_pinned');
      expect(await hasIndex(), isFalse);

      await db.ensurePinnedIndex();

      expect(await hasIndex(), isTrue);
    });

    test('unpinning a note drops it from the list', () async {
      write('a.md', '---\npinned: true\n---\na');
      await indexer.fullScan(root.path);
      expect(await repo.pinnedNotes(), hasLength(1));

      write('a.md', '---\npinned: false\n---\na');
      await indexer.applyEvents(root.path, [p.join(root.path, 'a.md')]);

      expect(await repo.pinnedNotes(), isEmpty);
    });
  });

  group('notesWithField', () {
    setUp(() async {
      write('draft.md', '---\nstatus: Draft\nprojects: [alpha, beta]\n---\nx');
      write('done.md', '---\nstatus: done\n---\nx');
      write('other.md', '---\nprojects: [beta]\n---\nx');
      write('plain.md', 'nothing here');
      await indexer.fullScan(root.path);
    });

    test('filters by an invented key, case-insensitively', () async {
      expect(
        (await repo.notesWithField('status', 'draft')).map((n) => n.path),
        ['draft.md'],
      );
      expect(
        (await repo.notesWithField('STATUS', 'DRAFT')).map((n) => n.path),
        ['draft.md'],
      );
    });

    test('a list value matches any of its items', () async {
      expect(
        (await repo.notesWithField('projects', 'beta')).map((n) => n.path),
        ['draft.md', 'other.md'],
      );
      expect(
        (await repo.notesWithField('projects', 'alpha')).map((n) => n.path),
        ['draft.md'],
      );
    });

    test('an empty value asks for every note declaring the key', () async {
      expect((await repo.notesWithField('status', '')).map((n) => n.path), [
        'done.md',
        'draft.md',
      ]);
    });

    test('an unknown key or value matches nothing', () async {
      expect(await repo.notesWithField('nope', 'x'), isEmpty);
      expect(await repo.notesWithField('status', 'archived'), isEmpty);
    });
  });

  // #1037: a filter on a key most notes carry is a list nobody scrolls and
  // a million rows in memory. It reads a page at a time, past a path, and
  // the real count is a read of the index.
  group('a long list', () {
    setUp(() async {
      String path(int i) => 'n${i.toString().padLeft(4, '0')}.md';
      await db.batch((batch) {
        batch
          ..insertAll(db.notes, [
            for (var i = 0; i < 1200; i++)
              NotesCompanion.insert(
                id: Value(i + 1),
                path: path(i),
                parent: 0,
                name: path(i),
                nameKey: nameSortKey(path(i)),
                isDir: false,
                size: 1,
                modified: DateTime(2026),
                created: DateTime(2026),
              ),
          ])
          ..insertAll(db.frontmatterFields, [
            for (var i = 0; i < 1200; i++) ...[
              // Written in two cases: one value to the filter.
              FrontmatterFieldsCompanion.insert(
                noteId: i + 1,
                key: 'status',
                value: i.isEven ? 'Draft' : 'draft',
              ),
              FrontmatterFieldsCompanion.insert(
                noteId: i + 1,
                key: 'tags',
                value: 'x',
              ),
              FrontmatterFieldsCompanion.insert(
                noteId: i + 1,
                key: 'tags',
                value: 'y',
              ),
            ],
          ]);
      });
    });

    test('pages by path with a cursor, and counts them all', () async {
      final first = await repo.notesWithField('status', 'DRAFT', limit: 500);
      expect(first, hasLength(500));
      expect(first.first.path, 'n0000.md');
      final second = await repo.notesWithField(
        'status',
        'draft',
        limit: 500,
        after: first.last.path,
      );
      expect(second.first.path, 'n0500.md');
      final third = await repo.notesWithField(
        'status',
        'draft',
        limit: 500,
        after: second.last.path,
      );
      expect(third, hasLength(200));
      expect(third.last.path, 'n1199.md');

      expect(await repo.countWithField('status', 'draft'), 1200);
      expect(await repo.countWithField('status', ''), 1200);
      // A key with two values per note still counts its notes once.
      expect(await repo.countWithField('tags', ''), 1200);
      expect(await repo.countWithField('tags', 'y'), 1200);
      expect(await repo.countWithField('status', 'nope'), 0);
    });

    test('the filter is a seek on the key and the value', () async {
      final log = _SelectLog();
      final logged = IndexDatabase(NativeDatabase.memory().interceptWith(log));
      addTearDown(logged.close);
      final fields = FieldRepo(logged);
      await fields.notesWithField('status', 'draft', limit: 10);
      await fields.countWithField('status', 'draft');

      final lookups = [
        for (final s in log.statements)
          if (s.sql.contains('frontmatter_fields')) s,
      ];
      expect(lookups, hasLength(2));
      for (final lookup in lookups) {
        final plan = await logged
            .customSelect(
              'EXPLAIN QUERY PLAN ${lookup.sql}',
              variables: [
                for (final a in lookup.args)
                  if (a is int) Variable<int>(a) else Variable<String>('$a'),
              ],
            )
            .get();
        final detail = plan.map((r) => r.read<String>('detail')).join(' | ');
        expect(detail, contains('fields_key_value (key=? AND value=?)'));
        expect(detail, isNot(contains('SCAN frontmatter_fields')));
      }
    });
  });

  group('fieldKeys', () {
    test('counts the notes per key, most used first', () async {
      write('a.md', '---\nstatus: draft\nweight: 1\n---\nx');
      write('b.md', '---\nstatus: done\n---\nx');
      await indexer.fullScan(root.path);

      final keys = await repo.fieldKeys();
      expect(keys.map((k) => k.key), ['status', 'weight']);
      expect(keys.first.count, 2);
      expect(keys.last.count, 1);
    });
  });

  group('the index file upgrade', () {
    test('an older index is wiped and rebuilt, not migrated', () async {
      final file = File(p.join(root.path, 'index.db'));
      write('a.md', '---\nstatus: draft\n---\nx');

      final first = IndexDatabase(NativeDatabase(file));
      await Indexer(first).fullScan(root.path);
      expect(
        await FieldRepo(first).notesWithField('status', 'draft'),
        hasLength(1),
      );
      // Back-date the file so the next open takes the upgrade path.
      await first.customStatement('PRAGMA user_version = 1');
      await first.close();

      final second = IndexDatabase(NativeDatabase(file));
      addTearDown(second.close);
      // The rows are gone; the shape is current and usable.
      expect(await second.select(second.notes).get(), isEmpty);
      expect(await FieldRepo(second).fieldKeys(), isEmpty);

      // And one scan puts everything back.
      await Indexer(second).fullScan(root.path);
      expect(
        (await FieldRepo(second).notesWithField('status', 'draft')).single.path,
        'a.md',
      );
    });
  });
}

/// The SELECTs a database ran, with their arguments.
final class _SelectLog extends QueryInterceptor {
  final statements = <({String sql, List<Object?> args})>[];

  @override
  Future<List<Map<String, Object?>>> runSelect(
    QueryExecutor executor,
    String statement,
    List<Object?> args,
  ) {
    statements.add((sql: statement, args: args));
    return executor.runSelect(statement, args);
  }
}

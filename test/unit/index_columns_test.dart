// The weighted columns of the word index (#1507): a note is split into its
// title, aliases, headings, tags and text when the indexer writes it, and the
// ranking weighs a word by the column it is in.
import 'dart:io';

import 'package:drift/drift.dart' show Variable, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/db/indexer.dart';
import 'package:niman/src/db/notes_fts.dart';
import 'package:niman/src/search/query/query_parser.dart';
import 'package:niman/src/search/search_repo.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart' as sqlite3;

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late Directory root;
  late IndexDatabase db;
  late Indexer indexer;
  late SearchRepo search;

  setUp(() {
    root = Directory.systemTemp.createTempSync('niman_columns_');
    db = IndexDatabase(NativeDatabase.memory());
    indexer = Indexer(db);
    search = SearchRepo(db, root: root.path);
  });

  tearDown(() async {
    await db.close();
    root.deleteSync(recursive: true);
  });

  void write(String name, String text) =>
      File(p.join(root.path, name)).writeAsStringSync(text);

  Future<List<String>> found(String text) async => [
    for (final hit in await search.search(parseQuery(text), id: null)) hit.path,
  ];

  /// The notes a `MATCH` finds, by path.
  Future<List<String>> matching(String match) async {
    final rows = await db
        .customSelect(
          'SELECT notes.path AS path FROM notes_fts '
          'JOIN notes ON notes.id = notes_fts.rowid '
          'WHERE notes_fts MATCH ? ORDER BY notes.path',
          variables: [Variable<String>(match)],
        )
        .get();
    return [for (final row in rows) row.read<String>('path')];
  }

  test('the table has the five columns the weights name', () async {
    final rows = await db
        .customSelect("SELECT name FROM pragma_table_info('notes_fts')")
        .get();
    expect(rows.map((r) => r.read<String>('name')), notesFtsColumns);
    expect(notesFtsColumns, hasLength(notesFtsWeights.length));
    expect(notesBm25, 'bm25(notes_fts, 10.0, 8.0, 4.0, 3.0, 1.0)');
  });

  test('each part of a note goes to its own column', () async {
    write(
      'plan.md',
      '---\n'
          'title: Garden plan\n'
          'aliases: [Orchard, Allotment]\n'
          'tags: [outdoor]\n'
          '---\n'
          '# Compost heap\n'
          'Dig the trench near the shed #seasonal/spring.\n',
    );
    await indexer.fullScan(root.path);
    for (final (column, word) in [
      ('title', 'garden'),
      ('aliases', 'allotment'),
      ('headings', 'compost'),
      ('tags', 'outdoor'),
      ('tags', 'spring'),
      ('body', 'trench'),
    ]) {
      expect(await matching('$column : "$word"'), ['plan.md'], reason: column);
    }
    // The other columns do not hold it.
    expect(await matching('title : "trench"'), isEmpty);
    expect(await matching('aliases : "garden"'), isEmpty);
    expect(await matching('tags : "compost"'), isEmpty);
    // The tag in the text is one word of the tags column, a nested one two.
    expect(await matching('tags : "seasonal" "spring"'), ['plan.md']);
    // Headings stay in the text as well.
    expect(await matching('body : "compost"'), ['plan.md']);
  });

  test('a word weighs more in a title than an alias, a heading, a tag, a '
      'body', () async {
    // The same word in one column of each note, in a library of notes that
    // do not have it, so that its rarity weighs the same everywhere.
    for (var i = 0; i < 40; i++) {
      write('filler$i.md', 'plain words about nothing number $i\n');
    }
    write('inbody.md', 'plain words about the mango number 100\n');
    write('intag.md', '---\ntags: [mango]\n---\nplain words about nothing\n');
    write('inheading.md', '# mango\nplain words about nothing number 101\n');
    write(
      'inalias.md',
      '---\naliases: [mango]\n---\nplain words about nothing number 102\n',
    );
    write(
      'intitle.md',
      '---\ntitle: mango\n---\nplain words about nothing number 103\n',
    );
    await indexer.fullScan(root.path);
    expect(await found('mango'), [
      'intitle.md',
      'inalias.md',
      'inheading.md',
      'intag.md',
      'inbody.md',
    ]);
  });

  test(
    'a note with only a body still has its title and the rest empty',
    () async {
      write('plain.md', 'just the text\n');
      await indexer.fullScan(root.path);
      expect(await matching('title : "plain"'), ['plain.md']);
      expect(await matching('aliases : "plain" OR tags : "plain"'), isEmpty);
      expect(await matching('body : "text"'), ['plain.md']);
    },
  );

  test('an index from before the columns is emptied for a rescan', () async {
    final dir = Directory.systemTemp.createTempSync('niman_index_v14_');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File(p.join(dir.path, 'index.db'));
    sqlite3.sqlite3.open(file.path)
      ..execute(
        'CREATE VIRTUAL TABLE notes_fts USING fts5(title, body, '
        "content = '', contentless_delete = 1)",
      )
      ..execute(
        "INSERT INTO notes_fts (rowid, title, body) VALUES (1, 'a', 'b')",
      )
      ..execute('PRAGMA user_version = 13')
      ..close();

    final old = IndexDatabase(NativeDatabase(file, setup: indexDatabaseSetup));
    final columns = await old
        .customSelect("SELECT name FROM pragma_table_info('notes_fts')")
        .get();
    expect(columns.map((r) => r.read<String>('name')), notesFtsColumns);
    final rows = await old.customSelect('SELECT rowid FROM notes_fts').get();
    expect(rows, isEmpty, reason: 'the next full scan writes them anew');
    await old.close();
  });

  test('every bm25 call of the app takes its weights from one place', () {
    final lib = Directory(p.join('lib', 'src'));
    final strays = <String>[
      for (final file in lib.listSync(recursive: true))
        if (file is File &&
            file.path.endsWith('.dart') &&
            !file.path.endsWith('.g.dart') &&
            p.basename(file.path) != 'notes_fts.dart')
          for (final line in file.readAsLinesSync())
            if (RegExp(r'bm25\(\w+,').hasMatch(line)) '${file.path}: $line',
    ];
    expect(strays, isEmpty);
  });
}

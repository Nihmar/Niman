// The v4 index: a full-text table with no copy of the text, and an index
// file that gives the space the copy took back.
import 'dart:io';
import 'dart:isolate';

import 'package:drift/drift.dart' show Variable;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart' as sqlite3;

void main() {
  test('an index held by another connection is waited for', () async {
    final dir = Directory.systemTemp.createTempSync('niman_index_held_');
    addTearDown(() => dir.deleteSync(recursive: true));
    final path = p.join(dir.path, 'index.db');
    final holder = sqlite3.sqlite3.open(path)
      ..execute('CREATE TABLE t (x INTEGER)')
      ..execute('BEGIN EXCLUSIVE');
    final opening = ReceivePort();
    final opened = Isolate.run(_openerOf(path, opening.sendPort));
    await opening.first;
    holder
      ..execute('COMMIT')
      ..close();
    expect(await opened, 'wal', reason: 'opened, and set up to the end');
  });

  test(
    'an index that kept the text is rebuilt without it, and shrinks',
    () async {
      final dir = Directory.systemTemp.createTempSync('niman_index_v4_');
      addTearDown(() => dir.deleteSync(recursive: true));
      final file = File(p.join(dir.path, 'index.db'));

      // A v3 index: the full-text table with its copy of every note.
      final old = sqlite3.sqlite3.open(file.path)
        ..execute(
          'CREATE VIRTUAL TABLE notes_fts USING '
          "fts5(title, body, tokenize = 'unicode61 remove_diacritics 2')",
        )
        ..execute('PRAGMA user_version = 3');
      final body = List.generate(40000, (i) => 'word$i text').join(' ');
      for (var i = 1; i <= 20; i++) {
        old.execute(
          'INSERT INTO notes_fts (rowid, title, body) VALUES (?, ?, ?)',
          [i, 'Note $i', body],
        );
      }
      old.close();
      final before = file.lengthSync();

      final db = IndexDatabase(NativeDatabase(file, setup: indexDatabaseSetup));
      await db.customStatement(
        'INSERT INTO notes_fts (rowid, title, body) VALUES (1, ?, ?)',
        ['Kept', 'the words are searchable'],
      );
      final found = await db
          .customSelect(
            'SELECT rowid, body FROM notes_fts WHERE notes_fts MATCH ?',
            variables: [const Variable<String>('searchable')],
          )
          .get();
      expect(found.single.read<int>('rowid'), 1);
      expect(found.single.read<String?>('body'), isNull, reason: 'no copy');
      final vacuum = await db.customSelect('PRAGMA auto_vacuum').getSingle();
      expect(vacuum.read<int>('auto_vacuum'), 2, reason: 'incremental');
      await db.close();

      expect(
        file.lengthSync(),
        lessThan(before ~/ 10),
        reason: 'the pages of the old copy went back: $before bytes before',
      );
    },
  );

  test('an index from before embeds were edges is emptied for a rescan '
      '(#507)', () async {
    final dir = Directory.systemTemp.createTempSync('niman_index_v5_');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File(p.join(dir.path, 'index.db'));

    // A v5 index with a link edge and no edge for the image the note embeds:
    // the rename that moves the image would not find the note (#507).
    sqlite3.sqlite3.open(file.path)
      ..execute('CREATE TABLE note_links (from_note INTEGER, to_note INTEGER)')
      ..execute('INSERT INTO note_links VALUES (1, 2)')
      ..execute('PRAGMA user_version = 5')
      ..close();

    final db = IndexDatabase(NativeDatabase(file, setup: indexDatabaseSetup));
    final edges = await db.select(db.noteLinks).get();
    expect(edges, isEmpty, reason: 'the next full scan writes them anew');
    await db.close();
  });

  test('an index from before headings left their block id off is emptied for '
      'a rescan (#912, #915)', () async {
    final dir = Directory.systemTemp.createTempSync('niman_index_v9_');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File(p.join(dir.path, 'index.db'));

    // A v9 index whose heading still reads `Title ^abc`: the link by the
    // heading's text would not find it until the note is read again.
    sqlite3.sqlite3.open(file.path)
      ..execute('CREATE TABLE note_headings (note_id INTEGER, heading TEXT)')
      ..execute("INSERT INTO note_headings VALUES (1, 'Title ^abc')")
      ..execute('PRAGMA user_version = 9')
      ..close();

    final db = IndexDatabase(NativeDatabase(file, setup: indexDatabaseSetup));
    final rows = await db.select(db.noteHeadings).get();
    expect(rows, isEmpty, reason: 'the next full scan reads them anew');
    await db.close();
  });

  test('an index from before every use of a file was an edge is emptied for a '
      'rescan (#1579)', () async {
    final dir = Directory.systemTemp.createTempSync('niman_index_v14_');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File(p.join(dir.path, 'index.db'));

    // A v14 index: the note whose `cover:` names a file has no edge to it.
    sqlite3.sqlite3.open(file.path)
      ..execute('CREATE TABLE note_links (from_note INTEGER, to_note INTEGER)')
      ..execute('INSERT INTO note_links VALUES (1, 2)')
      ..execute('PRAGMA user_version = 14')
      ..close();

    final db = IndexDatabase(NativeDatabase(file, setup: indexDatabaseSetup));
    final edges = await db.select(db.noteLinks).get();
    expect(edges, isEmpty, reason: 'the next full scan writes them anew');
    await db.close();
  });
}

/// Opens the index at [path] as the app does, saying so first on [opening];
/// answers its journal mode, the last thing set.
String Function() _openerOf(String path, SendPort opening) => () {
  final db = sqlite3.sqlite3.open(path);
  opening.send(null);
  indexDatabaseSetup(db);
  final mode = db.select('PRAGMA journal_mode').single.values.single! as String;
  db.close();
  return mode;
};

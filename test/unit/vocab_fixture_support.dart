// A small library for the vocabulary tests: notes on disk and in an index
// file, the way the app keeps them, so the disk scan and the vocabulary can
// be asked the same question.
import 'dart:io';

import 'package:drift/drift.dart' show Variable;
import 'package:drift/native.dart';
import 'package:niman/src/core/name_sort_key.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/search/search_repo.dart';
import 'package:niman/src/search/tokens/cjk_bigrams.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart' as sqlite;

final class VocabFixture {
  new _(this.tmp, this.root, this.indexFile, this.db) {
    search = SearchRepo(db, root: root.path);
  }

  /// A library with no notes, its index in a file beside it.
  static Future<VocabFixture> open() async {
    final tmp = Directory.systemTemp.createTempSync('niman_vocab_');
    final root = Directory(p.join(tmp.path, 'library'))..createSync();
    final indexFile = File(p.join(tmp.path, 'index.db'));
    final db = IndexDatabase(
      NativeDatabase(indexFile, setup: indexDatabaseSetup),
    );
    await db.customSelect('SELECT 1').get();
    return VocabFixture._(tmp, root, indexFile, db);
  }

  final Directory tmp;
  final Directory root;
  final File indexFile;
  final IndexDatabase db;
  late final SearchRepo search;

  /// A read-only connection to the index file, on this isolate.
  sqlite.Database openRead() =>
      sqlite.sqlite3.open(indexFile.path, mode: sqlite.OpenMode.readOnly);

  /// Writes the note at [path] to the disk and to the index.
  Future<void> addNote(String path, String body, {String? title}) async {
    File(p.join(root.path, path)).writeAsStringSync(body);
    final name = path.split('/').last;
    await db.customStatement(
      'INSERT INTO notes '
      '(path, parent, name, name_key, is_dir, size, modified, created, '
      'title) VALUES (?1, 0, ?2, ?5, 0, ?3, 0, 0, ?4)',
      [path, name, body.length, title, nameSortKey(name)],
    );
    await _index(path, title ?? name.replaceAll('.md', ''), body);
  }

  /// Rewrites the note at [path], as the indexer does: out, then in.
  Future<void> rewriteNote(String path, String body) async {
    File(p.join(root.path, path)).writeAsStringSync(body);
    await _index(path, path.split('/').last.replaceAll('.md', ''), body);
  }

  /// Takes the note at [path] off the disk and out of the index.
  Future<void> deleteNote(String path) async {
    final id = await _idOf(path);
    await db.customStatement('DELETE FROM notes_fts WHERE rowid = ?', [id]);
    await db.customStatement('DELETE FROM notes WHERE id = ?', [id]);
    File(p.join(root.path, path)).deleteSync();
  }

  Future<void> _index(String path, String title, String body) async {
    final id = await _idOf(path);
    await db.customStatement('DELETE FROM notes_fts WHERE rowid = ?', [id]);
    await db.customStatement(
      'INSERT INTO notes_fts (rowid, title, body) VALUES (?1, ?2, ?3)',
      // As the indexer writes a note: its CJK runs cut into bigrams (#1509).
      [id, cjkIndexText(title), cjkIndexText(body)],
    );
  }

  Future<int> _idOf(String path) async =>
      (await db
              .customSelect(
                'SELECT id FROM notes WHERE path = ?1',
                variables: [Variable<String>(path)],
              )
              .getSingle())
          .read<int>('id');

  /// The notes the full-text index finds for the FTS [expression].
  Future<Set<String>> matching(String expression) async => {
    for (final row
        in await db
            .customSelect(
              'SELECT notes.path AS path FROM notes_fts '
              'JOIN notes ON notes.id = notes_fts.rowid '
              'WHERE notes_fts MATCH ?1',
              variables: [Variable<String>(expression)],
            )
            .get())
      row.read<String>('path'),
  };

  /// The notes the disk scan of today finds for [piece].
  Future<Set<String>> scanning(String piece) async => {
    for (final hit in await search.searchContains(
      piece,
      id: search.begin(),
      limit: 1000000,
    ))
      hit.path,
  };

  Future<void> close() async {
    await db.close();
    // A connection on an isolate that was stopped lets go of the file a
    // moment later.
    for (var attempt = 0; ; attempt++) {
      try {
        tmp.deleteSync(recursive: true);
        return;
      } on FileSystemException {
        if (attempt == 40) rethrow;
        await Future<void>.delayed(const Duration(milliseconds: 50));
      }
    }
  }
}

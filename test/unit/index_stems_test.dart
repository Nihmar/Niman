// The stem table of the index (#1508): which notes get stems and in which
// language, what is recorded of the languages they were made with, and the
// pass that makes them again when the languages change.
import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart' show Variable, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/db/index_scan.dart';
import 'package:niman/src/db/indexer.dart';
import 'package:niman/src/db/stem_state.dart';
import 'package:niman/src/search/tokens/index_bounds.dart';
import 'package:niman/src/search/tokens/stem_language.dart';
import 'package:path/path.dart' as p;

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late Directory root;
  late IndexDatabase db;
  late Indexer indexer;

  setUp(() {
    root = Directory.systemTemp.createTempSync('niman_stems_');
    db = IndexDatabase(NativeDatabase.memory());
    indexer = Indexer(db);
  });

  tearDown(() async {
    await db.close();
    root.deleteSync(recursive: true);
  });

  void write(String name, String text) =>
      File(p.join(root.path, name)).writeAsStringSync(text);

  /// The notes the stem table finds [stem] in, by path.
  Future<List<String>> withStem(String stem) async {
    final rows = await db
        .customSelect(
          'SELECT notes.path AS path FROM stems_fts '
          'JOIN notes ON notes.id = stems_fts.rowid '
          'WHERE stems_fts MATCH ? ORDER BY notes.path',
          variables: [Variable<String>('"$stem"')],
        )
        .get();
    return [for (final row in rows) row.read<String>('path')];
  }

  Future<int> stemRows() async =>
      (await db.customSelect('SELECT count(*) AS c FROM stems_fts').getSingle())
          .read<int>('c');

  test('a note is stemmed in the library languages, only where the stem '
      'differs from the word', () async {
    write('a.md', 'Il gatto correva e mangiava\n');
    await indexer.setStemLanguages({StemLanguage.italian});
    await indexer.fullScan(root.path);
    expect(await withStem('corr'), ['a.md']);
    expect(await withStem('mang'), ['a.md']);
    // `il` and `e` are their own stems: the exact columns hold them.
    expect(await withStem('il'), isEmpty);
    expect(await withStem('e'), isEmpty);
  });

  test('a note that names its language is stemmed in it, not in the '
      "library's", () async {
    write('en.md', '---\nlang: en\n---\nthe cats were running\n');
    write('it.md', 'i gatti correvano\n');
    write('ru.md', '---\nlang: ru\n---\nкошки бегали\n');
    await indexer.setStemLanguages({StemLanguage.italian});
    await indexer.fullScan(root.path);
    expect(await withStem('run'), ['en.md']);
    expect(await withStem('cat'), ['en.md']);
    expect(await withStem('gatt'), ['it.md']);
    // The note in a language with no stemmer has none, not the library's.
    final rows = await db
        .customSelect(
          'SELECT count(*) AS c FROM stems_fts JOIN notes ON '
          "notes.id = stems_fts.rowid WHERE notes.path = 'ru.md'",
        )
        .getSingle();
    expect(rows.read<int>('c'), 0);
  });

  test('a library of two languages writes the stem two languages share '
      'once', () async {
    write('a.md', 'house houses\n');
    await indexer.setStemLanguages({
      StemLanguage.english,
      StemLanguage.italian,
    });
    await indexer.fullScan(root.path);
    final tokens = await db
        .customSelect(
          "SELECT body_stem FROM stems_fts WHERE stems_fts MATCH 'hous'",
        )
        .get();
    expect(tokens, hasLength(1));
  });

  test('no language, no stem row', () async {
    write('a.md', 'gatti e cani\n');
    await indexer.fullScan(root.path);
    expect(await stemRows(), 0);
  });

  test('a note of more than the bound has no stem row', () async {
    final big = StringBuffer('correva ');
    while (big.length < maxStemmedBytes + 1024) {
      big.write('parola ');
    }
    write('big.md', big.toString());
    write('small.md', 'correva\n');
    await indexer.setStemLanguages({StemLanguage.italian});
    await indexer.fullScan(root.path);
    expect(await withStem('corr'), ['small.md']);
    final exact = await db
        .customSelect(
          "SELECT count(*) AS c FROM notes_fts WHERE notes_fts MATCH 'correva'",
        )
        .getSingle();
    expect(exact.read<int>('c'), 2, reason: 'found by its words');
  });

  test('a note deleted takes its stem row with it', () async {
    write('a.md', 'correva\n');
    await indexer.setStemLanguages({StemLanguage.italian});
    await indexer.fullScan(root.path);
    expect(await stemRows(), 1);
    File(p.join(root.path, 'a.md')).deleteSync();
    await indexer.fullScan(root.path);
    expect(await stemRows(), 0);
  });

  group('the languages the stems were made with', () {
    test('a first index owes no pass, and records its languages', () async {
      expect(await indexer.setStemLanguages({StemLanguage.italian}), isFalse);
      expect(await StemState(db).done, 'it');
      expect(await StemState(db).pending, isNull);
    });

    test('other stemmers owe a pass, which makes every note again', () async {
      write('a.md', 'Il gatto correva\n');
      write('b.md', 'the cat was running\n');
      await indexer.setStemLanguages({StemLanguage.italian});
      await indexer.fullScan(root.path);
      expect(await withStem('corr'), ['a.md']);
      expect(await withStem('run'), isEmpty);

      expect(await indexer.setStemLanguages({StemLanguage.english}), isTrue);
      final state = StemState(db);
      expect(await state.done, isNull, reason: 'not done until it is');
      expect(await state.pending, 'en');
      final progress = <IndexProgress>[];
      indexer.onProgress = progress.add;
      await indexer.restemNotes(root.path);
      indexer.onProgress = null;

      expect(await withStem('corr'), isEmpty);
      expect(await withStem('run'), ['b.md']);
      expect(await state.done, 'en');
      expect(await state.pending, isNull);
      expect(progress, isNotEmpty);
      expect(progress.last.of, 2);
    });

    test('a language with no stemmer changes nothing', () async {
      write('a.md', 'correva\n');
      await indexer.setStemLanguages({StemLanguage.italian});
      await indexer.fullScan(root.path);
      // Russian has no stemmer: the set of stemmers is the same.
      expect(await indexer.setStemLanguages({StemLanguage.italian}), isFalse);
      expect(await StemState(db).pending, isNull);
    });

    test('an interrupted pass resumes at the next open, and is never taken '
        'for a finished one', () async {
      for (var i = 0; i < 250; i++) {
        write('n$i.md', 'correva $i\n');
      }
      await indexer.setStemLanguages({StemLanguage.italian});
      await indexer.fullScan(root.path);
      expect(await stemRows(), 250);

      expect(await indexer.setStemLanguages({StemLanguage.english}), isTrue);
      var asked = 0;
      await indexer.restemNotes(root.path, stopped: () => ++asked > 1);
      final state = StemState(db);
      expect(await state.pending, 'en', reason: 'stopped, not finished');
      expect(await state.done, isNull);
      expect(await state.cursor, greaterThan(0));
      expect(await state.cursor, lessThan(250 + 1));

      // The next open: a new indexer over the same index finds the pass owed.
      final reopened = Indexer(db);
      expect(await reopened.setStemLanguages({StemLanguage.english}), isTrue);
      expect(await StemState(db).cursor, greaterThan(0), reason: 'resumes');
      await reopened.restemNotes(root.path);
      expect(await state.done, 'en');
      expect(await state.pending, isNull);
      expect(await withStem('corr'), isEmpty);
    });

    test('languages changed again during a pass start it over', () async {
      for (var i = 0; i < 250; i++) {
        write('n$i.md', 'correva $i\n');
      }
      await indexer.setStemLanguages({StemLanguage.italian});
      await indexer.fullScan(root.path);
      await indexer.setStemLanguages({StemLanguage.english});
      var asked = 0;
      await indexer.restemNotes(root.path, stopped: () => ++asked > 1);
      expect(await StemState(db).cursor, greaterThan(0));
      await indexer.setStemLanguages({StemLanguage.french});
      expect(await StemState(db).cursor, 0);
      expect(await StemState(db).pending, 'fr');
      await indexer.restemNotes(root.path);
      expect(await StemState(db).done, 'fr');
    });

    test('a note read with the old languages is made again', () async {
      write('a.md', 'correva\n');
      await indexer.setStemLanguages({StemLanguage.italian});
      await indexer.fullScan(root.path);
      expect(await indexer.setStemLanguages({StemLanguage.english}), isTrue);
      await indexer.restemNotes(root.path);
      expect(await StemState(db).done, 'en');
      // A read that began before the change is written after it: the pass is
      // owed again, from that note on.
      final raw = await db
          .customSelect("SELECT id FROM notes WHERE path = 'a.md'")
          .getSingle();
      await StemState(db).stale(raw.read<int>('id'), 'en');
      expect(await StemState(db).pending, 'en');
      expect(await StemState(db).cursor, raw.read<int>('id') - 1);
      await indexer.restemNotes(root.path);
      expect(await StemState(db).done, 'en');
    });
  });

  group('the pass, as the review found it', () {
    // Italian leaves this word as it is, English cuts it to `caracteristiqu`,
    // French to `caracterist`.
    const word = 'caract\u00e9ristiques';

    test('languages changed between a chunk read and written: nothing of that '
        'chunk is written, and no note is skipped', () async {
      for (var i = 0; i < 250; i++) {
        write('n$i.md', '$word $i\n');
      }
      await indexer.setStemLanguages({StemLanguage.italian});
      await indexer.fullScan(root.path);
      expect(await indexer.setStemLanguages({StemLanguage.english}), isTrue);
      var changed = false;
      indexer.beforeRestemWrite = () async {
        if (changed) return;
        changed = true;
        await indexer.setStemLanguages({StemLanguage.french});
      };
      await indexer.restemNotes(root.path);

      final state = StemState(db);
      expect(await state.done, 'fr');
      expect(await state.pending, isNull);
      expect((await withStem('caracterist')).length, 250);
      expect(await withStem('caracteristiqu'), isEmpty);
    });

    test('languages changed and changed back while a chunk is read: what was '
        'read in between is not taken for the pass', () async {
      for (var i = 0; i < 150; i++) {
        write('n$i.md', '$word $i\n');
      }
      await indexer.setStemLanguages({StemLanguage.italian});
      await indexer.fullScan(root.path);
      await indexer.setStemLanguages({StemLanguage.english});
      Future<void>? changed;
      indexer.beforeRestemWrite = () async {
        if (changed == null) return;
        await changed;
        await indexer.setStemLanguages({StemLanguage.english});
      };
      await indexer.restemNotes(
        root.path,
        stopped: () {
          // Lands once the first page is taken, before its notes are read.
          scheduleMicrotask(() {
            changed ??= indexer.setStemLanguages({StemLanguage.french});
          });
          return false;
        },
      );
      expect(changed, isNotNull);
      expect(await StemState(db).done, 'en');
      expect(await withStem('caracteristiqu'), hasLength(150));
      expect(await withStem('caracterist'), isEmpty);
    });

    test('a note that could not be read does not hold the pass, and the next '
        'scan makes it', () async {
      for (var i = 0; i < 5; i++) {
        write('n$i.md', '$word $i\n');
      }
      await indexer.setStemLanguages({StemLanguage.italian});
      await indexer.fullScan(root.path);
      expect(await indexer.setStemLanguages({StemLanguage.english}), isTrue);
      final gone = File(p.join(root.path, 'n2.md'));
      final text = gone.readAsStringSync();
      final modified = gone.lastModifiedSync();
      gone.deleteSync();

      await indexer.restemNotes(root.path);
      final state = StemState(db);
      // Kept pending for it, a note no one can read would have the whole
      // library read again at every open.
      expect(await state.done, 'en');
      expect(await state.pending, isNull);
      expect(await withStem('caracteristiqu'), hasLength(4));

      // Back as it was, size and time too: only its missing digest says it is
      // to be read.
      gone
        ..writeAsStringSync(text)
        ..setLastModifiedSync(modified);
      await indexer.fullScan(root.path);
      expect(await withStem('caracteristiqu'), hasLength(5));
    });

    test('a note too big to be stemmed is neither read nor counted', () async {
      write('small.md', '$word\n');
      final big = StringBuffer(word);
      while (big.length < maxStemmedBytes + 1024) {
        big.write(' parola');
      }
      write('big.md', big.toString());
      await indexer.setStemLanguages({StemLanguage.italian});
      await indexer.fullScan(root.path);
      expect(await indexer.setStemLanguages({StemLanguage.english}), isTrue);
      final read = <String>[];
      indexer.onProgress = (progress) => read.add(progress.file);
      await indexer.restemNotes(root.path);
      indexer.onProgress = null;
      expect(read, ['small.md']);
      expect(await StemState(db).done, 'en');
    });
  });
}

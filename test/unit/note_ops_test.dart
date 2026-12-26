// On a Mac: APFS takes two cases of a name for one file.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart' show Variable;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/name_sort_key.dart';
import 'package:niman/src/core/settings/library_config.dart';
import 'package:niman/src/core/settings/library_config_repo.dart';
import 'package:niman/src/db/dao.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/db/indexer.dart';
import 'package:niman/src/journal/journal_settings.dart';
import 'package:niman/src/library/note_ops.dart';
import 'package:niman/src/search/replace.dart';
import 'package:path/path.dart' as p;

void main() {
  late Directory root;
  late Directory dbDir;
  late IndexDatabase db;
  late Indexer indexer;
  late NoteOps ops;
  late NoteDao dao;

  setUp(() async {
    root = await Directory.current.createTemp('niman_ops_');
    dbDir = await Directory.current.createTemp('niman_ops_db_');
    db = IndexDatabase(NativeDatabase(File(p.join(dbDir.path, 'test.sqlite'))));
    addTearDown(db.close);
    indexer = Indexer(db);
    dao = indexer.dao;
    ops = NoteOps(
      root: root.path,
      db: db,
      indexer: indexer,
      config: LibraryConfigRepo(root.path),
    );
  });

  tearDown(() async {
    await root.delete(recursive: true);
    await dbDir.delete(recursive: true);
  });

  /// Whether the full-text row of note [id] has [word] in its body — asked
  /// of the index, which keeps no text to read back.
  Future<bool> ftsBodyHas(int id, String word) async {
    final rows = await db
        .customSelect(
          'SELECT rowid FROM notes_fts WHERE notes_fts MATCH ?1 AND rowid = ?2',
          variables: [
            Variable.withString('body : $word'),
            Variable.withInt(id),
          ],
        )
        .get();
    return rows.isNotEmpty;
  }

  group('create', () {
    test('creates an empty note file and index row', () async {
      final row = await ops.createNote(parentPath: '', name: 'My Note');
      expect(File(p.join(root.path, 'My Note.md')).existsSync(), isTrue);
      expect(File(p.join(root.path, 'My Note.md')).readAsStringSync(), '');
      expect(row.path, 'My Note.md');
      expect(row.name, 'My Note.md');
      expect(await dao.find('My Note.md'), isNotNull);
    });

    test('uniquifies colliding names', () async {
      final a = await ops.createNote(parentPath: '', name: 'Same');
      final b = await ops.createNote(parentPath: '', name: 'Same');
      expect(a.path, 'Same.md');
      expect(b.path, 'Same_1.md');
    });

    test('a whiteboard is made by the rules of a note, over no file the '
        'index has not seen', () async {
      File(p.join(root.path, 'Plan.canvas')).writeAsStringSync('kept');
      final row = await ops.createNote(
        parentPath: '',
        name: 'Pl?an',
        content: '{}',
        extension: '.canvas',
      );
      expect(row.path, 'Plan_1.canvas');
      expect(File(p.join(root.path, 'Plan.canvas')).readAsStringSync(), 'kept');
      expect(File(p.join(root.path, row.path)).readAsStringSync(), '{}');
      // Nothing was replaced: no version is kept.
      expect((await ops.noteHistory(row.path)).versions, isEmpty);
    });

    test('sanitizes illegal characters in names', () async {
      final row = await ops.createNote(parentPath: '', name: 'a/b?c');
      expect(row.path, 'abc.md');
      expect(File(p.join(root.path, 'abc.md')).existsSync(), isTrue);
    });

    test('creates folders and nested notes', () async {
      await ops.createFolder(parentPath: '', name: 'Docs');
      final note = await ops.createNote(parentPath: 'Docs', name: 'One');
      expect(note.path, 'Docs/One.md');
      expect(File(p.join(root.path, 'Docs/One.md')).existsSync(), isTrue);
      expect(await dao.find('Docs/One.md'), isNotNull);
    });
  });

  group('duplicate (#1100)', () {
    test('copies a note beside itself under a unique name', () async {
      await ops.createNote(parentPath: '', name: 'Note', content: '# body\n');
      final copy = await ops.duplicate('Note.md');
      expect(copy.path, 'Note_1.md');
      expect(
        File(p.join(root.path, 'Note_1.md')).readAsStringSync(),
        '# body\n',
      );
      expect(File(p.join(root.path, 'Note.md')).readAsStringSync(), '# body\n');
      expect(await dao.find('Note_1.md'), isNotNull);
      // The copy is indexed like any created file: the next one counts on.
      final twice = await ops.duplicate('Note.md');
      expect(twice.path, 'Note_2.md');
    });

    test('copies bytes as they are, not text', () async {
      final bytes = <int>[0, 1, 2, 0xFE, 0xFF];
      final file = File(p.join(root.path, 'raw.bin'));
      await file.writeAsBytes(bytes);
      await indexer.applyEvents(root.path, [file.path]);
      final copy = await ops.duplicate('raw.bin');
      expect(copy.path, 'raw_1.bin');
      expect(File(p.join(root.path, 'raw_1.bin')).readAsBytesSync(), bytes);
    });

    test("stays in the note's folder", () async {
      await ops.createFolder(parentPath: '', name: 'Docs');
      await ops.createNote(parentPath: 'Docs', name: 'One');
      final copy = await ops.duplicate('Docs/One.md');
      expect(copy.path, 'Docs/One_1.md');
      expect(File(p.join(root.path, 'Docs/One_1.md')).existsSync(), isTrue);
    });

    test('refuses a folder', () async {
      await ops.createFolder(parentPath: '', name: 'Docs');
      await expectLater(() => ops.duplicate('Docs'), throwsArgumentError);
      expect(Directory(p.join(root.path, 'Docs_1')).existsSync(), isFalse);
    });
  });

  // T-TPL-02: what a template's `folder:` and `append:` directives need
  // from the ops layer.
  group('notePathsUnder (#7)', () {
    test(
      'lists the notes at any depth under a folder, and no folders',
      () async {
        final _ = await ops.ensureFolder('Journal/2026/09');
        await ops.createNote(parentPath: 'Journal/2026/09', name: '2026-09-03');
        await ops.createNote(parentPath: 'Journal', name: 'About');
        await ops.createNote(parentPath: '', name: 'Journal notes');
        final _ = await ops.ensureFolder('Journalism');
        await ops.createNote(parentPath: 'Journalism', name: 'Not it');
        expect((await ops.notePathsUnder('Journal'))..sort(), [
          'Journal/2026/09/2026-09-03.md',
          'Journal/About.md',
        ]);
        expect(await ops.notePathsUnder('Journal/2026/09'), [
          'Journal/2026/09/2026-09-03.md',
        ]);
        expect(await ops.notePathsUnder(''), hasLength(4));

        // Counted, and no further than asked.
        expect(await ops.fileCountUnder('Journal', atMost: 10), 2);
        expect(await ops.fileCountUnder('Journal', atMost: 1), 1);
        expect(await ops.fileCountUnder('', atMost: 10), 4);
        expect(await ops.fileCountUnder('Nowhere', atMost: 10), 0);
      },
    );
  });

  group('ensureFolder', () {
    test('creates the whole chain, and indexes every folder in it', () async {
      final row = await ops.ensureFolder('Journal/2026/03');
      expect(row.path, 'Journal/2026/03');
      expect(
        Directory(p.join(root.path, 'Journal/2026/03')).existsSync(),
        true,
      );
      expect(await dao.find('Journal'), isNotNull);
      expect(await dao.find('Journal/2026'), isNotNull);
      expect(await dao.find('Journal/2026/03'), isNotNull);
    });

    test('an existing folder is returned, never uniquified', () async {
      final first = await ops.ensureFolder('Journal');
      final second = await ops.ensureFolder('Journal');
      expect(second.path, first.path);
      expect(await dao.find('Journal_1'), isNull);
    });

    test('a folder spelled otherwise is the one that is there', () async {
      final first = await ops.ensureFolder('Journal');

      final second = await ops.ensureFolder('journal');

      expect(second.id, first.id, reason: 'one folder, not two spellings');
      expect(await dao.find('journal'), isNull);
    });

    test('a new subfolder is made inside the spelling that is there', () async {
      final _ = await ops.ensureFolder('Journal');

      final row = await ops.ensureFolder('journal/2026');

      expect(row.path, 'Journal/2026');
      expect(await dao.find('Journal/2026'), isNotNull);
      expect(await dao.find('journal/2026'), isNull);
    });

    test('the exact spelling wins over another one that is there', () async {
      final lower = Directory(p.join(root.path, 'journal'))..createSync();
      final upper = Directory(p.join(root.path, 'Journal'))..createSync();
      // A case-insensitive filesystem holds one folder under both names.
      if (lower.statSync().type != FileSystemEntityType.directory ||
          root.listSync().length != 2) {
        return;
      }
      await indexer.applyEvents(root.path, [lower.path, upper.path]);

      final row = await ops.ensureFolder('Journal/2026');

      expect(row.path, 'Journal/2026');
      expect(await dao.find('journal/2026'), isNull);
    });

    test('a path out of a settings file is sanitized', () async {
      final row = await ops.ensureFolder('/../World//Places/');
      expect(row.path, 'World/Places');
    });

    test('the root is not a folder anyone can ask for', () async {
      await expectLater(ops.ensureFolder(''), throwsArgumentError);
    });
  });

  group('the journal folder (#1246)', () {
    test('is read as the library spells it, so its entry is found', () async {
      final _ = await ops.ensureFolder('journal/2026');
      await ops.setJournal(
        const JournalSettings(folder: 'Journal/2026', entryName: 'YYYY-MM-DD'),
      );

      final journal = await ops.journal;
      final day = DateTime(2026, 9, 23);
      expect(journal.folder, 'journal/2026');
      expect(journal.entryPath(day), 'journal/2026/2026-09-23.md');

      final row = await ops.createNote(
        parentPath: 'journal/2026',
        name: '2026-09-23',
      );
      expect(await ops.find(journal.entryPath(day)), row);
    });

    test('a segment the library does not hold keeps its spelling, and '
        'nothing is made', () async {
      await ops.setJournal(
        const JournalSettings(folder: 'Journal/2026/October'),
      );

      expect((await ops.journal).folder, 'Journal/2026/October');
      expect(Directory(p.join(root.path, 'Journal')).existsSync(), isFalse);
      expect(await dao.find('Journal'), isNull);
    });

    test(
      'a folder held under other capitals at any depth is that folder',
      () async {
        final _ = await ops.ensureFolder('journal/2026/October');
        await ops.setJournal(
          const JournalSettings(
            folder: 'JOURNAL/2026/october',
            entryName: 'YYYY-MM-DD',
          ),
        );

        expect((await ops.journal).folder, 'journal/2026/October');
      },
    );

    test('the exact spelling wins, segment by segment', () async {
      // Only a case-sensitive disk can hold both; the index holds both rows
      // all the same, and `Journal` sorts before `journal`, so a lookup that
      // fell back would answer `Journal/2026` to either setting.
      for (final path in ['Journal', 'journal']) {
        await db
            .into(db.notes)
            .insert(
              NotesCompanion.insert(
                path: path,
                parent: 0,
                name: path,
                nameKey: nameSortKey(path),
                isDir: true,
                size: 0,
                modified: DateTime(2026),
                created: DateTime(2026),
              ),
            );
      }

      await ops.setJournal(const JournalSettings(folder: 'Journal/2026'));
      expect((await ops.journal).folder, 'Journal/2026');
      await ops.setJournal(const JournalSettings(folder: 'journal/2026'));
      expect((await ops.journal).folder, 'journal/2026');
    });
  });

  group('appendToNote', () {
    test('a missing note is created with the content', () async {
      final row = await ops.appendToNote('Log.md', '- one\n');
      expect(row.path, 'Log.md');
      expect(File(p.join(root.path, 'Log.md')).readAsStringSync(), '- one\n');
    });

    test('a second append goes under the first, one blank line down', () async {
      await ops.appendToNote('Log.md', '- one\n');
      await ops.appendToNote('Log.md', '- two\n');
      expect(
        File(p.join(root.path, 'Log.md')).readAsStringSync(),
        '- one\n\n- two\n',
      );
    });

    test('trailing blank lines do not pile up', () async {
      await ops.appendToNote('Log.md', '- one\n\n\n\n');
      await ops.appendToNote('Log.md', '- two\n');
      expect(
        File(p.join(root.path, 'Log.md')).readAsStringSync(),
        '- one\n\n- two\n',
      );
    });

    test('a CRLF note keeps its line endings at the join', () async {
      final file = File(p.join(root.path, 'Log.md'));
      await file.writeAsString('- one\r\n');
      await indexer.fullScan(root.path);
      await ops.appendToNote('Log.md', '- two\n');
      expect(file.readAsStringSync(), '- one\r\n\r\n- two\n');
    });
  });

  group('a write asked for while the note is being saved (#1653)', () {
    /// `N.md` once a save that was under way and [write], asked for after it,
    /// are both done.
    Future<String> besideASave(Future<void> Function() write) async {
      await ops.createNote(parentPath: '', name: 'N', content: 'one cat\n');
      await ops.writer.indexed;
      final started = Completer<void>();
      final gate = Completer<void>();
      final save = ops.saveNoteStream('N.md', (index) async {
        if (index > 0) return null;
        started.complete();
        await gate.future;
        return utf8.encode('one cat, edited\n');
      }, editSession: 1);
      await started.future;
      final written = write();
      // Room for a write that does not wait to land first, and be lost: a
      // slow machine makes this test miss the fault, never fail without it.
      await pumpEventQueue(times: 200);
      gate.complete();
      await save;
      await written;
      await ops.writer.indexed;
      return await ops.readNote('N.md');
    }

    test('text added at its end', () async {
      final text = await besideASave(() => ops.appendToNote('N.md', 'Added\n'));
      expect(text, 'one cat, edited\n\nAdded\n');
    });

    test('a pin', () async {
      final text = await besideASave(() => ops.setPinned('N.md', pinned: true));
      expect(text, allOf(contains('pinned: true'), contains('cat, edited')));
    });

    test('a replace', () async {
      final runner = ReplaceRunner(db, root.path, inTurns: ops.writer.inTurns);
      final text = await besideASave(
        () => runner.replaceNotes(
          ['N.md'],
          term: 'cat',
          replacement: 'dog',
          caseSensitive: false,
        ),
      );
      expect(text, 'one dog, edited\n');
    });
  });

  group('rename', () {
    test('renames a note', () async {
      await ops.createNote(parentPath: '', name: 'Old');
      await ops.rename('Old.md', 'New');
      expect(File(p.join(root.path, 'New.md')).existsSync(), isTrue);
      expect(await dao.find('New.md'), isNotNull);
      expect(await dao.find('Old.md'), isNull);
    });

    test('treats a trailing .md in the new name as redundant', () async {
      await ops.createNote(parentPath: '', name: 'Old');
      await ops.rename('Old.md', 'New.md');
      expect(await dao.find('New.md'), isNotNull);
      expect(File(p.join(root.path, 'New.md')).existsSync(), isTrue);
    });

    test('an attachment keeps its own extension', () async {
      File(p.join(root.path, 'book.pdf')).writeAsBytesSync(const [1]);
      await indexer.fullScan(root.path);
      await ops.rename('book.pdf', 'Dune');
      expect(File(p.join(root.path, 'Dune.pdf')).existsSync(), isTrue);
      await ops.rename('Dune.pdf', 'Dune 2.pdf');
      expect(File(p.join(root.path, 'Dune 2.pdf')).existsSync(), isTrue);
      expect(await dao.find('Dune 2.pdf'), isNotNull);
    });

    test('renaming a folder reindexes its subtree', () async {
      await ops.createFolder(parentPath: '', name: 'Docs');
      await ops.createNote(parentPath: 'Docs', name: 'One');
      await ops.rename('Docs', 'Books');
      final books = (await dao.find('Books'))!;
      expect(books.isDir, true);
      final one = (await dao.find('Books/One.md'))!;
      expect(one.parent, books.id);
    });

    test('renames onto its own name are a no-op', () async {
      final row = await ops.createNote(parentPath: '', name: 'Same');
      final renamed = await ops.rename('Same.md', 'Same');
      expect(renamed.id, row.id);
    });

    test('renaming a note carries the quick note with it (#506)', () async {
      await ops.createNote(parentPath: '', name: 'Scratch');
      await ops.setQuickNotePath(path: 'Scratch.md');
      await ops.rename('Scratch.md', 'Inbox');
      expect(await ops.quickNotePath, 'Inbox.md');
    });

    test('renaming a folder carries every setting that points inside it '
        '(#506)', () async {
      await ops.createFolder(parentPath: '', name: 'Docs');
      await ops.createNote(parentPath: 'Docs', name: 'Tpl');
      await ops.setListNoteFolder(folder: 'Docs/lists');
      await ops.setTemplateFolder(folder: 'Docs');
      await ops.setAttachmentsFolder(folder: 'Docs/assets');
      await ops.setAnnotationsFolder(folder: 'Elsewhere');
      await ops.setCaptureFolder(folder: 'Docs/web');
      await ops.setJournal(
        const JournalSettings(folder: 'Docs', template: 'Docs/Tpl.md'),
      );

      await ops.rename('Docs', 'Books');

      expect(await ops.listNoteFolder, 'Books/lists');
      expect(await ops.templateFolder, 'Books');
      expect(await ops.attachmentsFolder, 'Books/assets');
      expect(
        await ops.annotationsFolder,
        'Elsewhere',
        reason: 'a setting pointing elsewhere is left alone',
      );
      expect(await ops.captureFolder, 'Books/web');
      final journal = await ops.journal;
      expect(journal.folder, 'Books');
      expect(journal.template, 'Books/Tpl.md');
    });

    test(
      'a rename is handed to what lives outside the library (#506)',
      () async {
        final carried = <String>[];
        final outside = NoteOps(
          root: ops.root,
          db: db,
          indexer: ops.indexer,
          config: ops.config,
          carryOutside: (from, to, {required isDir}) async =>
              carried.add('$from -> $to ${isDir ? 'dir' : 'file'}'),
        );
        await outside.createNote(parentPath: '', name: 'Pinned');
        await outside.rename('Pinned.md', 'Kept');
        expect(carried, ['Pinned.md -> Kept.md file']);
      },
    );

    test('a setting pointing at another note is left alone (#506)', () async {
      await ops.createNote(parentPath: '', name: 'A');
      await ops.createNote(parentPath: '', name: 'B');
      await ops.setQuickNotePath(path: 'B.md');
      await ops.rename('A.md', 'Z');
      expect(await ops.quickNotePath, 'B.md');
    });
  });

  group('move', () {
    test('moves a note into a folder', () async {
      await ops.createFolder(parentPath: '', name: 'Docs');
      await ops.createNote(parentPath: '', name: 'Loose');
      await ops.move('Loose.md', 'Docs');
      expect(await dao.find('Docs/Loose.md'), isNotNull);
      expect(File(p.join(root.path, 'Docs/Loose.md')).existsSync(), isTrue);
      expect(await dao.find('Loose.md'), isNull);
    });

    test('uniquifies when the target already holds the name', () async {
      await ops.createFolder(parentPath: '', name: 'Docs');
      await ops.createNote(parentPath: 'Docs', name: 'X');
      await ops.createNote(parentPath: '', name: 'X');
      await ops.move('X.md', 'Docs');
      expect(await dao.find('Docs/X.md'), isNotNull);
      expect(await dao.find('Docs/X_1.md'), isNotNull);
    });

    test('moving a note carries the quick note with it (#506)', () async {
      await ops.createFolder(parentPath: '', name: 'Docs');
      await ops.createNote(parentPath: '', name: 'Scratch');
      await ops.setQuickNotePath(path: 'Scratch.md');
      await ops.move('Scratch.md', 'Docs');
      expect(await ops.quickNotePath, 'Docs/Scratch.md');
    });

    test(
      'moving a folder into itself or its own subtree is rejected',
      () async {
        await ops.createFolder(parentPath: '', name: 'Docs');
        await ops.createFolder(parentPath: 'Docs', name: 'Inner');

        await expectLater(
          () => ops.move('Docs', 'Docs'),
          throwsA(isA<ArgumentError>()),
        );
        await expectLater(
          () => ops.move('Docs', 'Docs/Inner'),
          throwsA(isA<ArgumentError>()),
        );
        // The move was never attempted: nothing moved, nothing renamed.
        expect(await dao.find('Docs'), isNotNull);
        expect(await dao.find('Docs/Inner'), isNotNull);
        expect(Directory(p.join(root.path, 'Docs/Inner')).existsSync(), isTrue);
      },
    );
  });

  group('links follow a move (#507)', () {
    test('renaming a note follows in a bare-name wikilink', () async {
      await ops.createNote(parentPath: '', name: 'Old');
      await ops.createNote(
        parentPath: '',
        name: 'Ref',
        content: 'See [[Old]].\n',
      );
      await ops.rename('Old.md', 'New');
      await ops.linkQuestion;
      expect(await ops.readNote('Ref.md'), 'See [[New]].\n');
    });

    test(
      'moving a note follows in a path link, and a bare one stays',
      () async {
        await ops.createFolder(parentPath: '', name: 'A');
        await ops.createFolder(parentPath: '', name: 'B');
        await ops.createNote(parentPath: 'A', name: 'Note');
        await ops.createNote(
          parentPath: '',
          name: 'Ref',
          content: '[[A/Note]] and [[Note]]\n',
        );
        await ops.move('A/Note.md', 'B');
        await ops.linkQuestion;
        expect(
          await ops.readNote('Ref.md'),
          '[[B/Note]] and [[Note]]\n',
          reason: 'the path follows; the bare name is found wherever it sits',
        );
      },
    );

    test('only the links that named the moved note follow, not a same-named '
        'one (#919)', () async {
      // Two notes share the stem `b`. `a/N` cites `z/b` by its path and
      // `b.md` beside itself, which is `a/b`; renaming `z/b` is visited
      // through the first and must not take the second with it.
      await ops.createFolder(parentPath: '', name: 'a');
      await ops.createFolder(parentPath: '', name: 'z');
      await ops.createNote(parentPath: 'a', name: 'b');
      await ops.createNote(parentPath: 'z', name: 'b');
      await ops.createNote(
        parentPath: 'a',
        name: 'N',
        content: '[[z/b]] and [x](b.md) and [y](z/b.md)\n',
      );

      await ops.rename('z/b.md', 'c');
      await ops.linkQuestion;

      expect(
        await ops.readNote('a/N.md'),
        '[[z/c]] and [x](b.md) and [y](z/c.md)\n',
        reason: '`b.md` named a/b.md beside the note, which did not move',
      );
    });

    test('a bare name that was a choice between notes is not retargeted '
        '(#919)', () async {
      await ops.createFolder(parentPath: '', name: 'a');
      await ops.createFolder(parentPath: '', name: 'z');
      await ops.createNote(parentPath: 'a', name: 'b');
      await ops.createNote(parentPath: 'z', name: 'b');
      await ops.createNote(
        parentPath: '',
        name: 'N',
        content: '[[a/b]] and [[b]]\n',
      );

      await ops.rename('a/b.md', 'c');
      await ops.linkQuestion;

      expect(
        await ops.readNote('N.md'),
        '[[a/c]] and [[b]]\n',
        reason: '`[[b]]` named both notes, and still names the other one',
      );
    });

    test('the links of a note that moved with its target still follow '
        '(#919)', () async {
      await ops.createFolder(parentPath: '', name: 'Docs');
      await ops.createNote(parentPath: 'Docs', name: 'b');
      await ops.createNote(
        parentPath: 'Docs',
        name: 'N',
        content: '[x](b.md) and [[Docs/b]]\n',
      );

      await ops.rename('Docs', 'Books');
      await ops.linkQuestion;

      expect(await ops.readNote('Books/N.md'), '[x](b.md) and [[Books/b]]\n');
    });

    test('renaming a folder follows in every link into its subtree', () async {
      await ops.createFolder(parentPath: '', name: 'Docs');
      await ops.createNote(parentPath: 'Docs', name: 'Note');
      await ops.createNote(
        parentPath: '',
        name: 'Ref',
        content: '[[Docs/Note]] and [x](Docs/Note.md) and [[Note]]\n',
      );
      await ops.rename('Docs', 'Books');
      await ops.linkQuestion;
      expect(
        await ops.readNote('Ref.md'),
        '[[Books/Note]] and [x](Books/Note.md) and [[Note]]\n',
      );
    });

    test('renaming a folder follows in the embeds into it (#507)', () async {
      // Attachments are cited as embeds, not links; the index keeps an edge
      // for them so the note is found and the reference carried.
      await ops.createFolder(parentPath: '', name: 'assets');
      File(p.join(root.path, 'assets', 'pic.png')).writeAsStringSync('img');
      File(p.join(root.path, 'Ref.md'))
          .writeAsStringSync('![[assets/pic.png]] and ![p](assets/pic.png)\n');
      await indexer.fullScan(root.path);

      await ops.rename('assets', 'media');
      await ops.linkQuestion;

      expect(
        await ops.readNote('Ref.md'),
        '![[media/pic.png]] and ![p](media/pic.png)\n',
        reason: 'both embed forms follow the folder',
      );
    });

    test(
      'an embed gets its edge on the save path, not a full scan (#507)',
      () async {
        // `createNote` indexes through the direct path (`applyEvents`), not the
        // deferred full scan: an embed has to resolve there too, or the next
        // save of a note with an embed drops the edge the move reads.
        await ops.createNote(parentPath: '', name: 'Old');
        await ops.createNote(
          parentPath: '',
          name: 'Ref',
          content: '![[Old]]\n',
        );

        await ops.rename('Old.md', 'New');
        await ops.linkQuestion;

        expect(await ops.readNote('Ref.md'), '![[New]]\n');
      },
    );
  });

  group('pin (T-M4-04)', () {
    test('pinning writes the key into the note and the index', () async {
      await ops.createNote(parentPath: '', name: 'Note', content: 'body\n');

      final row = await ops.setPinned('Note.md', pinned: true);

      expect(row.pinned, isTrue);
      expect(
        File(p.join(root.path, 'Note.md')).readAsStringSync(),
        '---\npinned: true\n---\n\nbody\n',
      );
      expect((await dao.find('Note.md'))!.pinned, isTrue);
    });

    test('pinning keeps the rest of an existing block', () async {
      await ops.createNote(
        parentPath: '',
        name: 'Note',
        content: '---\ntitle: Real\ntags: [a]\n---\nbody\n',
      );

      await ops.setPinned('Note.md', pinned: true);

      expect(
        File(p.join(root.path, 'Note.md')).readAsStringSync(),
        '---\ntitle: Real\ntags: [a]\npinned: true\n---\nbody\n',
      );
    });

    test('unpinning takes the key back out, block and all', () async {
      await ops.createNote(parentPath: '', name: 'Note', content: 'body\n');
      await ops.setPinned('Note.md', pinned: true);

      final row = await ops.setPinned('Note.md', pinned: false);

      expect(row.pinned, isFalse);
      expect(File(p.join(root.path, 'Note.md')).readAsStringSync(), 'body\n');
      expect((await dao.find('Note.md'))!.pinned, isFalse);
    });

    test('the pin is on the row before the note is read back', () async {
      // Unpinning the 247 MB stress note waited for the whole note to be
      // read back into the index, 15 to 34 s on a phone, and the app was
      // closed before it ended: the tree kept the pin (2026-09-24). The pin
      // is recorded from the head the edit wrote; the rest follows as a
      // save's does, once the note is quiet — past 2 MB, seconds later.
      final body = '${'word ' * 600000}\n';
      await ops.createNote(parentPath: '', name: 'Big', content: body);
      final before = (await dao.find('Big.md'))!;

      final row = await ops.setPinned('Big.md', pinned: true);

      expect(row.pinned, isTrue);
      expect(row.sha256, before.sha256, reason: 'the note was not read');
      expect(
        await ftsBodyHas(row.id, 'pinned'),
        isFalse,
        reason: 'the full-text row is the one read before the pin',
      );

      await ops.writer.indexed;
      final after = (await dao.find('Big.md'))!;
      final bytes = File(p.join(root.path, 'Big.md')).readAsBytesSync();
      expect(after.sha256, sha256.convert(bytes).toString());
      expect(after.size, bytes.length);
      expect(after.pinned, isTrue);
      expect(await ftsBodyHas(row.id, 'pinned'), isTrue);
    });

    test('unpinning clears the fields the block held', () async {
      await ops.createNote(
        parentPath: '',
        name: 'Note',
        content: '---\npinned: true\n---\nbody\n',
      );

      await ops.setPinned('Note.md', pinned: false);

      final row = (await dao.find('Note.md'))!;
      expect(row.pinned, isFalse);
      final fields = await db.select(db.frontmatterFields).get();
      expect(fields.where((f) => f.noteId == row.id), isEmpty);
    });

    test('pinning an already pinned note rewrites nothing', () async {
      await ops.createNote(
        parentPath: '',
        name: 'Note',
        content: '---\npinned: true\n---\nbody\n',
      );
      final before = File(p.join(root.path, 'Note.md')).lastModifiedSync();

      await ops.setPinned('Note.md', pinned: true);

      expect(
        File(p.join(root.path, 'Note.md')).lastModifiedSync(),
        before,
        reason: 'the file was already in the wanted state',
      );
    });

    test('only Markdown notes can be pinned', () async {
      // The pin is a frontmatter key. Pinning a `todo.txt` wrote a YAML
      // block into a file that has no such thing, and the Todo tab then
      // read its three lines as tasks (user, 2026-09-09).
      File(p.join(root.path, 'todo.txt')).writeAsStringSync('task\n');
      await indexer.fullScan(root.path);

      await expectLater(
        () => ops.setPinned('todo.txt', pinned: true),
        throwsArgumentError,
      );
      expect(File(p.join(root.path, 'todo.txt')).readAsStringSync(), 'task\n');
    });

    test('unpinning is allowed on any file, so a stray block can go', () async {
      // A pin written before that rule existed has to be removable.
      File(p.join(root.path, 'todo.txt'))
          .writeAsStringSync('---\npinned: true\n---\n\ntask\n');
      await indexer.fullScan(root.path);

      await ops.setPinned('todo.txt', pinned: false);

      expect(File(p.join(root.path, 'todo.txt')).readAsStringSync(), 'task\n');
    });

    test('a folder cannot be pinned', () async {
      await ops.createFolder(parentPath: '', name: 'Folder');
      expect(() => ops.setPinned('Folder', pinned: true), throwsArgumentError);
    });
  });

  group('delete (trash on by default)', () {
    test('moves the note into .trash with a manifest entry', () async {
      await ops.createNote(parentPath: '', name: 'Gone');
      await ops.delete('Gone.md');
      expect(File(p.join(root.path, 'Gone.md')).existsSync(), isFalse);
      expect(File(p.join(root.path, '.trash/Gone.md')).existsSync(), isTrue);
      final items = await ops.trashItems();
      expect(items, hasLength(1));
      expect(items.first.name, 'Gone.md');
      expect(items.first.originalPath, 'Gone.md');
    });

    test('moves a folder subtree into .trash as a directory', () async {
      await ops.createFolder(parentPath: '', name: 'Docs');
      await ops.createNote(parentPath: 'Docs', name: 'One');
      await ops.delete('Docs');
      expect(Directory(p.join(root.path, '.trash/Docs')).existsSync(), isTrue);
      expect(
        File(p.join(root.path, '.trash/Docs/One.md')).existsSync(),
        isTrue,
      );
      expect(await dao.find('Docs'), isNull);
    });

    test('trash name collisions are timestamped', () async {
      await ops.createNote(parentPath: '', name: 'Dup');
      await ops.delete('Dup.md');
      await ops.createNote(parentPath: '', name: 'Dup');
      await ops.delete('Dup.md');
      final items = await ops.trashItems();
      expect(items, hasLength(2));
      final names = items.map((i) => i.name).toSet();
      expect(names, isNot({'Dup.md'}));
    });

    test(
      'deletes of one name inside a second keep every copy (#335)',
      () async {
        for (final body in ['one', 'two', 'three']) {
          await ops.createNote(parentPath: '', name: 'Dup');
          File(p.join(root.path, 'Dup.md')).writeAsStringSync(body);
          await ops.delete('Dup.md');
        }

        final copies = Directory(p.join(root.path, '.trash'))
            .listSync()
            .whereType<File>()
            .where((file) => !p.basename(file.path).startsWith('.'))
            .map((file) => file.readAsStringSync())
            .toSet();
        expect(copies, {
          'one',
          'two',
          'three',
        }, reason: 'no delete replaced a copy already in the trash');
        final items = await ops.trashItems();
        expect(items, hasLength(3));
        expect(
          items.map((item) => item.name).toSet(),
          hasLength(3),
          reason: 'and each of them has a name of its own',
        );
      },
    );
  });

  group('restore', () {
    test('restores a note to its original location', () async {
      await ops.createNote(parentPath: '', name: 'Gone');
      await ops.delete('Gone.md');
      final item = (await ops.trashItems()).single;
      final restored = await ops.restoreTrash(item.name);
      expect(restored.path, 'Gone.md');
      expect(File(p.join(root.path, 'Gone.md')).existsSync(), isTrue);
      expect(await ops.trashItems(), isEmpty);
    });

    test('restores a folder with its contents reindexed', () async {
      await ops.createFolder(parentPath: '', name: 'Docs');
      await ops.createNote(parentPath: 'Docs', name: 'One');
      await ops.delete('Docs');
      final item = (await ops.trashItems()).single;
      final restored = await ops.restoreTrash(item.name);
      expect(restored.path, 'Docs');
      expect(File(p.join(root.path, 'Docs/One.md')).existsSync(), isTrue);
      expect(await dao.find('Docs/One.md'), isNotNull);
    });

    test('falls back to the root when the original parent is gone', () async {
      await ops.createFolder(parentPath: '', name: 'Docs');
      await ops.createNote(parentPath: 'Docs', name: 'One');
      await ops.delete('Docs/One.md'); // → .trash/One.md
      await ops.delete('Docs'); // its original parent → .trash/Docs
      final item = (await ops.trashItems()).firstWhere(
        (i) => i.name == 'One.md',
      );
      final restored = await ops.restoreTrash(item.name);
      expect(restored.path, 'One.md');
      expect(await dao.find('One.md'), isNotNull);
      expect(File(p.join(root.path, 'One.md')).existsSync(), isTrue);
    });

    test('throws for unmanaged trash names', () async {
      await expectLater(
        () => ops.restoreTrash('not-managed.md'),
        throwsStateError,
      );
    });

    test('restores a timestamped note under its original name', () async {
      await ops.createNote(parentPath: '', name: 'Dup');
      await ops.delete('Dup.md');
      await ops.createNote(parentPath: '', name: 'Dup');
      await ops.delete('Dup.md');
      final items = await ops.trashItems();
      final plain = items.firstWhere((i) => i.name == 'Dup.md');
      final timestamped = items.firstWhere((i) => i.name != 'Dup.md');

      await ops.restoreTrash(plain.name);
      await ops.restoreTrash(timestamped.name);

      // Both come back under the original name, the second uniquified.
      expect(await dao.find('Dup.md'), isNotNull);
      expect(await dao.find('Dup_1.md'), isNotNull);
    });

    test('restores a dotted folder name whole', () async {
      await ops.createFolder(parentPath: '', name: 'v1.2 notes');
      await ops.createNote(parentPath: 'v1.2 notes', name: 'One');
      await ops.delete('v1.2 notes');
      final item = (await ops.trashItems()).single;

      final restored = await ops.restoreTrash(item.name);

      expect(restored.path, 'v1.2 notes');
      expect(await dao.find('v1.2 notes'), isNotNull);
      expect(await dao.find('v1.2 notes/One.md'), isNotNull);
    });
  });

  group('many at once', () {
    Future<void> three() async {
      await ops.createFolder(parentPath: '', name: 'One');
      await ops.createFolder(parentPath: '', name: 'Two');
      await ops.createNote(parentPath: 'One', name: 'Same');
      await ops.createNote(parentPath: 'Two', name: 'Same');
      await ops.createFolder(parentPath: '', name: 'Docs');
      await ops.createNote(parentPath: 'Docs', name: 'Inner');
    }

    test('all go to the trash in one change of the index', () async {
      await three();
      final changes = <Object>[];
      indexer.onChanged = changes.add;

      final failed = await ops.deleteAll([
        'One/Same.md',
        'Two/Same.md',
        'Docs',
      ]);

      expect(failed, isEmpty);
      expect(changes, hasLength(1), reason: 'the tree is drawn once');
      final items = await ops.trashItems();
      expect(items.map((item) => item.originalPath), {
        'One/Same.md',
        'Two/Same.md',
        'Docs',
      });
      expect(items.map((item) => item.name).toSet(), hasLength(3));
      expect(await dao.find('Docs/Inner.md'), isNull);
      for (final item in items) {
        await ops.restoreTrash(item.name);
      }
      expect(File(p.join(root.path, 'Docs', 'Inner.md')).existsSync(), isTrue);
      expect(File(p.join(root.path, 'Two', 'Same.md')).existsSync(), isTrue);
    });

    test('one that will not go is told and stops no other', () async {
      await three();
      // On disk, unknown to the index; and one neither has any more.
      File(p.join(root.path, 'Stray.md')).writeAsStringSync('');

      final failed = await ops.deleteAll([
        'One/Same.md',
        'Stray.md',
        'Never.md',
        'Docs',
      ]);

      expect(failed.keys, ['Stray.md']);
      expect((await ops.trashItems()).map((item) => item.originalPath), {
        'One/Same.md',
        'Docs',
      });
    });

    test('more than one step of them all go', () async {
      for (var i = 0; i < 230; i++) {
        File(p.join(root.path, 'Page $i.html')).writeAsStringSync('$i');
      }
      await indexer.fullScan(root.path);

      final failed = await ops.deleteAll([
        for (var i = 0; i < 230; i++) 'Page $i.html',
      ]);

      expect(failed, isEmpty);
      expect(await ops.trashItems(), hasLength(230));
      expect(await dao.find('Page 229.html'), isNull);
    });

    test('with the trash off they are gone, folders too', () async {
      await three();
      await ops.setTrashEnabled(enabled: false);

      expect(await ops.deleteAll(['One/Same.md', 'Docs']), isEmpty);

      expect(File(p.join(root.path, 'One', 'Same.md')).existsSync(), isFalse);
      expect(Directory(p.join(root.path, 'Docs')).existsSync(), isFalse);
      expect(Directory(p.join(root.path, '.trash')).existsSync(), isFalse);
    });

    test('all come back in one change of the index', () async {
      await three();
      await ops.deleteAll(['One/Same.md', 'Two/Same.md', 'Docs']);
      // Its folder is gone, and its name is taken at the root.
      Directory(p.join(root.path, 'Two')).deleteSync();
      await ops.createNote(parentPath: '', name: 'Same');
      final names = [for (final item in await ops.trashItems()) item.name];
      final changes = <Object>[];
      indexer.onChanged = changes.add;

      final failed = await ops.restoreAllTrash([...names, 'Unknown']);

      expect(failed.keys, ['Unknown']);
      expect(changes, hasLength(1), reason: 'the tree is drawn once');
      expect(await ops.trashItems(), isEmpty);
      expect(await dao.find('One/Same.md'), isNotNull);
      expect(await dao.find('Docs/Inner.md'), isNotNull);
      final atRoot = [
        for (final entry in root.listSync().whereType<File>())
          p.basename(entry.path),
      ];
      expect(atRoot, hasLength(2), reason: 'Same.md and the one restored');
    });

    test('the trash lets go of the ones named, the others stay', () async {
      await three();
      await ops.deleteAll(['One/Same.md', 'Two/Same.md', 'Docs']);

      final failed = await ops.deleteAllTrash(['Same.md', 'Docs', 'Unknown']);

      expect(failed.keys, ['Unknown']);
      expect((await ops.trashItems()).single.originalPath, 'Two/Same.md');
    });
  });

  group('trash management', () {
    test('deleteTrashPermanently removes the manifest item and disk', () async {
      await ops.createNote(parentPath: '', name: 'Gone');
      await ops.delete('Gone.md');
      final item = (await ops.trashItems()).single;
      await ops.deleteTrashPermanently(item.name);
      expect(await ops.trashItems(), isEmpty);
      expect(File(p.join(root.path, '.trash/Gone.md')).existsSync(), isFalse);
    });

    test('emptyTrash removes every item', () async {
      await ops.createNote(parentPath: '', name: 'A');
      await ops.createNote(parentPath: '', name: 'B');
      await ops.delete('A.md');
      await ops.delete('B.md');
      await ops.emptyTrash();
      expect(await ops.trashItems(), isEmpty);
      expect(File(p.join(root.path, '.trash/A.md')).existsSync(), isFalse);
      expect(File(p.join(root.path, '.trash/B.md')).existsSync(), isFalse);
    });

    test(
      'a corrupt manifest entry is skipped, the rest still listed',
      () async {
        await ops.createNote(parentPath: '', name: 'A');
        await ops.createNote(parentPath: '', name: 'B');
        await ops.delete('A.md');
        await ops.delete('B.md');
        final manifestFile = File(
          p.join(root.path, '.trash/${NoteOps.manifestFileName}'),
        );
        final raw =
            jsonDecode(manifestFile.readAsStringSync()) as Map<String, dynamic>;
        raw['A.md'] = <String, dynamic>{'originalPath': 'A.md'};
        manifestFile.writeAsStringSync(jsonEncode(raw));

        final items = await ops.trashItems();

        expect(items.map((i) => i.name).toList(), ['B.md']);
      },
    );

    test('a non-JSON manifest file yields an empty listing', () async {
      await ops.createNote(parentPath: '', name: 'A');
      await ops.delete('A.md');
      File(p.join(root.path, '.trash/${NoteOps.manifestFileName}'))
          .writeAsStringSync('{not json');

      expect(await ops.trashItems(), isEmpty);
    });

    test('writing the manifest prunes items that left the trash', () async {
      await ops.createNote(parentPath: '', name: 'A');
      await ops.createNote(parentPath: '', name: 'B');
      await ops.delete('A.md');
      await ops.delete('B.md');
      // Something removes an item without going through the ops.
      File(p.join(root.path, '.trash/A.md')).deleteSync();

      // The next manifest write (another delete) drops the stale entry.
      await ops.createNote(parentPath: '', name: 'C');
      await ops.delete('C.md');

      final manifestFile = File(
        p.join(root.path, '.trash/${NoteOps.manifestFileName}'),
      );
      final raw =
          jsonDecode(manifestFile.readAsStringSync()) as Map<String, dynamic>;
      expect(raw.keys, {'B.md', 'C.md'});
    });

    test('emptyTrash removes items Niman never put there', () async {
      await ops.createNote(parentPath: '', name: 'A');
      await ops.delete('A.md');
      // A user moved these into .trash/ by hand: none is in the manifest.
      final foreign = File(p.join(root.path, '.trash/foreign.txt'))
        ..writeAsStringSync('mine');
      Directory(p.join(root.path, '.trash/foreign_folder/inner'))
          .createSync(recursive: true);

      await ops.emptyTrash();

      expect(await ops.trashItems(), isEmpty);
      expect(foreign.existsSync(), isFalse);
      expect(
        Directory(p.join(root.path, '.trash/foreign_folder')).existsSync(),
        isFalse,
      );
      expect(
        jsonDecode(
          File(p.join(root.path, '.trash/${NoteOps.manifestFileName}'))
              .readAsStringSync(),
        ),
        isEmpty,
      );
    });
  });

  group('trash toggle', () {
    test('delete hard-deletes when the toggle is off', () async {
      await ops.createNote(parentPath: '', name: 'Gone');
      await ops.setTrashEnabled(enabled: false);
      await ops.delete('Gone.md');
      expect(File(p.join(root.path, 'Gone.md')).existsSync(), isFalse);
      expect(Directory(p.join(root.path, '.trash')).existsSync(), isFalse);
    });

    test('the toggle persists in the library folder', () async {
      await ops.setTrashEnabled(enabled: false);
      final fresh = NoteOps(
        root: root.path,
        db: db,
        indexer: indexer,
        config: LibraryConfigRepo(root.path),
      );
      expect(await fresh.trashEnabled, isFalse);
      // It is the library's own settings file that holds it, not a row
      // in the app database (T-ML-02).
      final config = await LibraryConfigStore(root.path).read();
      expect(config.trashEnabled, isFalse);
    });
  });

  group('quick note', () {
    test('defaults to null, the built-in Quick note.md at the root', () async {
      expect(await ops.quickNotePath, isNull);
    });

    test('the chosen path persists across ops instances', () async {
      await ops.setQuickNotePath(path: 'Inbox/Scratch.md');
      final fresh = NoteOps(
        root: root.path,
        db: db,
        indexer: indexer,
        config: LibraryConfigRepo(root.path),
      );
      expect(await fresh.quickNotePath, 'Inbox/Scratch.md');
    });

    test('clearing restores the default', () async {
      await ops.setQuickNotePath(path: 'Inbox/Scratch.md');
      await ops.setQuickNotePath(path: null);
      expect(await ops.quickNotePath, isNull);
    });
  });

  group('capture folder', () {
    test('defaults to Clippings', () async {
      expect(await ops.captureFolder, 'Clippings');
    });

    test('the chosen folder persists across ops instances, sanitized '
        'into the library settings file', () async {
      await ops.setCaptureFolder(folder: '/Web/Articles/');
      final fresh = NoteOps(
        root: root.path,
        db: db,
        indexer: indexer,
        config: LibraryConfigRepo(root.path),
      );
      expect(await fresh.captureFolder, 'Web/Articles');
      final settings = File(p.join(root.path, '.niman', 'settings.json'));
      final json = jsonDecode(await settings.readAsString()) as Map;
      expect(json['captureFolder'], 'Web/Articles');
    });

    test('an empty folder falls back to the default', () async {
      await ops.setCaptureFolder(folder: 'Web');
      await ops.setCaptureFolder(folder: '  ');
      expect(await ops.captureFolder, 'Clippings');
    });
  });
}

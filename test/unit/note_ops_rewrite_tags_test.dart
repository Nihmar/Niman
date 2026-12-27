// Renaming a tag across the library (#1459): the notes come from the tag
// index, are rewritten through the writer, and the index and the history
// follow.
import 'dart:async';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/settings/library_config_repo.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/db/indexer.dart';
import 'package:niman/src/history/history_manifest.dart';
import 'package:niman/src/library/note_ops.dart';
import 'package:niman/src/search/tag_rename.dart';
import 'package:niman/src/search/tag_repo.dart';
import 'package:path/path.dart' as p;

void main() {
  late Directory root;
  late Directory dbDir;
  late IndexDatabase db;
  late NoteOps ops;
  late TagRepo tags;

  setUp(() async {
    root = await Directory.current.createTemp('niman_tag_rename_');
    dbDir = await Directory.current.createTemp('niman_tag_rename_db_');
    db = IndexDatabase(NativeDatabase(File(p.join(dbDir.path, 'test.sqlite'))));
    addTearDown(db.close);
    ops = NoteOps(
      root: root.path,
      db: db,
      indexer: Indexer(db),
      config: LibraryConfigRepo(root.path),
    );
    tags = TagRepo(db);
  });

  tearDown(() async {
    await ops.writer.indexed;
    await root.delete(recursive: true);
    await dbDir.delete(recursive: true);
  });

  Future<void> seed() async {
    await ops.createNote(
      parentPath: '',
      name: 'A',
      content: '---\ntags: [work, x]\n---\n\nText #work/plans here.\n',
    );
    await ops.createNote(parentPath: '', name: 'B', content: 'Only #work.\n');
    await ops.createNote(parentPath: '', name: 'C', content: 'No #workshop.\n');
    await ops.createNote(parentPath: '', name: 'D', content: 'Nothing.\n');
    await ops.writer.indexed;
  }

  test('the index names the notes of a tag and the tags under it', () async {
    await seed();
    expect(await tags.pathsUnderTag('work'), ['A.md', 'B.md']);
    expect(await tags.pathsUnderTag('work/plans'), ['A.md']);
    expect(await tags.pathsUnderTag('none'), isEmpty);
  });

  test('a rename rewrites the notes, the index and the history', () async {
    await seed();
    final paths = await tags.pathsUnderTag('work');
    final seen = <(int, int)>[];
    final report = await ops.rewriteNotes(
      paths,
      (path, text) => renameTagInFileOffIsolate(path, text, 'work', 'job'),
      onProgress: (done, total) => seen.add((done, total)),
    );
    await ops.writer.indexed;
    expect(report.changed, 2);
    expect(report.failed, isEmpty);
    expect(seen.last, (2, 2));
    expect(
      await ops.readNote('A.md'),
      '---\ntags: [job, x]\n---\n\nText #job/plans here.\n',
    );
    expect(await ops.readNote('B.md'), 'Only #job.\n');
    expect(await ops.readNote('C.md'), 'No #workshop.\n');
    expect(await tags.pathsUnderTag('work'), isEmpty);
    expect(await tags.pathsUnderTag('job'), ['A.md', 'B.md']);
    final counts = {for (final c in await tags.tagCounts()) c.name: c.count};
    expect(counts['job'], 2);
    expect(counts['job/plans'], 1);
    expect(counts.containsKey('work'), isFalse);
    // The text a rewrite replaced is kept: undoable note by note.
    final history = await ops.noteHistory('B.md');
    expect(
      history.versions.map((v) => v.reason),
      contains(HistoryReason.replace),
    );
    expect(
      await ops.readNoteVersion('B.md', history.versions.last.number),
      'Only #work.\n',
    );
  });

  test('a merge into an existing tag leaves the one tag', () async {
    await seed();
    await ops.createNote(parentPath: '', name: 'E', content: 'Has #job.\n');
    await ops.writer.indexed;
    await ops.rewriteNotes(
      await tags.pathsUnderTag('work'),
      (path, text) => renameTagInFileOffIsolate(path, text, 'work', 'job'),
    );
    await ops.writer.indexed;
    expect(await tags.pathsUnderTag('job'), ['A.md', 'B.md', 'E.md']);
  });

  test('a note that cannot be read is reported and the rest go on', () async {
    await seed();
    final report = await ops.rewriteNotes([
      'Gone.md',
      'B.md',
    ], (path, text) => renameTagInFileOffIsolate(path, text, 'work', 'job'));
    expect(report.changed, 1);
    expect(report.failed, ['Gone.md']);
    expect(await ops.readNote('B.md'), 'Only #job.\n');
  });

  test('the open notes are saved before each is read', () async {
    await seed();
    var flushes = 0;
    await ops.rewriteNotes(
      ['A.md', 'B.md'],
      (path, text) => renameTagInFileOffIsolate(path, text, 'work', 'job'),
      flushOpen: () async => flushes++,
    );
    expect(flushes, 2);
  });

  test('the notes of a turn are rewritten together', () async {
    await seed();
    var asked = 0;
    final both = Completer<void>();
    final report = await ops
        .rewriteNotes(['A.md', 'B.md'], (path, text) async {
          if (++asked == 2) both.complete();
          await both.future;
          return '$text$path\n';
        })
        .timeout(const Duration(seconds: 30));
    expect(report.changed, 2);
    expect(await ops.readNote('A.md'), endsWith('A.md\n'));
    expect(await ops.readNote('B.md'), 'Only #work.\nB.md\n');
  });

  test('an edit saved while a note is rewritten is kept (#1647)', () async {
    await seed();
    final edited = Completer<void>();
    final report = await ops.rewriteNotes(['B.md'], (path, text) async {
      if (!edited.isCompleted) {
        await ops.saveNote(path, 'Only #work, edited.\n', editSession: 1);
        edited.complete();
      }
      return await renameTagInFileOffIsolate(path, text, 'work', 'job');
    });
    expect(edited.isCompleted, isTrue);
    expect(report.changed, 1);
    expect(report.failed, isEmpty);
    expect(await ops.readNote('B.md'), 'Only #job, edited.\n');
  });
}

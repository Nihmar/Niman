// "Keep this version" (#1467): the note's text now, kept under a name that
// rotation never drops until it is released.
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/settings/library_config_repo.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/db/indexer.dart';
import 'package:niman/src/history/history_manifest.dart';
import 'package:niman/src/library/note_ops.dart';
import 'package:path/path.dart' as p;

void main() {
  late Directory root;
  late Directory dbDir;
  late IndexDatabase db;
  late NoteOps ops;

  setUp(() async {
    root = await Directory.current.createTemp('niman_keep_');
    dbDir = await Directory.current.createTemp('niman_keep_db_');
    db = IndexDatabase(NativeDatabase(File(p.join(dbDir.path, 'test.sqlite'))));
    addTearDown(db.close);
    final config = LibraryConfigRepo(root.path);
    await config.update((c) => c.copyWith(historyVersions: 2));
    ops = NoteOps(
      root: root.path,
      db: db,
      indexer: Indexer(db),
      config: config,
    );
    await ops.createNote(parentPath: '', name: 'Plan', content: 'one\n');
    await ops.writer.indexed;
  });

  tearDown(() async {
    await ops.writer.indexed;
    await root.delete(recursive: true);
    await dbDir.delete(recursive: true);
  });

  test('the text now is kept as a version under the name', () async {
    final name = await ops.keepNoteVersion('Plan.md', 'First draft');
    expect(name, 'First draft');
    final manifest = await ops.noteHistory('Plan.md');
    final kept = manifest.keptNames;
    expect(kept.length, 1);
    final number = kept.keys.single;
    expect(kept[number], ['First draft']);
    expect(manifest.version(number)!.reason, HistoryReason.kept);
    expect(await ops.readNoteVersion('Plan.md', number), 'one\n');
  });

  test('a name in use is made unique, one version may have two', () async {
    expect(await ops.keepNoteVersion('Plan.md', 'Draft'), 'Draft');
    expect(await ops.keepNoteVersion('Plan.md', 'Draft'), 'Draft 2');
    final manifest = await ops.noteHistory('Plan.md');
    // The same text twice is one version, kept under both names.
    expect(manifest.versions.length, 1);
    expect(manifest.keptNames.values.single, ['Draft', 'Draft 2']);
  });

  test('rotation never drops it, until it is released', () async {
    await ops.keepNoteVersion('Plan.md', 'Keep me');
    final number = (await ops.noteHistory('Plan.md')).keptNames.keys.single;
    // More saves than the library's limit (2), each its own version.
    for (var i = 2; i <= 8; i++) {
      await ops.writer.save(
        'Plan.md',
        'text $i\n',
        forced: HistoryReason.interval,
      );
    }
    var manifest = await ops.noteHistory('Plan.md');
    expect(manifest.version(number), isNotNull);
    expect(await ops.readNoteVersion('Plan.md', number), 'one\n');
    expect(
      manifest.versions.where((v) => !manifest.isPinned(v.number)).length,
      lessThanOrEqualTo(2),
    );

    await ops.releaseKeptVersion('Plan.md', 'Keep me');
    manifest = await ops.noteHistory('Plan.md');
    expect(manifest.keptNames, isEmpty);
    expect(manifest.version(number), isNull, reason: 'it rotates now');
  });

  test('a kept version follows its note when it is renamed', () async {
    await ops.keepNoteVersion('Plan.md', 'Before');
    await ops.rename('Plan.md', 'Roadmap');
    await ops.linkQuestion;
    final manifest = await ops.noteHistory('Roadmap.md');
    expect(manifest.keptNames.values.single, ['Before']);
  });
}

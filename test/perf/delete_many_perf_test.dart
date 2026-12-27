// The 2026-12-26 desktop log: a selection of files deleted at four or five a
// second. Each one read, listed and wrote the whole trash manifest again, and
// had the tree drawn again. `deleteAll` does both once for many files, and
// `restoreAllTrash` on their way back.
//
// Every run asserts what does not depend on the machine: the tree is told
// once per step, not once per file. The time is printed, and held to the
// design's bar by `NIMAN_PERF=1 flutter test
// test/perf/delete_many_perf_test.dart`.
// The numbers are what a perf run is read for.
// ignore_for_file: avoid_print
// A loaded CI runner takes some twenty seconds over what is measured and what
// is not: the ceiling only says it never came.
@Timeout(Duration(minutes: 5))
library;

import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/settings/library_config_repo.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/db/indexer.dart';
import 'package:niman/src/library/note_ops.dart';
import 'package:path/path.dart' as p;

final bool _referenceHost = Platform.environment['NIMAN_PERF'] == '1';

const _files = 1000;
const _held = 5000;

void main() {
  test(
    '$_files files go to a trash of $_held, come back, and are emptied',
    () async {
      final root = await Directory.systemTemp.createTemp('niman_del_');
      final dbDir = await Directory.systemTemp.createTemp('niman_del_db_');
      final db = IndexDatabase(
        NativeDatabase.createInBackground(
          File(p.join(dbDir.path, 'test.sqlite')),
        ),
      );
      addTearDown(() async {
        await db.close();
        await root.delete(recursive: true);
        await dbDir.delete(recursive: true);
      });
      final indexer = Indexer(db);
      final ops = NoteOps(
        root: root.path,
        db: db,
        indexer: indexer,
        config: LibraryConfigRepo(root.path),
      );
      final folder = await Directory(p.join(root.path, 'Attachments')).create();
      for (var i = 0; i < _files; i++) {
        File(p.join(folder.path, 'Book $i.html')).writeAsStringSync('$i');
      }
      final trash = await Directory(p.join(root.path, '.trash')).create();
      for (var i = 0; i < _held; i++) {
        File(p.join(trash.path, 'Old $i.html')).createSync();
      }
      await File(p.join(trash.path, NoteOps.manifestFileName)).writeAsString(
        jsonEncode({
          for (var i = 0; i < _held; i++)
            'Old $i.html': {'originalPath': 'Old $i.html', 'deletedAt': i},
        }),
      );
      await indexer.fullScan(root.path);
      var draws = 0;
      indexer.onChanged = (_) => draws++;

      final clock = Stopwatch()..start();
      final failed = await ops.deleteAll([
        for (var i = 0; i < _files; i++) 'Attachments/Book $i.html',
      ]);
      final deleted = clock.elapsedMilliseconds;
      final deleteDraws = draws;
      final names = [
        for (final item in await ops.trashItems())
          if (item.originalPath.startsWith('Attachments/')) item.name,
      ];
      expect(names, hasLength(_files));
      draws = 0;
      clock.reset();
      final kept = await ops.restoreAllTrash(names);
      final restored = clock.elapsedMilliseconds;
      expect(kept, isEmpty);
      expect(folder.listSync(), hasLength(_files));
      expect(draws, lessThanOrEqualTo(10));
      await ops.deleteAll([
        for (var i = 0; i < _files; i++) 'Attachments/Book $i.html',
      ]);
      clock.reset();
      await ops.emptyTrash();
      final emptied = clock.elapsedMilliseconds;

      print(
        'deleted $_files in $deleted ms ($deleteDraws draws of the tree), '
        'restored them in $restored ms ($draws draws), '
        'emptied ${_files + _held} in $emptied ms; '
        'bar: ${_referenceHost ? '3000 ms each' : 'none'}',
      );
      expect(failed, isEmpty);
      expect(deleteDraws, lessThanOrEqualTo(10));
      if (!_referenceHost) return;
      expect(deleted, lessThan(3000));
      expect(restored, lessThan(3000));
      expect(emptied, lessThan(3000));
    },
  );
}

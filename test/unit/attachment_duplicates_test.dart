// The search for identical files (#1582): candidates by length off the index,
// the ends and then the whole of them read off this isolate.
import 'dart:io';

import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/attachments/duplicates/duplicate_candidates.dart';
import 'package:niman/src/attachments/duplicates/duplicate_finder.dart';
import 'package:niman/src/attachments/duplicates/duplicate_report.dart';
import 'package:niman/src/attachments/duplicates/duplicate_stop.dart';
import 'package:niman/src/core/file_holds.dart';
import 'package:niman/src/db/attachments_table.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/db/indexer.dart';
import 'package:path/path.dart' as p;

void main() {
  late Directory root;
  late IndexDatabase db;
  late FileHolds holds;
  late DuplicateFinder finder;

  setUp(() async {
    root = await Directory.current.createTemp('niman_duplicates_');
    db = IndexDatabase(NativeDatabase.memory());
    holds = FileHolds();
    finder = DuplicateFinder(root: root.path, db: db, holds: holds);
  });

  tearDown(() async {
    await db.close();
    await root.delete(recursive: true);
  });

  File file(String path) => File(p.joinAll([root.path, ...path.split('/')]));

  Future<void> write(String path, List<int> bytes, {int? age}) async {
    final target = file(path);
    await target.parent.create(recursive: true);
    await target.writeAsBytes(bytes);
    if (age != null) {
      await target.setLastModified(
        DateTime(2026).subtract(Duration(days: age)),
      );
    }
  }

  Future<void> scan() async {
    await Indexer(db).fullScan(root.path);
    await ensureAttachments(db);
  }

  List<List<String>> pathsOf(DuplicateReport report) => [
    for (final group in report.groups)
      [for (final file in group.files) file.path],
  ];

  Uint8List filled(int length, int byte) =>
      Uint8List(length)..fillRange(0, length, byte);

  test('identical files are grouped, what frees the most first', () async {
    await write('a.png', filled(100, 1));
    await write('Sub/b.png', filled(100, 1));
    await write('c.png', filled(100, 2));
    await write('d.pdf', filled(500, 3));
    await write('Sub/e.pdf', filled(500, 3));
    await write('Sub/f.pdf', filled(500, 3));
    await write('alone.png', filled(7, 4));
    await write('empty.png', const []);
    await write('empty2.png', const []);
    await scan();
    final report = await finder.find();
    expect(
      [for (final paths in pathsOf(report)) paths.toSet()],
      [
        {'d.pdf', 'Sub/e.pdf', 'Sub/f.pdf'},
        {'a.png', 'Sub/b.png'},
      ],
    );
    expect(report.groups.first.size, 500);
    expect(report.groups.first.gain, 1000);
    expect(report.gain, 1100);
    expect(report.unread, 0);
    expect(report.partial, isFalse);
  });

  test('books are files like any other, in whatever folder', () async {
    await write('Books/Ann/Dune.epub', filled(300, 1));
    await write('Downloads/dune (1).epub', filled(300, 1));
    await scan();
    expect(
      [for (final paths in pathsOf(await finder.find())) paths.toSet()],
      [
        {'Books/Ann/Dune.epub', 'Downloads/dune (1).epub'},
      ],
    );
  });

  test('the most used is proposed, then the oldest, then the shortest '
      'path', () async {
    await write('used.png', filled(50, 1), age: 1);
    await write('old.png', filled(50, 1), age: 9);
    await write('Long/path.png', filled(50, 1), age: 5);
    await write('path.png', filled(50, 1), age: 5);
    await write('note.md', '![](used.png)\n'.codeUnits);
    await scan();
    expect(pathsOf(await finder.find()), [
      ['used.png', 'old.png', 'path.png', 'Long/path.png'],
    ]);
  });

  test('long files alike at both ends are told apart by the whole of '
      'them', () async {
    final one = filled(300 * 1024, 1);
    final other = Uint8List.fromList(one)..[150 * 1024] = 2;
    await write('a.mp4', one);
    await write('b.mp4', other);
    await write('c.mp4', one);
    await scan();
    expect(
      [for (final paths in pathsOf(await finder.find())) paths.toSet()],
      [
        {'a.mp4', 'c.mp4'},
      ],
    );
  });

  test('a second search reads only what is new', () async {
    await write('a.png', filled(100, 1), age: 3);
    await write('b.png', filled(100, 1), age: 2);
    await scan();
    await finder.find();
    expect(finder.filesRead, 2);
    await write('c.png', filled(100, 1), age: 1);
    await scan();
    expect(pathsOf(await finder.find()), [
      ['a.png', 'b.png', 'c.png'],
    ]);
    expect(finder.filesRead, 3);
    // The same length, another content: the date tells.
    await write('b.png', filled(100, 9), age: 1);
    await scan();
    expect(pathsOf(await finder.find()), [
      ['a.png', 'c.png'],
    ]);
    expect(finder.filesRead, 4);
  });

  test('a file that is gone, or not as the index has it, is left out and '
      'counted', () async {
    for (final name in ['a', 'b', 'c', 'd']) {
      await write('$name.png', filled(100, 1));
    }
    await scan();
    await file('c.png').delete();
    await write('d.png', filled(120, 1));
    final report = await finder.find();
    expect(pathsOf(report).single.toSet(), {'a.png', 'b.png'});
    expect(report.unread, 2);
    expect(report.partial, isFalse);
  });

  test('the progress runs to the number of files looked at', () async {
    for (var i = 0; i < 6; i++) {
      await write('$i.png', filled(100 + i ~/ 2, 1));
    }
    await write('alone.png', filled(9, 1));
    await scan();
    final seen = <(int, int)>[];
    await finder.find(onProgress: (done, total) => seen.add((done, total)));
    expect(seen.last, (6, 6));
  });

  test('a search stopped before it began reads nothing', () async {
    await write('a.png', filled(100, 1));
    await write('b.png', filled(100, 1));
    await scan();
    final report = await finder.find(stop: DuplicateStop()..ask());
    expect(report.partial, isTrue);
    expect(report.groups, isEmpty);
    expect(finder.filesRead, 0);
  });

  test('a search stopped half way says so, and the next one ends it', () async {
    // More than one round of reading.
    for (var i = 0; i < 70; i++) {
      await write('a$i.png', filled(100 + i, 1));
      await write('b$i.png', filled(100 + i, 1));
    }
    await scan();
    final stop = DuplicateStop();
    final report = await finder.find(
      stop: stop,
      onProgress: (_, _) => stop.ask(),
    );
    expect(report.partial, isTrue);
    expect(report.groups.length, lessThan(70));
    expect(holds.holding(root.path), isEmpty);
    final whole = await finder.find();
    expect(whole.partial, isFalse);
    expect(whole.groups, hasLength(70));
  });

  test('an operation on a file being read has it at once, and the search goes '
      'on', () async {
    await write('a.png', filled(3 << 20, 1));
    await write('b.png', filled(3 << 20, 1));
    await write('c.png', filled(3 << 20, 1));
    await scan();
    Future<void>? moved;
    final report = await finder.find(
      onProgress: (_, _) => moved ??= holds.around([
        file('c.png').path,
      ], () => file('c.png').rename(file('gone.png').path)),
    );
    await moved;
    expect(pathsOf(report).single, containsAll(['a.png', 'b.png']));
    expect(holds.holding(root.path), isEmpty);
  });

  test('two names of one file on the disk are no duplicates', () async {
    await write('a.png', filled(100, 1));
    final made = Platform.isWindows
        ? await Process.run('cmd', [
            '/c',
            'mklink',
            '/H',
            file('b.png').path,
            file('a.png').path,
          ])
        : await Process.run('ln', [file('a.png').path, file('b.png').path]);
    expect(made.exitCode, 0, reason: '${made.stderr}');
    await scan();
    expect((await finder.find()).groups, isEmpty);
    await write('c.png', filled(100, 1));
    await scan();
    expect(pathsOf(await finder.find()).single, hasLength(2));
  });

  test('the files of a length are found by the index', () async {
    await scan();
    final plan = await db
        .customSelect(
          'EXPLAIN QUERY PLAN ${DuplicateCandidates.pathsQuery}',
          variables: [Variable.withString('[100]')],
        )
        .get();
    expect([
      for (final row in plan) row.read<String>('detail'),
    ], contains(startsWith('SEARCH a USING')));
  });
}

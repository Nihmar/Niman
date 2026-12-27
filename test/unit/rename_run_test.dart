// A rename by rules on a real library: the files on disk, the links that
// named them, and everything given back.
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/settings/library_config_repo.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/db/indexer.dart';
import 'package:niman/src/library/note_ops.dart';
import 'package:niman/src/rename/rename_file.dart';
import 'package:niman/src/rename/rename_plan.dart';
import 'package:niman/src/rename/rename_recipe.dart';
import 'package:niman/src/rename/rename_rule.dart';
import 'package:niman/src/rename/rename_run.dart';
import 'package:niman/src/rename/rename_steps.dart';
import 'package:path/path.dart' as p;

void main() {
  late Directory root;
  late Directory dbDir;
  late Indexer indexer;
  late NoteOps ops;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('niman_rename_run_');
    dbDir = await Directory.systemTemp.createTemp('niman_rename_run_db_');
    final db = IndexDatabase(
      NativeDatabase(File(p.join(dbDir.path, 'test.sqlite'))),
    );
    addTearDown(db.close);
    indexer = Indexer(db);
    ops = NoteOps(
      root: root.path,
      db: db,
      indexer: indexer,
      config: LibraryConfigRepo(root.path),
    );
  });

  tearDown(() async {
    await ops.writer.indexed;
    await root.delete(recursive: true);
    await dbDir.delete(recursive: true);
  });

  /// Puts [files] in the library as another program would, names and all.
  Future<void> seed(Map<String, String> files) async {
    for (final MapEntry(:key, :value) in files.entries) {
      File(p.joinAll([root.path, ...key.split('/')]))
        ..createSync(recursive: true)
        ..writeAsStringSync(value);
    }
    await indexer.fullScan(root.path);
  }

  Map<String, String> onDisk() => {
    for (final file in root.listSync(recursive: true).whereType<File>())
      if (p.split(p.relative(file.path, from: root.path)) case final parts
          when !parts.first.startsWith('.'))
        parts.join('/'): file.readAsStringSync(),
  };

  Future<String> rename(String path, String name, {required bool asIs}) async {
    final row = await ops.rename(path, name, asIs: asIs);
    await ops.linkQuestion;
    return row.path;
  }

  Future<List<RenameRow>> plan(
    List<String> paths,
    List<RenameRule> rules, {
    Map<String, String> typed = const {},
  }) async {
    final (:files, :others) = await indexer.dao.renames.read(paths);
    return planRenames((
      files: files,
      rules: rules,
      skipped: const {},
      typed: typed,
      twins: RenameTwins.number,
      others: others,
    ));
  }

  test('what a rule can use is read from the index', () async {
    await seed({
      'b/2.md': '---\nauthor: Marta\ndate: 2024-03-12\n---\n[[10]] [[2]]\n',
      'b/10.md': '[[2]]\n',
      'b/Other.md': '[[2]] [x](2.md)\n',
      'a.md': '',
    });
    final (:files, :others) = await indexer.dao.renames.read([
      'b/10.md',
      'gone.md',
      'b/2.md',
      'a.md',
    ]);
    // In the order the tree shows them: 2 before 10.
    expect(
      [for (final file in files) file.path],
      ['a.md', 'b/2.md', 'b/10.md'],
    );
    expect([for (final file in files) file.linkedBy.length], [0, 2, 1]);
    expect(files[1].author, 'Marta');
    expect(files[1].date, isNotNull);
    expect(others['b'], {'Other.md'});
    expect(others[''], {'b'});
  });

  test('the links follow, and undo gives back every byte', () async {
    await seed({
      'Verbali/riunione_12-03-2024_budget.md': 'one',
      'Verbali/riunione_21-05-2024_chiusura  trimestre.md':
          '[[riunione_12-03-2024_budget]]\n',
      'Verbali/pianta 12-03-2024.png': 'png',
      'Index.md':
          '[[riunione_12-03-2024_budget|one]]\n'
          '![[pianta 12-03-2024.png]]\n'
          '[two](Verbali/riunione_21-05-2024_chiusura%20%20trimestre.md)\n',
    });
    final before = onDisk();
    final rows = await plan([
      for (final path in before.keys)
        if (path.startsWith('Verbali')) path,
    ], BuiltInRecipe.dateFirst.rules);
    final run = RenameRun(rename);
    final told = <int>[];
    final done = await run.carryOut(renameSteps(rows), progress: told.add);
    expect(done, (renamed: 3, failed: 0));
    expect(told, [1, 2, 3]);
    expect(onDisk(), {
      'Verbali/2024-03-12 Riunione budget.md': 'one',
      'Verbali/2024-05-21 Riunione chiusura trimestre.md':
          '[[2024-03-12 Riunione budget]]\n',
      'Verbali/2024-03-12 Pianta.png': 'png',
      'Index.md':
          '[[2024-03-12 Riunione budget|one]]\n'
          '![[2024-03-12 Pianta.png]]\n'
          '[two](Verbali/2024-05-21%20Riunione%20chiusura%20trimestre.md)\n',
    });

    expect(await run.undo(), 0);
    expect(run.canUndo, isFalse);
    expect(onDisk(), before);
  });

  test('two notes swap their names, and their links with them', () async {
    await seed({'a.md': 'A', 'b.md': 'B', 'c.md': '[[a]] [[b]]\n'});
    final before = onDisk();
    final rows = await plan(
      ['a.md', 'b.md'],
      const [],
      typed: {'a.md': 'b', 'b.md': 'a'},
    );
    final run = RenameRun(rename);
    expect(await run.carryOut(renameSteps(rows)), (renamed: 2, failed: 0));
    expect(onDisk(), {'a.md': 'B', 'b.md': 'A', 'c.md': '[[b]] [[a]]\n'});
    expect(await run.undo(), 0);
    expect(onDisk(), before);
  });

  test('a folder and what is in it', () async {
    await seed({'old_one/a_b.md': 'x', 'c.md': '[[a_b]]\n'});
    final before = onDisk();
    final rows = await plan(['old_one', 'old_one/a_b.md'], const [CleanRule()]);
    final run = RenameRun(rename);
    await run.carryOut(renameSteps(rows));
    expect(onDisk(), {'old one/a b.md': 'x', 'c.md': '[[a b]]\n'});
    expect(await run.undo(), 0);
    expect(onDisk(), before);
  });

  group('a run', () {
    // The disk, as names.
    late Set<String> disk;
    late Set<String> stuck;

    setUp(() {
      disk = {'1.md', '2.md', '3.md', '4.md'};
      stuck = {};
    });

    Future<String> fake(String path, String name, {required bool asIs}) async {
      if (stuck.contains(path)) throw const FileSystemException('held');
      expect(disk, contains(path));
      expect(disk, isNot(contains(name)));
      disk
        ..remove(path)
        ..add(name);
      return name;
    }

    List<RenameStep> steps(Map<String, String> names) => renameSteps([
      for (final MapEntry(:key, :value) in names.entries)
        RenameRow(RenameFile('$key.md'), value, taken: true, twin: false),
    ]);

    test('goes on past a file that is held, but not onto its name', () async {
      stuck = {'3.md'};
      final run = RenameRun(fake);
      final done = await run.carryOut(
        steps({'1': '2', '2': '3', '3': '9', '4': '5'}),
      );
      expect(done, (renamed: 1, failed: 3));
      expect(disk, {'1.md', '2.md', '3.md', '5.md'});
      expect(await run.undo(), 0);
      expect(disk, {'1.md', '2.md', '3.md', '4.md'});
    });

    test('that cannot end a swap leaves both as they were', () async {
      stuck = {'2.md'};
      final run = RenameRun(fake);
      final done = await run.carryOut(steps({'1': '2', '2': '1'}));
      expect(done, (renamed: 0, failed: 2));
      expect(disk, {'1.md', '2.md', '3.md', '4.md'});
      expect(run.canUndo, isFalse);
    });

    test('stops between two files, never in a swap', () async {
      final run = RenameRun(fake);
      var asked = 0;
      final done = await run.carryOut(
        steps({'1': '2', '2': '1', '3': '5', '4': '6'}),
        stopped: () => asked++ > 0,
      );
      expect(done, (renamed: 2, failed: 0));
      expect(disk, {'1.md', '2.md', '3.md', '4.md'});
      expect(await run.undo(), 0);
    });

    test('undoes again what could not be undone', () async {
      final run = RenameRun(fake);
      await run.carryOut(steps({'1': '5', '2': '6'}));
      stuck = {'5.md'};
      expect(await run.undo(), 1);
      expect(disk, {'5.md', '2.md', '3.md', '4.md'});
      stuck = {};
      expect(await run.undo(), 0);
      expect(disk, {'1.md', '2.md', '3.md', '4.md'});
    });
  });

  test('the recipes are kept with the library', () async {
    const recipe = RenameRecipe('Verbali', [CleanRule(), DateRule()]);
    final config = LibraryConfigRepo(root.path);
    await config.update((c) => c.copyWith(renameRecipes: [recipe]));
    final read = await LibraryConfigRepo(root.path).config;
    expect(read.renameRecipes, [recipe]);
  });
}

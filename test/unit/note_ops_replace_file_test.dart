// A file written anew in its own place (#1480): the old one goes to the
// trash under its own name, never through a copy in the library, and the
// sync sees one file changed.
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/files.dart';
import 'package:niman/src/core/settings/library_config_repo.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/db/indexer.dart';
import 'package:niman/src/library/file_changed_on_disk.dart';
import 'package:niman/src/library/note_ops.dart';
import 'package:path/path.dart' as p;

void main() {
  late Directory root;
  late Directory dbDir;
  late IndexDatabase db;
  late NoteOps ops;
  late List<String> hints;

  setUp(() async {
    root = await Directory.current.createTemp('niman_replace_');
    dbDir = await Directory.current.createTemp('niman_replace_db_');
    db = IndexDatabase(NativeDatabase(File(p.join(dbDir.path, 'test.sqlite'))));
    final indexer = Indexer(db);
    ops = NoteOps(
      root: root.path,
      db: db,
      indexer: indexer,
      config: LibraryConfigRepo(root.path),
    );
    hints = [];
    ops.syncHints = (path, kind, {fromPath}) => hints.add('${kind.name} $path');
    File(p.join(root.path, 'pic.png')).writeAsBytesSync([1, 2, 3]);
    await indexer.fullScan(root.path);
  });

  tearDown(() async {
    await ops.writer.indexed;
    await db.close();
    await root.delete(recursive: true);
    await dbDir.delete(recursive: true);
  });

  File file(String path) => File(p.join(root.path, path));

  test('writes the new bytes under the same name', () async {
    await ops.replaceFile('pic.png', [9, 9]);
    expect(file('pic.png').readAsBytesSync(), [9, 9]);
    expect(
      Directory(root.path).listSync().map((e) => p.basename(e.path)).toSet(),
      containsAll(['pic.png']),
    );
    // No second file in the library, and no leftover of the write.
    expect(file('pic_1.png').existsSync(), isFalse);
    expect(
      Directory(root.path)
          .listSync()
          .where((e) => p.basename(e.path).contains('.tmp'))
          .isEmpty,
      isTrue,
    );
  });

  test('keeps the old file in the trash, under its own name', () async {
    await ops.replaceFile('pic.png', [9, 9]);
    final item = (await ops.trashItems()).single;
    expect(item.originalPath, 'pic.png');
    expect(item.name, 'pic.png');
    expect(file('.trash/${item.name}').readAsBytesSync(), [1, 2, 3]);
  });

  test('is one file changed to the sync, none created and deleted', () async {
    await ops.replaceFile('pic.png', [9, 9]);
    expect(hints, ['changed pic.png']);
  });

  test('a restore brings the old one back where it was', () async {
    await ops.replaceFile('pic.png', [9, 9]);
    await ops.delete('pic.png');
    final items = await ops.trashItems();
    final old = items.firstWhere((item) => item.name == 'pic.png');
    final restored = await ops.restoreTrash(old.name);
    expect(restored.path, 'pic.png');
    expect(file('pic.png').readAsBytesSync(), [1, 2, 3]);
  });

  test('without a trash writes in place and keeps nothing', () async {
    await ops.setTrashEnabled(enabled: false);
    await ops.replaceFile('pic.png', [7]);
    expect(file('pic.png').readAsBytesSync(), [7]);
    expect(await ops.trashItems(), isEmpty);
  });

  test('is refused for a folder', () async {
    await ops.createFolder(parentPath: '', name: 'Dir');
    expect(() => ops.replaceFile('Dir', [1]), throwsArgumentError);
  });

  group('replaceFileWith, a file written already', () {
    File ready([List<int> bytes = const [8, 8, 8]]) {
      final temp = File(p.join(root.path, '.pic.png.tmp-1'))
        ..writeAsBytesSync(bytes);
      return temp;
    }

    test("takes the old one's place, the old one is in the trash", () async {
      final result = await ops.replaceFileWith('pic.png', ready());
      expect(result.trashed, isTrue);
      expect(result.stamp, isNotNull);
      expect(file('pic.png').readAsBytesSync(), [8, 8, 8]);
      final item = (await ops.trashItems()).single;
      expect(item.originalPath, 'pic.png');
      expect(file('.trash/${item.name}').readAsBytesSync(), [1, 2, 3]);
      expect(hints, ['changed pic.png']);
      expect(file('.pic.png.tmp-1').existsSync(), isFalse);
    });

    test('with the trash off keeps nothing, and says so', () async {
      await ops.setTrashEnabled(enabled: false);
      final result = await ops.replaceFileWith('pic.png', ready());
      expect(result.trashed, isFalse);
      expect(await ops.trashItems(), isEmpty);
    });

    test('a file that is not the stamped one is left alone', () async {
      final stamp = DiskStamp.of(file('pic.png').path)!;
      file('pic.png').writeAsBytesSync([1, 2, 3, 4, 5]);
      final temp = ready();
      await expectLater(
        ops.replaceFileWith('pic.png', temp, unchanged: stamp),
        throwsA(isA<FileChangedOnDisk>()),
      );
      expect(file('pic.png').readAsBytesSync(), [1, 2, 3, 4, 5]);
      expect(await ops.trashItems(), isEmpty);
      expect(hints, isEmpty);
      // The temp is the caller's.
      expect(temp.existsSync(), isTrue);
    });

    test('the stamp is checked in its turn, not when it is asked', () async {
      final stamp = DiskStamp.of(file('pic.png').path)!;
      final temp = ready();
      // An operation already queued changes the file first.
      final first = ops.replaceFile('pic.png', [5, 5, 5, 5]);
      final second = ops.replaceFileWith('pic.png', temp, unchanged: stamp);
      await first;
      await expectLater(second, throwsA(isA<FileChangedOnDisk>()));
      expect(file('pic.png').readAsBytesSync(), [5, 5, 5, 5]);
    });

    test('is refused for a folder', () async {
      await ops.createFolder(parentPath: '', name: 'Dir');
      expect(() => ops.replaceFileWith('Dir', ready()), throwsArgumentError);
    });
  });
}

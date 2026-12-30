import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/sealed/device_folders.dart';
import 'package:niman/src/core/sealed/library_seal.dart';
import 'package:niman/src/core/sealed/plain_copy.dart';
import 'package:niman/src/core/sealed/sealed_files.dart';
import 'package:niman/src/db/app_database.dart';
import 'package:niman/src/epub/draft/epub_drafts.dart';
import 'package:niman/src/library/library_seals.dart';
import 'package:niman/src/library/library_state.dart';
import 'package:niman/src/search/query/query_parser.dart';
import 'package:path/path.dart' as p;

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late Directory base;
  late String root;
  late Map<String, String> system;
  late LibrarySeals seals;
  late LibraryController session;

  LibraryController controller() => LibraryController(
    () async => AppDatabase(NativeDatabase.memory()),
    indexDbFactory: defaultIndexDatabase,
    indexFileOf: libraryIndexFile,
    searchDbFactory: defaultSearchDatabase,
  );

  /// Another start of the app: it knows no key.
  void restart() {
    SealedFiles.roots = const [];
    DeviceFolders.sealedLibrary = null;
    seals = LibrarySeals.shared = LibrarySeals((
      read: (key) async => system[key],
      write: (key, value) async => system[key] = value,
      delete: (key) async => system.remove(key),
    ));
    session = controller();
  }

  setUp(() async {
    base = Directory.systemTemp.createTempSync('niman-seals-');
    root = p.join(base.path, 'Notes');
    Directory(root).createSync();
    final (support, cache, plain) = (
      DeviceFolders.support,
      DeviceFolders.cache,
      DeviceFolders.plain,
    );
    DeviceFolders.support = () async => p.join(base.path, 'support');
    DeviceFolders.plain = DeviceFolders.support;
    DeviceFolders.cache = () async => p.join(base.path, 'cache');
    addTearDown(() {
      DeviceFolders.support = support;
      DeviceFolders.cache = cache;
      DeviceFolders.plain = plain;
      LibrarySeals.shared = LibrarySeals();
      SealedFiles.roots = const [];
      DeviceFolders.sealedLibrary = null;
      base.deleteSync(recursive: true);
    });
    system = {};
    restart();
  });

  /// The names of the files that have [text] in them as it is, anywhere the
  /// app keeps something.
  List<String> inTheClear(String text) => [
    for (final one in rawDirectory(base.path).listSync(recursive: true))
      if (FileSystemEntity.isFileSync(one.path))
        if (latin1.decode(rawFile(one.path).readAsBytesSync()).contains(text))
          p.relative(one.path, from: base.path),
  ];

  test('a library is encrypted with all that was made of it, asks for its '
      'password, and is given back', () async {
    File(p.join(root, 'a.md')).writeAsStringSync('the zebrafish note\n');
    File(p.join(root, 'b.epub')).writeAsStringSync('no book, a zebrafish');
    await session.open(root, create: false);
    expect(session.phase, LibraryPhase.ready);
    // A draft of a book is work that is nowhere else.
    final drafts = p.join(base.path, 'support', EpubDrafts.folderName);
    final draft = EpubDrafts.fileNameOf(root, 'b.epub');
    File(p.join(drafts, draft))
      ..createSync(recursive: true)
      ..writeAsStringSync('zebrafish draft');
    File(p.join(base.path, 'cache', 'shelf-covers', 'x'))
      ..createSync(recursive: true)
      ..writeAsStringSync('zebrafish cover');
    await session.close();
    expect(inTheClear('zebrafish'), isNotEmpty);

    expect(await seals.seal(root, 'a password', keep: false), isEmpty);
    await session.open(root, create: false);
    expect(session.lastError, isNull);
    expect(session.phase, LibraryPhase.ready);
    expect(DeviceFolders.sealedLibrary, root);
    final ops = session.ops!;
    expect(await ops.readNote('a.md'), 'the zebrafish note\n');
    await ops.saveNote('a.md', 'the zebrafish swims\n');
    await session.rescanNow();
    final search = await session.searchSource;
    final found = await search!.search(parseQuery('swims'), id: null);
    expect(found.map((hit) => hit.path), ['a.md']);
    expect(
      File(
        p.join(await DeviceFolders.supportNow(), EpubDrafts.folderName, draft),
      ).readAsStringSync(),
      'zebrafish draft',
    );
    expect(inTheClear('zebrafish'), isEmpty);
    expect(inTheClear('swims'), isEmpty);

    // Another program is given a copy, for as long as it is needed.
    final copy = await plainCopy(p.join(root, 'a.md'));
    expect(rawFile(copy).readAsStringSync(), 'the zebrafish swims\n');
    await session.close();
    await seals.lock(root);
    expect(rawFile(copy).existsSync(), isFalse);

    restart();
    await session.open(root, create: false);
    expect(session.phase, LibraryPhase.none);
    expect(session.lastError, isNull);
    expect(seals.asks.value, root);
    expect(await seals.admitQuietly(root), isFalse);
    await expectLater(
      seals.unlock(root, 'not this', keep: false),
      throwsA(isA<WrongPassword>()),
    );
    await seals.unlock(root, 'a password', keep: true);
    // One left there by another program meanwhile is encrypted too.
    rawFile(p.join(root, 'c.md')).writeAsStringSync('zebrafish again');
    await session.open(root, create: false);
    expect(await session.ops!.readNote('a.md'), 'the zebrafish swims\n');
    for (var tries = 0; inTheClear('zebrafish').isNotEmpty; tries++) {
      expect(tries, lessThan(1000));
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
    await session.close();

    // Its key was kept.
    restart();
    await session.open(root, create: false);
    expect(session.phase, LibraryPhase.ready);
    await session.close();

    expect(await seals.unseal(root, 'a password'), isEmpty);
    expect(system, isEmpty);
    expect(SealedFiles.roots, isEmpty);
    expect(
      File(p.join(root, 'a.md')).readAsStringSync(),
      'the zebrafish swims\n',
    );
    expect(File(p.join(drafts, draft)).readAsStringSync(), 'zebrafish draft');
    expect(
      Directory(p.join(base.path, 'support', 'sealed')).listSync(),
      isEmpty,
    );
    await session.open(root, create: false);
    expect(session.phase, LibraryPhase.ready);
    await session.close();
  });
}

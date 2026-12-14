// The books of a real library session (#1510): the switch in its settings
// starts the reading of the shelf its index lists, the search finds what was
// read, and switching it off deletes the file.
import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/db/app_database.dart';
import 'package:niman/src/db/book_index_files.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/library/library_state.dart';
import 'package:niman/src/search/query/query_parser.dart';
import 'package:path/path.dart' as p;

import '../fakes/epub_builder.dart';
import '../fakes/fake_sync_secret_store.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late Directory tmp;
  late Directory root;
  late File indexFile;

  setUp(() {
    tmp = Directory.systemTemp.createTempSync('niman_session_books_');
    root = Directory(p.join(tmp.path, 'library'))..createSync();
    indexFile = File(p.join(tmp.path, 'index.db'));
    File(p.join(root.path, 'a.md')).writeAsStringSync('a note\n');
    writeTestEpub(
      p.join(root.path, 'Docs.epub'),
      chapters: [
        (
          path: 'ch1.xhtml',
          body: '<h1>One</h1><p>The lighthouse stood alone.</p>',
        ),
      ],
    );
  });

  tearDown(() => tmp.deleteSync(recursive: true));

  LibraryController makeController() => LibraryController(
    () async => AppDatabase(NativeDatabase(File(p.join(tmp.path, 'app.db')))),
    indexDbFactory: (path) async => IndexDatabase(NativeDatabase(indexFile)),
    indexFileOf: (path) async => indexFile,
    rescanInterval: const Duration(hours: 1),
    resumeReconcileDelay: const Duration(milliseconds: 10),
    syncSecrets: FakeSyncSecretStore(),
  );

  Future<void> until(bool Function() done) async {
    for (var i = 0; i < 600; i++) {
      if (done()) return;
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }
    fail('the books did not get there');
  }

  test('the switch reads the shelf, the search finds it, off deletes the '
      'file, and closing the library keeps it', () async {
    final controller = makeController();
    addTearDown(controller.dispose);
    await controller.open(root.path, create: false);
    final booksFile = bookIndexFileBeside(indexFile);
    // Off by default: nothing is read and there is no file.
    await Future<void>.delayed(const Duration(milliseconds: 200));
    expect(controller.bookReading.progress.value, isNull);
    expect(booksFile.existsSync(), isFalse);

    await controller.librarySettings.setSearchBooks(enabled: true);
    await until(() => (controller.bookReading.progress.value?.read ?? 0) == 1);
    expect(booksFile.existsSync(), isTrue);
    final books = (await controller.bookReading.searchSource)!;
    final hits = await books.search(parseQuery('lighthouse'));
    expect(hits.single.path, 'Docs.epub');

    // Closing the library stops the reading and keeps the file.
    await controller.close();
    expect(booksFile.existsSync(), isTrue);
    expect(controller.bookReading.progress.value, isNull);

    // Open again with the switch on in the file: read from the rows.
    await controller.open(root.path, create: false);
    await until(() => (controller.bookReading.progress.value?.read ?? 0) == 1);
    await controller.librarySettings.setSearchBooks(enabled: false);
    await until(() => !booksFile.existsSync());
    expect(controller.bookReading.progress.value, isNull);
  });

  test(
    'forgetting the library deletes its books file with its index',
    () async {
      final controller = makeController();
      addTearDown(controller.dispose);
      await controller.open(root.path, create: false);
      await controller.librarySettings.setSearchBooks(enabled: true);
      final booksFile = bookIndexFileBeside(indexFile);
      await until(
        () => (controller.bookReading.progress.value?.read ?? 0) == 1,
      );
      await controller.forgetLibrary(root.path);
      expect(booksFile.existsSync(), isFalse);
      expect(indexFile.existsSync(), isFalse);
    },
  );
}

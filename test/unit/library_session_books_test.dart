// The books of a real library session (#1510): the switch in its settings
// starts the reading of the shelf its index lists, the search finds what was
// read, and switching it off deletes the file.
import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/db/app_database.dart';
import 'package:niman/src/db/book_index_database.dart';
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

  /// Completes when the reading has read [count] books: its progress is the
  /// event; the ceiling is for a reading that never gets there.
  Future<void> read(LibraryController controller, int count) {
    final progress = controller.bookReading.progress;
    final completer = Completer<void>();
    void check() {
      if (!completer.isCompleted && (progress.value?.read ?? 0) >= count) {
        progress.removeListener(check);
        completer.complete();
      }
    }

    progress.addListener(check);
    check();
    return completer.future.timeout(const Duration(minutes: 2));
  }

  test('the switch reads the shelf, the search finds it, off deletes the '
      'file, and closing the library keeps it', () async {
    final controller = makeController();
    addTearDown(controller.dispose);
    await controller.open(root.path, create: false);
    final booksFile = bookIndexFileBeside(indexFile);
    // Off by default: nothing is read and there is no file.
    await controller.bookReading.settled;
    expect(controller.bookReading.progress.value, isNull);
    expect(booksFile.existsSync(), isFalse);

    await controller.librarySettings.setSearchBooks(enabled: true);
    await read(controller, 1);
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
    await read(controller, 1);
    await controller.librarySettings.setSearchBooks(enabled: false);
    await controller.bookReading.settled;
    expect(booksFile.existsSync(), isFalse);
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
      await read(controller, 1);
      await controller.forgetLibrary(root.path);
      expect(booksFile.existsSync(), isFalse);
      expect(indexFile.existsSync(), isFalse);
    },
  );

  test('choosing other spelling dictionaries reads the books again with the '
      'new languages', () async {
    File(p.join(root.path, '.niman', 'settings.json'))
      ..createSync(recursive: true)
      ..writeAsStringSync('{"spellDictionaries": ["it_IT"]}');
    final controller = makeController();
    addTearDown(controller.dispose);
    await controller.open(root.path, create: false);
    await controller.librarySettings.setSearchBooks(enabled: true);
    await read(controller, 1);
    final booksFile = bookIndexFileBeside(indexFile);

    Future<String?> stems() async {
      final db = BookIndexDatabase(NativeDatabase(booksFile));
      try {
        final rows = await db.customSelect('SELECT stems FROM books').get();
        return rows.single.read<String>('stems');
      } finally {
        await db.close();
      }
    }

    expect(await stems(), 'it');
    // The next write of a book is the event: the search announces it.
    final search = (await controller.bookReading.searchSource)!;
    final again = search.changes.first;
    await controller.librarySettings.setSpellDictionaries(['en_US']);
    expect(await again.timeout(const Duration(minutes: 2)), 'Docs.epub');
    expect(await stems(), 'en');
  });
}

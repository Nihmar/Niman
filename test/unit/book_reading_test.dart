// The books of an open library (#1510): read into their own file while the
// switch is on, the file deleted when it goes off and kept when the library
// closes, each library with a queue and a connection of its own.
//
// Real files, real pdfium: where it cannot be loaded the cases skip with the
// reason printed.
import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/settings/books_switch.dart';
import 'package:niman/src/core/settings/library_config_repo.dart';
import 'package:niman/src/db/book_index_database.dart';
import 'package:niman/src/db/book_index_files.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/library/book_reading.dart';
import 'package:niman/src/search/query/query_parser.dart';
import 'package:niman/src/search/tokens/stem_language.dart';
import 'package:path/path.dart' as p;

import '../support/tiny_pdf.dart';

/// One library: a folder with PDFs, an index that lists them, a switch.
final class _Library {
  new(this.root) {
    index = IndexDatabase(NativeDatabase.memory());
  }

  final String root;
  late final IndexDatabase index;
  final ValueNotifier<BooksSwitch> on = ValueNotifier(BooksSwitch.off);
  final StreamController<void> changes = StreamController<void>.broadcast();

  Future<void> addPdf(String name, List<String> lines) async {
    final file = File(p.join(root, name))..writeAsBytesSync(tinyPdf([lines]));
    final stat = file.statSync();
    await index.customStatement(
      'INSERT INTO notes (path, parent, name, name_key, is_dir, size, '
      'modified, created) VALUES (?, 0, ?, ?, 0, ?, ?, ?)',
      [
        name,
        name,
        name,
        stat.size,
        stat.modified.millisecondsSinceEpoch ~/ 1000,
        stat.modified.millisecondsSinceEpoch ~/ 1000,
      ],
    );
    changes.add(null);
  }
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late Directory dir;
  String? skip;

  setUpAll(() async {
    dir = Directory.systemTemp.createTempSync('niman_lib_books_');
    try {
      await startPdfiumForTests(
        Directory(p.join(dir.path, 'pdfium'))..createSync(),
      );
    } on Object catch (e) {
      skip = '$e';
      // The reason is the only trace the skip leaves.
      // ignore: avoid_print
      print('pdfium cannot be loaded here, these cases skip: $e');
    }
  });

  tearDownAll(() => dir.deleteSync(recursive: true));

  _Library library(String name) {
    final root = Directory(p.join(dir.path, name))..createSync();
    return _Library(root.path);
  }

  File booksFile(String name) =>
      File(p.join(dir.path, 'indexes', '$name.books.db'));

  BookReading booksOf(
    _Library lib,
    String name, {
    Set<StemLanguage>? languages,
  }) => BookReading(
    host: (
      root: () => lib.root,
      index: () => lib.index,
      languages: () => languages ?? const {},
      enabled: () => lib.on,
      indexChanges: lib.changes.stream,
    ),
    locate: (_) async {
      Directory(p.join(dir.path, 'indexes')).createSync(recursive: true);
      return File(p.join(dir.path, 'indexes', '$name.db'));
    },
    cacheDir: () async => p.join(dir.path, 'cache'),
    startPdfium: () async {},
    settle: Duration.zero,
  );

  /// Completes when [done] is true, now or when [source] next notifies; the
  /// ceiling is for a reading that never gets there, not a time waited for.
  Future<void> when(Listenable source, bool Function() done) {
    if (done()) return Future<void>.value();
    final completer = Completer<void>();
    void check() {
      if (!completer.isCompleted && done()) {
        source.removeListener(check);
        completer.complete();
      }
    }

    source.addListener(check);
    return completer.future.timeout(const Duration(minutes: 2));
  }

  Future<void> read(BookReading books, int count) =>
      when(books.progress, () => (books.progress.value?.read ?? 0) >= count);

  Future<List<int>> partIds(String name) async {
    final db = BookIndexDatabase(NativeDatabase(booksFile(name)));
    try {
      final rows = await db
          .customSelect('SELECT id FROM book_parts ORDER BY id')
          .get();
      return [for (final row in rows) row.read<int>('id')];
    } finally {
      await db.close();
    }
  }

  test('off, nothing is read and no file is made', () async {
    final lib = library('off');
    await lib.addPdf('a.pdf', ['hello']);
    final books = booksOf(lib, 'off')..attach();
    addTearDown(books.dispose);
    await books.settled;
    expect(books.progress.value, isNull);
    expect(booksFile('off').existsSync(), isFalse);
  }, skip: skip);

  test('switched on it reads the shelf, off it deletes the file', () async {
    final lib = library('cycle');
    await lib.addPdf('a.pdf', ['the rain in spain']);
    final books = booksOf(lib, 'cycle')..attach();
    addTearDown(books.dispose);
    lib.on.value = BooksSwitch.on;
    await read(books, 1);
    expect(booksFile('cycle').existsSync(), isTrue);
    expect(await partIds('cycle'), [1]);
    lib.on.value = BooksSwitch.off;
    await books.settled;
    expect(books.progress.value, isNull);
    await books.settled;
    expect(booksFile('cycle').existsSync(), isFalse);
    expect(File('${booksFile('cycle').path}-wal').existsSync(), isFalse);
  }, skip: skip);

  test('closing the library stops the queue and keeps the file; the next '
      'open resumes from the rows', () async {
    final lib = library('resume');
    await lib.addPdf('a.pdf', ['one']);
    lib.on.value = BooksSwitch.on;
    final books = booksOf(lib, 'resume')..attach();
    addTearDown(books.dispose);
    await read(books, 1);
    await books.detach();
    expect(books.progress.value, isNull);
    expect(booksFile('resume').existsSync(), isTrue);
    // The next open: the switch is on, the file is there, and nothing is read
    // again (the part keeps its id).
    books.attach();
    await read(books, 1);
    await books.detach();
    expect(await partIds('resume'), [1]);
  }, skip: skip);

  test('a switch turned off and on at once leaves one reading', () async {
    final lib = library('flip');
    await lib.addPdf('a.pdf', ['one']);
    final books = booksOf(lib, 'flip')..attach();
    addTearDown(books.dispose);
    lib.on.value = BooksSwitch.on;
    lib.on.value = BooksSwitch.off;
    lib.on.value = BooksSwitch.on;
    await read(books, 1);
    expect(booksFile('flip').existsSync(), isTrue);
  }, skip: skip);

  test('a new file of the library is read when the index says so', () async {
    final lib = library('follow');
    await lib.addPdf('a.pdf', ['one']);
    lib.on.value = BooksSwitch.on;
    final books = booksOf(lib, 'follow')..attach();
    addTearDown(books.dispose);
    await read(books, 1);
    await lib.addPdf('b.pdf', ['two']);
    await read(books, 2);
  }, skip: skip);

  test('each library has its own reading: switching libraries does not '
      'carry the queue over', () async {
    final first = library('lib-one');
    final second = library('lib-two');
    await first.addPdf('a.pdf', ['one']);
    await second.addPdf('x.pdf', ['x1']);
    await second.addPdf('y.pdf', ['y1']);
    first.on.value = BooksSwitch.on;
    second.on.value = BooksSwitch.on;
    final one = booksOf(first, 'lib-one')..attach();
    addTearDown(one.dispose);
    await read(one, 1);
    await one.detach();
    final two = booksOf(second, 'lib-two')..attach();
    addTearDown(two.dispose);
    await read(two, 2);
    expect(one.progress.value, isNull);
    expect(await partIds('lib-one'), [1]);
    expect(await partIds('lib-two'), [1, 2]);
  }, skip: skip);

  test('a switch brought by a sync turns the reading on', () async {
    // The switch is the settings repo's observable: the file another device
    // wrote is read again on a reload, and the books follow it.
    final lib = library('sync');
    await lib.addPdf('a.pdf', ['one']);
    final repo = LibraryConfigRepo(lib.root);
    await repo.config;
    final books = BookReading(
      host: (
        root: () => lib.root,
        index: () => lib.index,
        languages: () => const {},
        enabled: () => repo.searchBooks,
        indexChanges: lib.changes.stream,
      ),
      locate: (_) async =>
          File(p.join(dir.path, 'indexes', 'sync.db'))..parent.createSync(),
      cacheDir: () async => p.join(dir.path, 'cache'),
      startPdfium: () async {},
      settle: Duration.zero,
    )..attach();
    addTearDown(books.dispose);
    await books.settled;
    expect(books.progress.value, isNull);
    File(p.join(lib.root, '.niman', 'settings.json'))
      ..createSync(recursive: true)
      ..writeAsStringSync('{"searchBooks": true}');
    await repo.reload();
    await read(books, 1);
    File(p.join(lib.root, '.niman', 'settings.json'))
        .writeAsStringSync('{"searchBooks": false}');
    await repo.reload();
    await books.settled;
    expect(books.progress.value, isNull);
    await books.settled;
    expect(booksFile('sync').existsSync(), isFalse);
  }, skip: skip);

  test('the search over what was read, closed with the reading', () async {
    final lib = library('search');
    await lib.addPdf('a.pdf', ['the rain in spain stays']);
    final books = booksOf(lib, 'search')..attach();
    addTearDown(books.dispose);
    expect(await books.searchSource, isNull);
    lib.on.value = BooksSwitch.on;
    await read(books, 1);
    final source = (await books.searchSource)!;
    final hits = await source.search(parseQuery('rain'));
    expect(hits.single.path, 'a.pdf');
    // Asked again it is the same connection, which goes with the reading.
    expect(identical(await books.searchSource, source), isTrue);
    lib.on.value = BooksSwitch.off;
    await books.settled;
    expect(books.progress.value, isNull);
    expect(await books.searchSource, isNull);
    expect(await source.search(parseQuery('rain')), isEmpty);
  }, skip: skip);

  test('a switch that is not known keeps the file and stops the reading, and '
      'one that is known to be off deletes it', () async {
    final lib = library('held');
    await lib.addPdf('a.pdf', ['one']);
    lib.on.value = BooksSwitch.on;
    final books = booksOf(lib, 'held')..attach();
    addTearDown(books.dispose);
    await read(books, 1);
    lib.on.value = BooksSwitch.held;
    await books.settled;
    expect(books.progress.value, isNull);
    expect(booksFile('held').existsSync(), isTrue);
    lib.on.value = BooksSwitch.on;
    await read(books, 1);
    expect(await partIds('held'), [1], reason: 'read from the rows');
    lib.on.value = BooksSwitch.off;
    await books.settled;
    expect(booksFile('held').existsSync(), isFalse);
  }, skip: skip);

  test('a settings file that stops being readable stops the reading and '
      'keeps what it read', () async {
    final lib = library('unreadable');
    await lib.addPdf('a.pdf', ['one']);
    final repo = LibraryConfigRepo(lib.root);
    final settings = File(p.join(lib.root, '.niman', 'settings.json'))
      ..createSync(recursive: true)
      ..writeAsStringSync('{"searchBooks": true}');
    await repo.config;
    final books = BookReading(
      host: (
        root: () => lib.root,
        index: () => lib.index,
        languages: () => const {},
        enabled: () => repo.searchBooks,
        indexChanges: lib.changes.stream,
      ),
      locate: (_) async =>
          File(p.join(dir.path, 'indexes', 'unreadable.db'))
            ..parent.createSync(recursive: true),
      cacheDir: () async => p.join(dir.path, 'cache'),
      startPdfium: () async {},
      settle: Duration.zero,
    )..attach();
    addTearDown(books.dispose);
    await read(books, 1);
    // A sync is rewriting the file, a disk hiccup, a bad edit.
    settings.writeAsStringSync('{"searchBooks": tru');
    await repo.reload();
    await books.settled;
    expect(books.progress.value, isNull);
    expect(booksFile('unreadable').existsSync(), isTrue);
    settings.writeAsStringSync('{"searchBooks": true}');
    await repo.reload();
    await read(books, 1);
    expect(await partIds('unreadable'), [1]);
    // Only a file that reads as off deletes.
    settings.writeAsStringSync('{"searchBooks": false}');
    await repo.reload();
    await books.settled;
    expect(booksFile('unreadable').existsSync(), isFalse);
  }, skip: skip);

  test('a file left by a switch turned off elsewhere is deleted when the '
      'library opens on it', () async {
    final lib = library('leftover');
    await lib.addPdf('a.pdf', ['one']);
    lib.on.value = BooksSwitch.on;
    final first = booksOf(lib, 'leftover')..attach();
    addTearDown(first.dispose);
    await read(first, 1);
    await first.detach();
    expect(booksFile('leftover').existsSync(), isTrue);
    // The library was closed; the switch went off on another device.
    lib.on.value = BooksSwitch.off;
    final second = booksOf(lib, 'leftover')..attach();
    addTearDown(second.dispose);
    await second.settled;
    expect(booksFile('leftover').existsSync(), isFalse);
    expect(second.progress.value, isNull);
  }, skip: skip);

  test('a search whose file could not be opened is tried again, and leaves '
      'no listener behind', () async {
    final lib = library('failing');
    await lib.addPdf('a.pdf', ['the rain in spain']);
    lib.on.value = BooksSwitch.on;
    var listeners = 0;
    final heard = Stream<void>.multi((controller) {
      listeners++;
      controller.onCancel = () => listeners--;
    }, isBroadcast: true);
    var fail = true;
    final books = BookReading(
      host: (
        root: () => lib.root,
        index: () => lib.index,
        languages: () => const {},
        enabled: () => lib.on,
        indexChanges: heard,
      ),
      locate: (_) async =>
          File(p.join(dir.path, 'indexes', 'failing.db'))
            ..parent.createSync(recursive: true),
      cacheDir: () async => p.join(dir.path, 'cache'),
      startPdfium: () async {},
      openSearch: (file) async {
        if (fail) throw StateError('cannot open');
        return await openBookIndexFile(file);
      },
    )..attach();
    addTearDown(books.dispose);
    await read(books, 1);
    final before = listeners;
    await expectLater(books.searchSource, throwsStateError);
    expect(listeners, before);
    fail = false;
    final source = (await books.searchSource)!;
    expect((await source.search(parseQuery('rain'))).single.path, 'a.pdf');
  }, skip: skip);

  test('the books file is beside the library index file', () {
    final index = File(p.join(dir.path, 'indexes', 'abc123.db'));
    expect(
      bookIndexFileBeside(index).path,
      p.join(dir.path, 'indexes', 'abc123.books.db'),
    );
  });
}

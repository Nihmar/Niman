// The Shelf over a library's own books (#1522): opened on an index and a real
// file, it shows what the book says of itself and its cover; it asks for
// nothing before, follows the library, and leaves nothing behind.
import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/file_holds.dart';
import 'package:niman/src/core/name_sort_key.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/shelf/covers/book_covers.dart';
import 'package:niman/src/shelf/library_shelf.dart';
import 'package:niman/src/ui/shelf/grid/shelf_book_tile.dart';
import 'package:niman/src/ui/shelf/shelf_library_books.dart';
import 'package:niman/src/ui/shelf/shelf_view.dart';
import 'package:path/path.dart' as p;

import '../fakes/cover_pictures.dart';
import '../fakes/epub_builder.dart';
import '../fakes/shelf_fixture.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late ShelfFixture fx;
  late IndexDatabase db;
  late StreamController<void> index;

  LibraryShelf shelfOf(IndexDatabase db) {
    final holds = FileHolds();
    return LibraryShelf(
      root: fx.dir.path,
      db: db,
      indexChanges: index.stream,
      holds: holds,
      covers: BookCovers(
        root: fx.dir.path,
        holds: holds,
        cacheDirectory: () async =>
            Directory(p.join(fx.dir.path, '.covers'))..createSync(),
      ),
    );
  }

  Future<void> addBook(IndexDatabase db, String name, String title) async {
    final file = writeTestEpub(
      p.join(fx.dir.path, name),
      chapters: [(path: 'c1.xhtml', body: '<p>Text.</p>')],
      title: title,
      metadata: '<meta name="cover" content="f0"/>',
      files: {'OEBPS/cover.jpg': solidJpeg(60, 90)},
    );
    final stat = file.statSync();
    await db
        .into(db.notes)
        .insert(
          NotesCompanion.insert(
            path: name,
            parent: 0,
            name: name,
            nameKey: nameSortKey(name),
            isDir: false,
            size: stat.size,
            modified: stat.modified,
            created: stat.modified,
          ),
        );
  }

  Future<void> open(WidgetTester tester) async {
    fx = (await tester.runAsync(ShelfFixture.open))!;
    addTearDown(() => tester.runAsync(fx.dispose));
    index = StreamController<void>.broadcast();
    addTearDown(index.close);
    db = IndexDatabase(NativeDatabase.memory());
    addTearDown(() => tester.runAsync(db.close));
  }

  /// Turns both event loops until [done]; the landing is awaited, not a time.
  Future<void> until(WidgetTester tester, bool Function() done) async {
    final deadline = DateTime.now().add(const Duration(seconds: 30));
    while (!done()) {
      if (DateTime.now().isAfter(deadline)) fail('it never came');
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  testWidgets('a book of the grid gets its title and its cover', (
    tester,
  ) async {
    await open(tester);
    await tester.runAsync(() => addBook(db, 'zeno.epub', 'Zeno Cosini'));
    final shelf = fx.session.shelf = shelfOf(db);
    addTearDown(shelf.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ShelfView(session: fx.session, openFile: (_) {}),
        ),
      ),
    );
    final card = find.byKey(const Key('shelf-book-zeno.epub'));
    final tile = find.ancestor(of: card, matching: find.byType(ShelfBookTile));
    Finder inCard(Finder finder) => find.descendant(of: tile, matching: finder);
    await until(
      tester,
      () =>
          inCard(find.text('Zeno Cosini')).evaluate().isNotEmpty &&
          inCard(find.byType(Image)).evaluate().isNotEmpty,
    );
    final book = (await tester.runAsync(
      () => shelf.queries.byPaths(['zeno.epub']),
    ))!['zeno.epub']!;
    expect(book.fingerprint, isNotNull);

    await tester.pumpWidget(const SizedBox());
    shelf.dispose();
    expect(tester.takeException(), isNull);
  });

  testWidgets("the books are the open library's, and none when it is closed", (
    tester,
  ) async {
    await open(tester);
    final other = IndexDatabase(NativeDatabase.memory());
    addTearDown(() => tester.runAsync(other.close));
    await tester.runAsync(() async {
      await addBook(db, 'a.epub', 'In the first');
      await addBook(other, 'b.epub', 'In the second');
      final first = fx.session.shelf = shelfOf(db);
      final books = ShelfLibraryBooks(fx.session);
      var told = 0;
      books.addListener(() => told++);

      Future<Map<String, String?>> titles() async {
        final grid = await books.grid();
        if (grid == null) return const {};
        final page = await grid.page();
        return {for (final i in page.items) i.book.path: i.book.title};
      }

      Future<void> has(String path, String title) async {
        while ((await titles())[path] != title) {
          await Future<void>.delayed(Duration.zero);
        }
      }

      await has('a.epub', 'In the first');

      first.dispose();
      final second = fx.session.shelf = shelfOf(other);
      told = 0;
      fx.session.bumpTree();
      await pumpEventQueue();
      expect(told, greaterThan(0));
      await has('b.epub', 'In the second');
      expect((await titles()).keys, ['b.epub']);

      second.dispose();
      fx.session.shelf = null;
      fx.session.bumpTree();
      await pumpEventQueue();
      expect(await books.grid(), isNull);
      books.dispose();
    });
  });
}

// Listing the shelf (#1510): the PDFs and EPUBs of the library's index, from
// the rows it keeps for the Shelf (#1522), so that the comparison the books'
// queue makes at every change reads the few thousand books and not every file.
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/db/shelf_books_table.dart';
import 'package:niman/src/search/books/book_shelf.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late IndexDatabase db;

  setUp(() async {
    db = IndexDatabase(NativeDatabase.memory());
    var id = 0;
    Future<void> add(String path, {bool dir = false}) => db.customStatement(
      'INSERT INTO notes (id, path, parent, name, name_key, is_dir, size, '
      'modified, created) VALUES (?, ?, 0, ?, ?, ?, 10, 100, 90)',
      [++id, path, path.split('/').last, path, if (dir) 1 else 0],
    );
    await add('a.md');
    await add('Docs/Dune.PDF');
    await add('Docs/novel.epub');
    await add('Docs/Old.Epub');
    await add('Docs/picture.png');
    await add('Docs/comic.cbz');
    await add('Folder.pdf', dir: true);
    await add('Docs/notes.pdf.md');
    await add('x.pdf');
  });

  tearDown(() => db.close());

  const books = {'Docs/Dune.PDF', 'Docs/novel.epub', 'Docs/Old.Epub', 'x.pdf'};

  Future<Set<String>> listed() async => {
    for (final file in await shelfOf(db)) file.path,
  };

  test('lists the PDFs and EPUBs, in any case, and neither notes nor folders '
      'nor comics', () async {
    final shelf = await shelfOf(db);
    expect({for (final file in shelf) file.path}, books);
    expect(shelf.first.size, 10);
    expect(shelf.first.modified, 100);
    expect(shelf.first.created, 90);
  });

  test('a folder moved, which writes only the paths of its files, is listed '
      'where it is now', () async {
    await db.customStatement(
      "UPDATE notes SET path = 'Papers/' || name WHERE path LIKE 'Docs/%'",
    );
    expect(await listed(), {
      'Papers/Dune.PDF',
      'Papers/novel.epub',
      'Papers/Old.Epub',
      'x.pdf',
    });
  });

  test('an index from before the rows of the books gets them first', () async {
    for (final statement in [
      'DROP TRIGGER shelf_books_add',
      'DROP TRIGGER shelf_books_drop',
      'DROP TRIGGER shelf_books_change',
      'DROP TABLE $shelfAuthorsTable',
      'DROP TABLE $shelfBooksTable',
    ]) {
      await db.customStatement(statement);
    }
    // Two asks at once, the library's upkeep and the queue's first.
    await Future.wait([db.ensureShelfBooks(), shelfOf(db)]);
    expect(await listed(), books);
  });

  test('only the books are walked, not the files of the library', () async {
    final plan = [
      for (final row
          in await db.customSelect('EXPLAIN QUERY PLAN $shelfSql').get())
        row.read<String>('detail'),
    ];
    expect(plan, hasLength(2));
    expect(plan.first, contains('SEARCH b USING INDEX shelf_books_kind'));
    expect(plan.last, contains('SEARCH n USING INTEGER PRIMARY KEY'));
  });
}

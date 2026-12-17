// Listing the shelf (#1510): the PDFs and EPUBs of the library's index, by a
// partial index of their own so that the comparison the books' queue makes at
// every change reads the few thousand it names and not every row of the table.
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/library/library_index_files.dart';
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
    await add('Folder.pdf', dir: true);
    await add('Docs/notes.pdf.md');
    await add('x.pdf');
  });

  tearDown(() => db.close());

  Future<List<String>> indexes() async => [
    for (final row
        in await db
            .customSelect(
              "SELECT name FROM sqlite_master WHERE type = 'index' "
              "AND name = 'notes_books'",
            )
            .get())
      row.read<String>('name'),
  ];

  test('lists the PDFs and EPUBs, in any case, and neither notes nor '
      'folders', () async {
    final shelf = await shelfOf(db);
    expect(shelf.map((file) => file.path).toSet(), {
      'Docs/Dune.PDF',
      'Docs/novel.epub',
      'Docs/Old.Epub',
      'x.pdf',
    });
    expect(shelf.first.size, 10);
    expect(shelf.first.modified, 100);
    expect(shelf.first.created, 90);
  });

  Future<List<String>> planOf(String sql) async => [
    for (final row in await db.customSelect('EXPLAIN QUERY PLAN $sql').get())
      row.read<String>('detail'),
  ];

  test('the partial index serves the statement: only its entries are walked, '
      'not the table', () async {
    await db.ensureShelfIndex();
    expect(await planOf(shelfSql), ['SCAN notes USING INDEX notes_books']);
  });

  test('without the index the table answers all the same, which is what the '
      'fallback reads', () async {
    expect(
      (await planOf(shelfScanSql)).join(' '),
      isNot(contains('notes_books')),
    );
    final rows = await db.customSelect(shelfScanSql).get();
    expect(rows, hasLength(4));
    // The statement that names the index cannot run before it exists.
    await expectLater(db.customSelect(shelfSql).get(), throwsA(anything));
  });

  test('the comparison never runs before the index is there, and builds it '
      'once', () async {
    expect(await indexes(), isEmpty);
    // Two asks at once, the library's upkeep and the queue's first.
    final both = await Future.wait([shelfOf(db), shelfOf(db)]);
    expect(both.first.length, 4);
    expect(await indexes(), ['notes_books']);
    final again = await shelfOf(db);
    expect(again.length, 4);
  });

  test('the upkeep of the library builds it like the others, with no schema '
      'bump', () async {
    expect(await indexes(), isEmpty);
    final files = LibraryIndexFiles(openDb: (_) async => db);
    await files.ensureDerived(db);
    expect(await indexes(), ['notes_books']);
    expect(db.schemaVersion, 14);
  });
}

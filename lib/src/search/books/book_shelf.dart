/// The shelf: the PDFs and the EPUBs of a library, as its index has them
/// (#1510).
///
/// The index keeps the books of the Shelf in a table of their own (#1522),
/// following every write of its files: the shelf is those rows, the comics
/// left out, with the paths of the files they are of. Nothing is read from
/// disk here.
library;

import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/db/shelf_books_table.dart';
import 'package:niman/src/search/books/book_store.dart';
import 'package:niman/src/shelf/book_kind.dart';

/// The statement that lists the shelf. `CROSS JOIN` keeps the order: from the
/// few books to their files, never from the files of the library.
final String shelfSql =
    'SELECT n.path, b.size, b.modified, b.added '
    'FROM $shelfBooksTable AS b CROSS JOIN notes AS n ON n.id = b.id '
    'WHERE b.kind IN (${BookKind.epub.stored}, ${BookKind.pdf.stored})';

/// The files of the shelf, as the index has them: path, size, and the seconds
/// they were changed and created at.
///
/// An index from before the table gets it here, if the library's upkeep did
/// not come to it yet.
Future<List<ShelfFile>> shelfOf(IndexDatabase index) async {
  await index.ensureShelfBooks();
  return [
    for (final row in await index.customSelect(shelfSql).get())
      (
        path: row.read<String>('path'),
        size: row.read<int>('size'),
        modified: row.read<int>('modified'),
        created: row.read<int>('added'),
      ),
  ];
}

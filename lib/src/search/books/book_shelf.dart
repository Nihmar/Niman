/// The PDFs and EPUBs of the library, as its index lists them (#1510).
///
/// The index has a row for every file, whatever it is (`notes`); the books'
/// queue asks it for the two kinds it reads, and compares them with its own
/// rows. Nothing is read from disk here.
library;

import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/search/books/book_store.dart';

/// The statement that lists the shelf through its partial index, named: with
/// no statistics the planner prefers `notes_created`'s equality on `is_dir`, a
/// walk of every file of the table, to a scan of an index that holds only the
/// books. Fails if the index is not there.
const String shelfSql =
    'SELECT path, size, modified, created FROM notes '
    'INDEXED BY notes_books WHERE ${IndexDatabase.shelfCondition}';

/// The same list read from the table, for an index that could not be made.
const String shelfScanSql =
    'SELECT path, size, modified, created FROM notes '
    'WHERE ${IndexDatabase.shelfCondition}';

/// The files of the shelf, as the index has them: path, size, and the seconds
/// they were changed and created at.
Future<List<ShelfFile>> shelfOf(IndexDatabase index) async {
  // The partial index first: the comparison never runs before it is there.
  var sql = shelfSql;
  try {
    await index.ensureShelfIndex();
  } on Object {
    // Answered all the same, by reading the table.
    sql = shelfScanSql;
  }
  final rows = await index.customSelect(sql).get();
  return [
    for (final row in rows)
      (
        path: row.read<String>('path'),
        size: row.read<int>('size'),
        modified: row.read<int>('modified'),
        created: row.read<int>('created'),
      ),
  ];
}

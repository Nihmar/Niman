/// The PDFs and EPUBs of the library, as its index lists them (#1510).
///
/// The index has a row for every file, whatever it is (`notes`); the books'
/// queue asks it for the two kinds it reads, and compares them with its own
/// rows. Nothing is read from disk here.
library;

import 'package:drift/drift.dart' show DatabaseConnectionUser;
import 'package:niman/src/search/books/book_store.dart';

/// The files of the shelf, as the index has them: path, size, and the seconds
/// they were changed and created at.
Future<List<ShelfFile>> shelfOf(DatabaseConnectionUser index) async {
  final rows = await index
      .customSelect(
        'SELECT path, size, modified, created FROM notes WHERE is_dir = 0 '
        "AND (lower(substr(name, -4)) = '.pdf' "
        "OR lower(substr(name, -5)) = '.epub')",
      )
      .get();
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

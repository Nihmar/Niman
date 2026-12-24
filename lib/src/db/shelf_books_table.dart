/// The books of the Shelf in the index (#1522): one row for every EPUB, PDF
/// and comic of `notes`, with what the file says about itself.
///
/// SQLite keeps the rows, through triggers on `notes`, so every writer of
/// those rows — a walk, a save, a move, a delete — keeps the shelf without
/// knowing it, and the shelf is whole before any book was opened: a row
/// starts with the file name's key for its title, [shelfBookWaiting], and
/// `ShelfBookStore` fills it in once the file was read. A file whose size or
/// time changed waits again, and shows what it said before until then; only
/// its fingerprint goes at once, for it told another content apart.
///
/// Not a drift table: declaring one is a schema bump, and an upgrade of the
/// index file is a wipe and a full rescan. A new or upgraded file gets the
/// tables as it is created, empty; an older one gets them, filled from the
/// rows on hand, behind the tree once the library is open. What was added to
/// the tables since is added to them there too ([ensureShelfBooks]).
library;

import 'package:drift/drift.dart';

/// The books, by the id of their row in `notes`.
const String shelfBooksTable = 'shelf_books';

/// The authors of the books, one row each.
const String shelfAuthorsTable = 'shelf_authors';

/// The `state` of a file to be read: new, or changed since.
const int shelfBookWaiting = 0;

/// The `state` of a file that was read.
const int shelfBookRead = 1;

/// The `state` of a file that could not be read; it waits again when it
/// changes.
const int shelfBookFailed = 2;

/// The key of a book with no author or no series: the last character there
/// is, so that such books come after the others.
const String shelfNoKey = '\u{10FFFF}';

/// The key of a book of no known year. The others have their year below
/// zero, so that the newest is first and these are last.
const int shelfNoYearKey = 1;

/// The key of a book of no known chapter count. The others have their count
/// below zero, so that the most chapters are first and these are last.
const int shelfNoChaptersKey = 1;

/// The columns that tables made before them lack, with their types.
const Map<String, String> _addedColumns = {
  'year': 'INTEGER',
  'year_key': 'INTEGER NOT NULL DEFAULT $shelfNoYearKey',
  'publisher': 'TEXT',
  'publisher_key': 'TEXT',
  _chapters: 'INTEGER',
  _chaptersKey: 'INTEGER NOT NULL DEFAULT $shelfNoChaptersKey',
};

// The one added column a comic says nothing for.
const String _chapters = 'chapters';
const String _chaptersKey = 'chapters_key';

Iterable<String> _added(Iterable<String> columns) =>
    columns.map((column) => '$column ${_addedColumns[column]}');

final String _createBooks =
    'CREATE TABLE IF NOT EXISTS $shelfBooksTable ( '
    'id INTEGER NOT NULL PRIMARY KEY, '
    'kind INTEGER NOT NULL, '
    'state INTEGER NOT NULL DEFAULT $shelfBookWaiting, '
    'size INTEGER NOT NULL, '
    'modified INTEGER NOT NULL, '
    'added INTEGER NOT NULL, '
    'title TEXT, '
    'title_key TEXT NOT NULL, '
    'authors TEXT, '
    "author_key TEXT NOT NULL DEFAULT '$shelfNoKey', "
    'series TEXT, '
    "series_key TEXT NOT NULL DEFAULT '$shelfNoKey', "
    'series_index TEXT, '
    "series_index_key TEXT NOT NULL DEFAULT '', "
    'language TEXT, '
    'identifier TEXT, '
    'fingerprint TEXT, '
    '${_added(_addedColumns.keys).join(', ')})';

const String _createAuthors =
    'CREATE TABLE IF NOT EXISTS $shelfAuthorsTable ( '
    'book_id INTEGER NOT NULL, '
    'place INTEGER NOT NULL, '
    'name TEXT NOT NULL, '
    'name_key TEXT NOT NULL, '
    'PRIMARY KEY (book_id, place)) WITHOUT ROWID';

/// The orders the Shelf pages through, for every kind and for one; each ends
/// in what breaks its ties, the id last, so a page starts where the one
/// before ended without reading what is before it.
final List<String> _createIndexes = [
  _books('title', 'title_key, id'),
  _books('author', 'author_key, title_key, id'),
  _books('added', 'added, id'),
  _books('kind_title', 'kind, title_key, id'),
  _books('kind_author', 'kind, author_key, title_key, id'),
  _books('kind_added', 'kind, added, id'),
  _books('series', 'series_key, series_index_key, title_key, id'),
  _books('kind_series', 'kind, series_key, series_index_key, title_key, id'),
  _books('year', 'year_key, title_key, id'),
  _books('kind_year', 'kind, year_key, title_key, id'),
  _books('chapters', 'chapters_key, title_key, id'),
  _books('kind_chapters', 'kind, chapters_key, title_key, id'),
  _books('publisher', 'publisher_key, publisher', 'publisher_key IS NOT NULL'),
  _books('waiting', 'modified, id', 'state = $shelfBookWaiting'),
  _createAuthorsIndex,
];

const String _createAuthorsIndex =
    'CREATE INDEX IF NOT EXISTS shelf_authors_name ON $shelfAuthorsTable '
    '(name_key, book_id)';

String _books(String name, String columns, [String? where]) =>
    'CREATE INDEX IF NOT EXISTS shelf_books_$name ON $shelfBooksTable '
    '($columns)${where == null ? '' : ' WHERE $where'}';

/// Creates every index the tables lack: a file from before an index still
/// answers without it, only slower, and gets it when the tables are ensured.
Future<void> _ensureIndexes(DatabaseConnectionUser db) async {
  final rows = await db
      .customSelect("SELECT name FROM sqlite_master WHERE type = 'index'")
      .get();
  final have = {for (final row in rows) row.read<String>('name')};
  for (final statement in _createIndexes) {
    final name = RegExp('INDEX IF NOT EXISTS ([^ ]+)').firstMatch(statement)!;
    if (!have.contains(name[1])) await db.customStatement(statement);
  }
}

// `BookKind.stored`.
const int _epub = 0;
const int _comic = 2;

/// The stored kind of the file named [name] (`BookKind.stored`), NULL for a
/// file that is no book: `BookKind.of`, in SQL.
String _kindOf(String name) =>
    "CASE WHEN lower(substr($name, -5)) = '.epub' THEN $_epub "
    "WHEN lower(substr($name, -4)) = '.pdf' THEN 1 "
    "WHEN lower(substr($name, -4)) IN ('.cbz', '.cbr', '.cb7', '.cbt') "
    'THEN $_comic '
    'END';

String _isBook(String row) =>
    '$row.is_dir = 0 AND ${_kindOf('$row.name')} IS NOT NULL';

const String _columns = '(id, kind, size, modified, added, title_key)';

String _values(String row) =>
    '$row.id, ${_kindOf('$row.name')}, $row.size, $row.modified, '
    '$row.created, $row.name_key';

String _forget(String id) =>
    'DELETE FROM $shelfAuthorsTable WHERE book_id = $id; ';

final String _createAdd =
    'CREATE TRIGGER IF NOT EXISTS shelf_books_add AFTER INSERT ON notes '
    'WHEN ${_isBook('NEW')} BEGIN '
    'INSERT INTO $shelfBooksTable $_columns VALUES (${_values('NEW')}); END';

final String _createDrop =
    'CREATE TRIGGER IF NOT EXISTS shelf_books_drop AFTER DELETE ON notes '
    'WHEN ${_isBook('OLD')} BEGIN '
    '${_forget('OLD.id')}'
    'DELETE FROM $shelfBooksTable WHERE id = OLD.id; END';

/// A row written again: a file that is no book any more, or is another kind
/// of book, leaves the shelf; one that has become a book joins it; and one
/// that stays follows its name and waits to be read again when its size or
/// its time moved.
final String _createChange =
    'CREATE TRIGGER IF NOT EXISTS shelf_books_change AFTER UPDATE OF '
    'name, name_key, is_dir, size, modified, created ON notes '
    'WHEN (${_isBook('OLD')}) OR (${_isBook('NEW')}) BEGIN '
    'DELETE FROM $shelfAuthorsTable WHERE book_id = OLD.id AND NOT EXISTS ( '
    'SELECT 1 FROM $shelfBooksTable WHERE id = OLD.id '
    'AND NEW.is_dir = 0 AND kind IS ${_kindOf('NEW.name')}); '
    'DELETE FROM $shelfBooksTable WHERE id = OLD.id '
    'AND NOT (NEW.is_dir = 0 AND kind IS ${_kindOf('NEW.name')}); '
    'UPDATE $shelfBooksTable SET '
    'title_key = CASE WHEN title IS NULL THEN NEW.name_key ELSE title_key END, '
    'state = CASE WHEN size = NEW.size AND modified = NEW.modified '
    'THEN state ELSE $shelfBookWaiting END, '
    'fingerprint = CASE WHEN size = NEW.size AND modified = NEW.modified '
    'THEN fingerprint END, '
    'size = NEW.size, modified = NEW.modified, added = NEW.created '
    'WHERE id = NEW.id; '
    'INSERT INTO $shelfBooksTable $_columns SELECT ${_values('NEW')} '
    'WHERE ${_isBook('NEW')} '
    'AND NOT EXISTS (SELECT 1 FROM $shelfBooksTable WHERE id = NEW.id); END';

/// Makes the tables on a file whose `notes` is empty: a new one. Each
/// statement is a no-op where its object exists.
Future<void> createShelfBooks(DatabaseConnectionUser db) async {
  for (final statement in [
    _createBooks,
    _createAuthors,
    ..._createIndexes,
    _createAdd,
    _createDrop,
    _createChange,
  ]) {
    await db.customStatement(statement);
  }
}

/// The added columns the tables of a file lack: none when they are whole, null
/// when the file has no tables.
Future<List<String>?> _missingOf(DatabaseConnectionUser db) async {
  final rows = await db
      .customSelect("SELECT name FROM pragma_table_info('$shelfBooksTable')")
      .get();
  if (rows.isEmpty) return null;
  final has = {for (final row in rows) row.read<String>('name')};
  return [
    for (final column in _addedColumns.keys)
      if (!has.contains(column)) column,
  ];
}

/// Makes the tables on a file from before them, filled from the rows on hand
/// in the same transaction as the triggers, so no write falls between the
/// fill and the keeping; nothing where they are whole.
///
/// Tables from before a column get it, and the books that may say what goes
/// in it wait to be read again, once: they show what they did until then, by
/// the covers they have. A PDF says nothing of the kind, and a comic has no
/// chapters.
Future<void> ensureShelfBooks(GeneratedDatabase db) async {
  if ((await _missingOf(db))?.isEmpty ?? false) {
    await _ensureIndexes(db);
    return;
  }
  await db.transaction(() async {
    final missing = await _missingOf(db);
    if (missing == null) {
      await createShelfBooks(db);
      await db.customStatement(
        'INSERT INTO $shelfBooksTable $_columns SELECT ${_values('n')} '
        'FROM notes AS n WHERE ${_isBook('n')}',
      );
      return;
    }
    if (missing.isEmpty) {
      await _ensureIndexes(db);
      return;
    }
    for (final column in _added(missing)) {
      await db.customStatement(
        'ALTER TABLE $shelfBooksTable ADD COLUMN $column',
      );
    }
    await createShelfBooks(db);
    if (missing.contains(_chaptersKey)) {
      await db.customStatement(
        'UPDATE $shelfBooksTable SET $_chaptersKey = '
        'CASE WHEN $_chapters IS NULL THEN $shelfNoChaptersKey '
        'ELSE -$_chapters END',
      );
    }
    final chapters = missing.contains(_chapters);
    final older = missing.any(
      (column) => column != _chapters && column != _chaptersKey,
    );
    if (chapters || older) {
      await db.customStatement(
        'UPDATE $shelfBooksTable SET state = $shelfBookWaiting '
        'WHERE state = $shelfBookRead '
        'AND kind IN (${[_epub, if (older) _comic].join(', ')})',
      );
    }
  });
}

/// The word index of the PDFs and EPUBs of a library (#1510).
///
/// A file of its own, beside the library's index file, opened only while the
/// library's `searchBooks` switch is on and deleted when it goes off. Not
/// tables of the index: that file is dropped and rescanned at every schema
/// bump and every "rebuild index", re-reading notes takes minutes and a shelf
/// of PDFs hours; its one connection serves every keystroke and a book's
/// insert would hold it; and switched off, nothing of it is left to be paid
/// for or cleaned up.
///
/// Everything in it is derived: delete the file and the queue reads the files
/// again. Its version is its own, raised when what is extracted changes — the
/// layout below, the way a PDF page is read, and the conversion of an EPUB
/// (`epubConversionVersion`) — and an upgrade is a wipe, as the index's is.
library;

import 'package:drift/drift.dart';
import 'package:niman/src/epub/epub_document_cache.dart';

/// The shape of the tables below: raised when one changes.
const int bookIndexLayout = 1;

/// How the text of a PDF page is read and cleaned: raised when it would come
/// out different (the joining of a hyphenated line end, the page's text).
const int pdfExtractionVersion = 1;

/// The version the file is written at: its layout, the PDF extraction and the
/// EPUB conversion, so a change to any of them reads the shelf again.
const int bookIndexVersion =
    bookIndexLayout * 1000000 +
    pdfExtractionVersion * 1000 +
    epubConversionVersion;

/// Where a file is in the queue.
///
/// The value is stored: never renumber.
enum BookState {
  /// Not read yet, or to be read again.
  waiting,

  /// Read: its parts are in the index.
  read,

  /// Read, and it has no text (a scanned PDF: its OCR note is searched).
  noText,

  /// Could not be read; not tried again until the file changes.
  failed,
}

const String _createBooks =
    'CREATE TABLE IF NOT EXISTS books ( '
    'id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, '
    'path TEXT NOT NULL UNIQUE, '
    'name_key TEXT NOT NULL, '
    'size INTEGER NOT NULL, '
    'modified INTEGER NOT NULL, '
    'created INTEGER NOT NULL, '
    'state INTEGER NOT NULL, '
    'parts INTEGER NOT NULL DEFAULT 0, '
    'title TEXT, '
    'lang TEXT, '
    "stems TEXT NOT NULL DEFAULT '')";

const String _createParts =
    'CREATE TABLE IF NOT EXISTS book_parts ( '
    'id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, '
    'book_id INTEGER NOT NULL, '
    'ordinal INTEGER NOT NULL, '
    'place TEXT NOT NULL, '
    'label TEXT NOT NULL)';

/// The words of the parts, as the notes' are: contentless, the tokenizer and
/// the prefix lists of `notes_fts`.
const String _createPartsFts =
    'CREATE VIRTUAL TABLE IF NOT EXISTS parts_fts USING fts5( body, '
    "content = '', contentless_delete = 1, "
    "tokenize = 'unicode61 remove_diacritics 2', prefix = '2 3 4')";

/// The stems that differ from their word, as `stems_fts` has them.
const String _createPartStemsFts =
    'CREATE VIRTUAL TABLE IF NOT EXISTS part_stems_fts USING fts5( '
    "body_stem, content = '', contentless_delete = 1, "
    "tokenize = 'unicode61 remove_diacritics 2')";

/// The statements that make the tables: one row a book, one a part (a PDF
/// page, an EPUB chapter or the piece of one), and the word index of the
/// parts and the stems of its words.
const List<String> createBookTables = [
  _createBooks,
  'CREATE INDEX IF NOT EXISTS books_queue ON books (state, modified)',
  'CREATE INDEX IF NOT EXISTS books_name ON books (name_key)',
  _createParts,
  'CREATE INDEX IF NOT EXISTS book_parts_book ON book_parts (book_id, ordinal)',
  _createPartsFts,
  _createPartStemsFts,
];

/// The tables an upgrade drops.
const List<String> _allTables = [
  'part_stems_fts',
  'parts_fts',
  'book_parts',
  'books',
];

/// The books' own index file: connections to it are made with
/// `NativeDatabase` and `indexDatabaseSetup`, as the library's index is.
///
/// No drift tables: the statements are the ones above, and the readers and the
/// writer of them are `BookStore` and `BookQueries`.
class BookIndexDatabase extends GeneratedDatabase {
  /// Creates the index on top of [executor].
  new(super.executor);

  @override
  Iterable<TableInfo<Table, dynamic>> get allTables => const [];

  @override
  int get schemaVersion => bookIndexVersion;

  Future<void> _create(Migrator m) async {
    for (final statement in createBookTables) {
      await m.database.customStatement(statement);
    }
  }

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: _create,
    // Derived like the library's index: a wipe, and the queue fills it.
    onUpgrade: (m, from, to) async {
      for (final table in _allTables) {
        await m.database.customStatement('DROP TABLE IF EXISTS $table');
      }
      await _create(m);
    },
    beforeOpen: (details) async {
      // The pages of what was dropped go back to the file's free list.
      if (details.hadUpgrade) await customStatement('VACUUM');
    },
  );
}

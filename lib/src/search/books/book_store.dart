/// What the books' index keeps, and every change of it (#1510).
///
/// One row a book (`books`), one a part (`book_parts`), the words of the parts
/// in two full-text tables made as the notes' are. Every change of the state
/// is one transaction: a file's parts, its row and its place in the queue
/// move together or not at all, so a process killed in the middle leaves
/// either the file as it was or the file read.
library;

import 'package:drift/drift.dart';
import 'package:niman/src/core/name_sort_key.dart';
import 'package:niman/src/db/book_index_database.dart';
import 'package:niman/src/search/tokens/stem_language.dart';
import 'package:niman/src/search/tokens/stem_languages.dart';
import 'package:path/path.dart' as p;

/// A file of the shelf as the library's index lists it: its library-relative
/// path, size, and the seconds since the epoch it was changed and created at.
typedef ShelfFile = ({String path, int size, int modified, int created});

/// A book the queue is to read: the row, and the size and time the library's
/// index knew the file by. What is read is written only if the row still says
/// so.
typedef BookJob = ({int id, String path, int size, int modified});

/// One part of a book, as its columns are fed: a PDF page, an EPUB chapter or
/// the piece of one.
final class BookPartRow {
  /// A part at [place] (`page=34`), called [label] (the page number, the
  /// chapter's title), whose words are [body] and whose differing stems are
  /// [stems], both as the columns of the index are fed.
  const new({
    required this.place,
    required this.label,
    required this.body,
    this.stems = '',
  });

  /// The place the part is opened at, a link's fragment (`BookLocation`).
  final String place;

  /// What the part is called in a list of places.
  final String label;

  /// The part's words, CJK runs cut into bigrams.
  final String body;

  /// The stems of the words that differ from them, space-separated.
  final String stems;
}

/// What reading a file made.
final class BookExtract {
  /// The [parts] of a file, with its [title] and [language] when it names
  /// them; the stems were made with [signature].
  const new({
    required this.parts,
    this.title,
    this.language,
    this.signature = '',
  });

  /// The parts that have text, in reading order; none for a file without.
  final List<BookPartRow> parts;

  /// The book's own title, when it has one.
  final String? title;

  /// The language the book says it is written in, a BCP 47 tag.
  final String? language;

  /// The stemmers the stems were made with (`stemSignature`).
  final String signature;
}

/// How the shelf changed under a reconcile.
final class ShelfChange {
  /// A change of [added], [removed], [changed] and [moved] files.
  const new({
    this.added = 0,
    this.removed = 0,
    this.changed = 0,
    this.moved = 0,
    this.restemmed = 0,
    this.touched = const {},
  });

  /// Files new to the index, waiting to be read.
  final int added;

  /// Files that are gone, with their parts.
  final int removed;

  /// Files whose size or time changed: their parts are dropped and they wait.
  final int changed;

  /// Files at another path, whose rows were kept.
  final int moved;

  /// Books read with stemmers other than the ones now in effect: they wait
  /// again, their parts kept until the new ones land.
  final int restemmed;

  /// The rows that changed, moved, were removed or are to be read again: what
  /// the queue has learnt of them (that a file was busy) is old.
  final Set<int> touched;

  /// Whether anything changed.
  bool get any => added + removed + changed + moved + restemmed > 0;
}

/// What the queue has done: files by where they are.
final class BookCounts {
  /// The counts.
  const new({
    this.waiting = 0,
    this.read = 0,
    this.noText = 0,
    this.failed = 0,
    this.parts = 0,
  });

  /// Files not read yet.
  final int waiting;

  /// Files read, with text.
  final int read;

  /// Files read that have no text.
  final int noText;

  /// Files that could not be read.
  final int failed;

  /// The parts in the index.
  final int parts;

  /// Every file of the shelf.
  int get total => waiting + read + noText + failed;

  /// The files the queue is done with, one way or the other.
  int get done => read + noText + failed;
}

/// The books' index and what changes it.
final class BookStore {
  /// A store over [_db].
  const new(this._db);

  final BookIndexDatabase _db;

  static const int _waiting = 0;

  /// Makes the rows say what the shelf says: files that are new wait to be
  /// read, files that are gone take their parts with them, a file moved keeps
  /// its rows (same size and time, same name), a file changed waits again with
  /// its parts dropped, and a book read with other stemmers than [library]
  /// has now waits to be read again.
  ///
  /// One transaction: the shelf is read, the rows compared and every change
  /// made without anything between.
  Future<ShelfChange> reconcile(
    List<ShelfFile> shelf, {
    Set<StemLanguage> library = const {},
  }) => _db.transaction(() async {
    final rows = await _db
        .customSelect(
          'SELECT id, path, size, modified, created, state, lang, stems '
          'FROM books',
        )
        .get();
    final known = {for (final row in rows) row.read<String>('path'): row};
    final onShelf = {for (final file in shelf) file.path};
    final added = <ShelfFile>[];
    var changed = 0;
    var restemmed = 0;
    final touched = <int>{};
    for (final file in shelf) {
      final row = known[file.path];
      if (row == null) {
        added.add(file);
      } else if (row.read<int>('size') != file.size ||
          row.read<int>('modified') != file.modified) {
        changed++;
        touched.add(row.read<int>('id'));
        await _dropParts(row.read<int>('id'));
        await _db.customStatement(
          'UPDATE books SET size = ?, modified = ?, created = ?, state = ?, '
          "parts = 0, title = NULL, lang = NULL, stems = '' WHERE id = ?",
          [
            file.size,
            file.modified,
            file.created,
            _waiting,
            row.read<int>('id'),
          ],
        );
      } else {
        if (row.read<int>('created') != file.created) {
          await _db.customStatement(
            'UPDATE books SET created = ? WHERE id = ?',
            [file.created, row.read<int>('id')],
          );
        }
        if (row.read<int>('state') == BookState.read.index &&
            row.read<String>('stems') !=
                expectedStems(row.read<String?>('lang'), library)) {
          restemmed++;
          touched.add(row.read<int>('id'));
          await _db.customStatement('UPDATE books SET state = ? WHERE id = ?', [
            _waiting,
            row.read<int>('id'),
          ]);
        }
      }
    }
    final gone = [
      for (final row in rows)
        if (!onShelf.contains(row.read<String>('path'))) row,
    ];
    var moved = 0;
    var removed = 0;
    final fresh = [...added];
    for (final row in gone) {
      // A move keeps what the file is: its size, its time and its name.
      final at = fresh.indexWhere(
        (file) =>
            file.size == row.read<int>('size') &&
            file.modified == row.read<int>('modified') &&
            p.posix.basename(file.path) ==
                p.posix.basename(row.read<String>('path')),
      );
      touched.add(row.read<int>('id'));
      if (at < 0) {
        removed++;
        await _dropParts(row.read<int>('id'));
        await _db.customStatement('DELETE FROM books WHERE id = ?', [
          row.read<int>('id'),
        ]);
        continue;
      }
      final file = fresh.removeAt(at);
      moved++;
      await _db.customStatement(
        'UPDATE books SET path = ?, name_key = ?, created = ? WHERE id = ?',
        [
          file.path,
          nameSortKey(p.posix.basename(file.path)),
          file.created,
          row.read<int>('id'),
        ],
      );
    }
    for (final file in fresh) {
      await _db.customStatement(
        'INSERT INTO books (path, name_key, size, modified, created, state, '
        'parts, stems) VALUES (?, ?, ?, ?, ?, ?, 0, ?)',
        [
          file.path,
          nameSortKey(p.posix.basename(file.path)),
          file.size,
          file.modified,
          file.created,
          _waiting,
          '',
        ],
      );
    }
    return ShelfChange(
      added: fresh.length,
      removed: removed,
      changed: changed,
      moved: moved,
      restemmed: restemmed,
      touched: touched,
    );
  });

  /// The stemmers a book is read with, as `stemSignature` names them: those of
  /// its own [language] when it names one, else the [library]'s.
  static String expectedStems(String? language, Set<StemLanguage> library) =>
      stemSignature(stemLanguagesOfNote(language, library));

  /// The next book to read: the newest file waiting, not one of [skip].
  Future<BookJob?> next({Set<int> skip = const {}}) async {
    final skipped = skip.isEmpty ? '' : ' AND id NOT IN (${skip.join(', ')})';
    final rows = await _db
        .customSelect(
          'SELECT id, path, size, modified FROM books '
          'WHERE state = $_waiting$skipped '
          'ORDER BY modified DESC, id LIMIT 1',
        )
        .get();
    if (rows.isEmpty) return null;
    final row = rows.single;
    return (
      id: row.read<int>('id'),
      path: row.read<String>('path'),
      size: row.read<int>('size'),
      modified: row.read<int>('modified'),
    );
  }

  /// Writes what reading [job] made, replacing the book's parts, and answers
  /// whether it was written.
  ///
  /// Nothing is written when the row is not as the read began: the file was
  /// seen to change, or was forgotten, or has been read already, while this
  /// read was under way. The check and the write are one transaction.
  Future<bool> write(BookJob job, BookExtract extract) =>
      _db.transaction(() async {
        if (!await _unchanged(job)) return false;
        await _dropParts(job.id);
        final base = await _lastPartId();
        final parts = extract.parts;
        await _db.batch((batch) {
          for (var i = 0; i < parts.length; i++) {
            final id = base + i + 1;
            final part = parts[i];
            batch
              ..customStatement(
                'INSERT INTO book_parts (id, book_id, ordinal, place, label) '
                'VALUES (?, ?, ?, ?, ?)',
                [id, job.id, i, part.place, part.label],
              )
              ..customStatement(
                'INSERT INTO parts_fts (rowid, body) VALUES (?, ?)',
                [id, part.body],
              );
            if (part.stems.isNotEmpty) {
              batch.customStatement(
                'INSERT INTO part_stems_fts (rowid, body_stem) VALUES (?, ?)',
                [id, part.stems],
              );
            }
          }
        });
        await _db.customStatement(
          'UPDATE books SET state = ?, parts = ?, title = ?, lang = ?, '
          'stems = ? WHERE id = ?',
          [
            (parts.isEmpty ? BookState.noText : BookState.read).index,
            parts.length,
            extract.title,
            extract.language,
            extract.signature,
            job.id,
          ],
        );
        return true;
      });

  /// Records that [job] could not be read — [state] is [BookState.failed], or
  /// [BookState.noText] — unless the row has moved on; answers whether it was
  /// recorded. A file that failed waits for the file to change.
  Future<bool> settle(BookJob job, BookState state) =>
      _db.transaction(() async {
        if (!await _unchanged(job)) return false;
        await _dropParts(job.id);
        await _db.customStatement(
          'UPDATE books SET state = ?, parts = 0 WHERE id = ?',
          [state.index, job.id],
        );
        return true;
      });

  /// Whether the row of [job] is waiting still, for the file it was read as.
  Future<bool> _unchanged(BookJob job) async {
    final rows = await _db
        .customSelect(
          'SELECT 1 FROM books WHERE id = ? AND state = $_waiting '
          'AND size = ? AND modified = ?',
          variables: [
            Variable<int>(job.id),
            Variable<int>(job.size),
            Variable<int>(job.modified),
          ],
        )
        .get();
    return rows.isNotEmpty;
  }

  Future<int> _lastPartId() async {
    final rows = await _db
        .customSelect(
          "SELECT seq FROM sqlite_sequence WHERE name = 'book_parts'",
        )
        .get();
    return rows.isEmpty ? 0 : rows.single.read<int>('seq');
  }

  Future<void> _dropParts(int bookId) async {
    const ids = 'SELECT id FROM book_parts WHERE book_id = ?';
    await _db.customStatement('DELETE FROM parts_fts WHERE rowid IN ($ids)', [
      bookId,
    ]);
    await _db.customStatement(
      'DELETE FROM part_stems_fts WHERE rowid IN ($ids)',
      [bookId],
    );
    await _db.customStatement('DELETE FROM book_parts WHERE book_id = ?', [
      bookId,
    ]);
  }

  /// What the queue has done so far.
  Future<BookCounts> counts() async {
    final rows = await _db
        .customSelect(
          'SELECT state, count(*) AS c, sum(parts) AS parts FROM books '
          'GROUP BY state',
        )
        .get();
    var waiting = 0;
    var read = 0;
    var noText = 0;
    var failed = 0;
    var parts = 0;
    for (final row in rows) {
      final count = row.read<int>('c');
      parts += row.read<int?>('parts') ?? 0;
      switch (BookState.values[row.read<int>('state')]) {
        case BookState.waiting:
          waiting = count;
        case BookState.read:
          read = count;
        case BookState.noText:
          noText = count;
        case BookState.failed:
          failed = count;
      }
    }
    return BookCounts(
      waiting: waiting,
      read: read,
      noText: noText,
      failed: failed,
      parts: parts,
    );
  }
}

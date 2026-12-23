/// Writes what the book files say into the index (#1522).
library;

import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:niman/src/core/name_sort_key.dart';
import 'package:niman/src/db/shelf_books_table.dart';
import 'package:niman/src/shelf/book_author.dart';
import 'package:niman/src/shelf/book_details.dart';
import 'package:niman/src/shelf/book_kind.dart';

/// A file waiting to be read, as the index has it.
@immutable
final class ShelfBookJob {
  /// The file of the row [id].
  const new({
    required this.id,
    required this.path,
    required this.kind,
    required this.size,
    required this.modified,
  });

  /// The id of the file's row.
  final int id;

  /// The file's library-relative path.
  final String path;

  /// What the file is.
  final BookKind kind;

  /// Its size in the index.
  final int size;

  /// Its time in the index, in seconds since the epoch.
  final int modified;
}

/// The books waiting to be read, and the writing of what was read.
///
/// What is written is for the file as the job found it: a row that moved on
/// meanwhile — the file changed, or went — is left as it is, and its file
/// waits its turn again.
final class ShelfBookStore {
  /// A store over [_db], which must have the tables (`ensureShelfBooks`).
  const new(this._db);

  final GeneratedDatabase _db;

  /// The file changed last of those waiting, but for the ids in [skip]; null
  /// when none waits.
  Future<ShelfBookJob?> next({Set<int> skip = const {}}) async {
    final row = await _db
        .customSelect(
          'SELECT b.id, b.kind, b.size, b.modified, n.path '
          'FROM $shelfBooksTable AS b CROSS JOIN notes AS n ON n.id = b.id '
          'WHERE b.state = $shelfBookWaiting '
          // A JSON list and not a variable for each: there may be more files
          // to skip than a statement takes variables.
          'AND b.id NOT IN (SELECT value FROM json_each(?)) '
          'ORDER BY b.modified DESC, b.id DESC LIMIT 1',
          variables: [Variable.withString(jsonEncode(skip.toList()))],
        )
        .getSingleOrNull();
    if (row == null) return null;
    return ShelfBookJob(
      id: row.read<int>('id'),
      path: row.read<String>('path'),
      kind: BookKind.fromStored(row.read<int>('kind')),
      size: row.read<int>('size'),
      modified: row.read<int>('modified'),
    );
  }

  /// How many files wait to be read.
  Future<int> waiting() async {
    final row = await _db
        .customSelect(
          'SELECT count(*) AS c FROM $shelfBooksTable '
          'WHERE state = $shelfBookWaiting',
        )
        .getSingle();
    return row.read<int>('c');
  }

  /// Writes [details] for the file of [job]; false when the row is not as the
  /// job found it, and nothing was written.
  Future<bool> write(ShelfBookJob job, BookDetails details) =>
      _db.transaction(() async {
        final authors = _authorsOf(details);
        final title = _text(details.title);
        final series = _text(details.series);
        final index = series == null ? null : _text(details.seriesIndex);
        final publisher = _text(details.publisher);
        final year = details.year;
        final written = await _db.customUpdate(
          'UPDATE $shelfBooksTable SET state = $shelfBookRead, title = ?, '
          'title_key = coalesce(?, '
          '(SELECT name_key FROM notes WHERE notes.id = $shelfBooksTable.id)), '
          'authors = ?, author_key = ?, series = ?, series_key = ?, '
          'series_index = ?, series_index_key = ?, language = ?, '
          'identifier = ?, fingerprint = ?, year = ?, year_key = ?, '
          'publisher = ?, publisher_key = ?, chapters = ? $_asFound',
          variables: [
            Variable<String>(title),
            Variable<String>(title == null ? null : nameSortKey(title)),
            Variable<String>(
              authors.isEmpty
                  ? null
                  : jsonEncode([for (final author in authors) author.name]),
            ),
            Variable.withString(
              authors.isEmpty ? shelfNoKey : authors.first.sortKey,
            ),
            Variable<String>(series),
            Variable.withString(
              series == null ? shelfNoKey : nameSortKey(series),
            ),
            Variable<String>(index),
            Variable.withString(index == null ? '' : nameSortKey(index)),
            Variable<String>(_text(details.language)),
            Variable<String>(_text(details.identifier)),
            Variable<String>(details.fingerprint),
            Variable<int>(year),
            Variable.withInt(year == null ? shelfNoYearKey : -year),
            Variable<String>(publisher),
            Variable<String>(publisher == null ? null : nameSortKey(publisher)),
            Variable<int>(details.chapters),
            ..._asFoundArgs(job),
          ],
        );
        if (written == 0) return false;
        await _db.customStatement(
          'DELETE FROM $shelfAuthorsTable WHERE book_id = ?',
          [job.id],
        );
        for (final (place, author) in authors.indexed) {
          await _db.customStatement(
            'INSERT INTO $shelfAuthorsTable (book_id, place, name, name_key) '
            'VALUES (?, ?, ?, ?)',
            [job.id, place, author.name, author.sortKey],
          );
        }
        return true;
      });

  /// Says the file of [job] cannot be read: it is not tried again until it
  /// changes, and keeps what was read of it before. False as in [write].
  Future<bool> fail(ShelfBookJob job) async =>
      await _db.customUpdate(
        'UPDATE $shelfBooksTable SET state = $shelfBookFailed $_asFound',
        variables: _asFoundArgs(job),
      ) !=
      0;

  static const String _asFound =
      'WHERE id = ? AND kind = ? AND size = ? AND modified = ?';

  static List<Variable> _asFoundArgs(ShelfBookJob job) => [
    Variable.withInt(job.id),
    Variable.withInt(job.kind.stored),
    Variable.withInt(job.size),
    Variable.withInt(job.modified),
  ];

  /// The authors with a name, each once.
  static List<BookAuthor> _authorsOf(BookDetails details) {
    final seen = <String>{};
    return [
      for (final author in details.authors)
        if (_text(author.name) case final name? when seen.add(name))
          BookAuthor(name, fileAs: _text(author.fileAs)),
    ];
  }

  static String? _text(String? value) {
    final text = value?.trim() ?? '';
    return text.isEmpty ? null : text;
  }
}

/// What the Shelf reads of its books from the index (#1522). Nothing here
/// opens a book file.
library;

import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:niman/src/db/shelf_books_table.dart';
import 'package:niman/src/shelf/book_kind.dart';
import 'package:niman/src/shelf/shelf_book.dart';
import 'package:niman/src/shelf/shelf_book_order.dart';
import 'package:niman/src/shelf/shelf_book_page.dart';

/// The queries over the books of one library's index.
final class ShelfBookQueries {
  /// Queries [_db], which must have the tables (`ensureShelfBooks`).
  const new(this._db);

  final DatabaseConnectionUser _db;

  /// The most paths one statement names: under SQLite's bound on variables.
  static const int _pathsAtOnce = 400;

  static const String _select =
      'SELECT b.*, n.path FROM $shelfBooksTable AS b '
      'CROSS JOIN notes AS n ON n.id = b.id ';

  /// At most [limit] books in [order], of [kind] alone when it is given, from
  /// where the page before ended ([after], its `next`).
  Future<ShelfBookPage> page({
    required ShelfBookOrder order,
    BookKind? kind,
    ShelfBookCursor? after,
    int limit = 60,
  }) async {
    final columns = [for (final column in order.columns) 'b.$column'];
    final direction = order.descending ? ' DESC' : '';
    final than = order.descending ? '<' : '>';
    final marks = columns.map((_) => '?').join(', ');
    final where = [
      if (kind != null) 'b.kind = ?',
      if (after != null) '(${columns.join(', ')}) $than ($marks)',
    ];
    final rows = await _db
        .customSelect(
          '$_select${where.isEmpty ? '' : 'WHERE ${where.join(' AND ')} '}'
          'ORDER BY ${columns.map((column) => '$column$direction').join(', ')} '
          'LIMIT ?',
          variables: [
            if (kind != null) Variable.withInt(kind.stored),
            for (final value in after?.values ?? const <Object>[])
              Variable(value),
            // One more than asked for says whether there is a page after.
            Variable.withInt(limit + 1),
          ],
        )
        .get();
    final shown = rows.take(limit).toList();
    return ShelfBookPage(
      [for (final row in shown) _book(row)],
      next: rows.length <= limit
          ? null
          : ShelfBookCursor([
              for (final column in order.columns)
                shown.last.data[column]! as Object,
            ]),
    );
  }

  /// How many books of each kind there are; a kind with none is left out.
  Future<Map<BookKind, int>> counts() async {
    final rows = await _db
        .customSelect(
          'SELECT kind, count(*) AS c FROM $shelfBooksTable GROUP BY kind',
        )
        .get();
    return {
      for (final row in rows)
        BookKind.fromStored(row.read<int>('kind')): row.read<int>('c'),
    };
  }

  /// The books at [paths], library-relative, by path; one the index does not
  /// have is left out.
  Future<Map<String, ShelfBook>> byPaths(Iterable<String> paths) async {
    final asked = paths.toSet().toList();
    final found = <String, ShelfBook>{};
    for (var from = 0; from < asked.length; from += _pathsAtOnce) {
      final some = asked.skip(from).take(_pathsAtOnce).toList();
      final rows = await _db
          .customSelect(
            'SELECT b.*, n.path FROM notes AS n '
            'CROSS JOIN $shelfBooksTable AS b ON b.id = n.id '
            'WHERE n.path IN (${some.map((_) => '?').join(', ')})',
            variables: [for (final path in some) Variable.withString(path)],
          )
          .get();
      for (final row in rows) {
        final book = _book(row);
        found[book.path] = book;
      }
    }
    return found;
  }

  static ShelfBook _book(QueryRow row) => ShelfBook(
    id: row.read<int>('id'),
    path: row.read<String>('path'),
    kind: BookKind.fromStored(row.read<int>('kind')),
    title: row.readNullable<String>('title'),
    authors: switch (row.readNullable<String>('authors')) {
      final names? => (jsonDecode(names) as List<Object?>).cast<String>(),
      null => const [],
    },
    series: row.readNullable<String>('series'),
    seriesIndex: row.readNullable<String>('series_index'),
    language: row.readNullable<String>('language'),
    identifier: row.readNullable<String>('identifier'),
    fingerprint: row.readNullable<String>('fingerprint'),
  );
}

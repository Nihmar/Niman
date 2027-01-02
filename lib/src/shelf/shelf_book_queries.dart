/// What the Shelf reads of its books from the index (#1522). Nothing here
/// opens a book file.
library;

import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:niman/src/core/name_sort_key.dart';
import 'package:niman/src/db/shelf_books_table.dart';
import 'package:niman/src/shelf/book_kind.dart';
import 'package:niman/src/shelf/grid/shelf_name.dart';
import 'package:niman/src/shelf/shelf_book.dart';
import 'package:niman/src/shelf/shelf_book_order.dart';
import 'package:niman/src/shelf/shelf_book_page.dart';
import 'package:niman/src/shelf/shelf_book_page_query.dart';
import 'package:niman/src/shelf/shelf_book_where.dart';

/// A book as it is compared with the others: what the index holds of it, and
/// whether it still waits to be read. `authors` is the JSON list as stored.
typedef BookRow = ({
  int id,
  BookKind kind,
  bool waiting,
  String path,
  int size,
  String? title,
  String? authors,
  String? seriesIndex,
  String? language,
  String? identifier,
  String? fingerprint,
});

/// The queries over the books of one library's index.
final class ShelfBookQueries {
  /// Queries [_db], which must have the tables (`ensureShelfBooks`).
  const new(this._db);

  final DatabaseConnectionUser _db;

  /// The most paths one statement names: under SQLite's bound on variables.
  static const int _pathsAtOnce = 400;

  /// At most [limit] books in [order] that pass [where], from where the page
  /// before ended ([after], its `next`). [descending] reverses the order's
  /// own direction, but for the books without what it goes by, which stay
  /// last; null keeps it. [counted] are the reader's counts of chapters
  /// (`ShelfBookPageQuery.counted`).
  Future<ShelfBookPage> page({
    required ShelfBookOrder order,
    bool? descending,
    ShelfBookWhere where = const ShelfBookWhere(),
    Map<int, int> counted = const {},
    ShelfBookCursor? after,
    int limit = 60,
  }) async {
    if (where.isEmpty) return const ShelfBookPage([]);
    final query = ShelfBookPageQuery(
      order: order,
      descending: descending ?? order.descending,
      where: where,
      counted: counted,
    );
    final rows = <QueryRow>[];
    // The cursor is of the first stretch still to read; the next is read
    // from its start.
    var from = after;
    for (final stretch in query.stretches(after)) {
      // One more than asked for says whether there is a page after.
      final (statement, variables) = query.read(
        stretch,
        after: from,
        limit: limit + 1 - rows.length,
      );
      rows.addAll(
        await _db.customSelect(statement, variables: variables).get(),
      );
      if (rows.length > limit) break;
      from = null;
    }
    final shown = rows.take(limit).toList();
    return ShelfBookPage([
      for (final row in shown) _book(row),
    ], next: rows.length <= limit ? null : query.cursorOf(shown.last));
  }

  /// The paths of all the books that pass [where], in no order.
  Future<List<String>> paths({
    ShelfBookWhere where = const ShelfBookWhere(),
  }) async {
    if (where.isEmpty) return const [];
    final (from, sources) = where.from;
    final (conditions, values) = where.conditions;
    final rows = await _db
        .customSelect(
          'SELECT n.path $from${_where(conditions)}',
          variables: [...sources, ...values],
        )
        .get();
    return [for (final row in rows) row.read<String>('path')];
  }

  /// At most [limit] of the books [ids] that pass [where], in the order of
  /// [ids], from the one at [from]; each with its place in [ids].
  Future<List<({int place, ShelfBook book})>> ranked(
    List<int> ids, {
    ShelfBookWhere where = const ShelfBookWhere(),
    int from = 0,
    int limit = 60,
  }) async {
    if (from >= ids.length) return const [];
    final (conditions, values) = where.conditions;
    final author = where.among == null ? where.author : null;
    final rows = await _db
        .customSelect(
          'SELECT b.*, n.path, i.key AS place FROM json_each(?) AS i '
          'CROSS JOIN $shelfBooksTable AS b ON b.id = i.value '
          'CROSS JOIN notes AS n ON n.id = b.id '
          '${_where([...conditions, if (author != null) _by])}'
          'ORDER BY i.key LIMIT ?',
          variables: [
            Variable.withString(jsonEncode(ids.sublist(from))),
            ...values,
            if (author != null) Variable.withString(author),
            Variable.withInt(limit),
          ],
        )
        .get();
    return [
      for (final row in rows)
        (place: from + row.read<int>('place'), book: _book(row)),
    ];
  }

  static const String _by =
      'b.id IN (SELECT book_id FROM $shelfAuthorsTable WHERE name_key = ?)';

  static String _where(List<String> conditions) =>
      conditions.isEmpty ? '' : 'WHERE ${conditions.join(' AND ')} ';

  /// Every book, in no order, as it is compared with the others. The whole
  /// table is read: for a page that was asked for, and not while it scrolls.
  Future<List<BookRow>> traits() async {
    final rows = await _db
        .customSelect(
          'SELECT b.id, b.kind, b.state, b.size, b.title, b.authors, '
          'b.series_index, b.language, b.identifier, b.fingerprint, n.path '
          'FROM $shelfBooksTable AS b CROSS JOIN notes AS n ON n.id = b.id',
        )
        .get();
    return [
      for (final row in rows)
        (
          id: row.read<int>('id'),
          kind: BookKind.fromStored(row.read<int>('kind')),
          waiting: row.read<int>('state') == shelfBookWaiting,
          path: row.read<String>('path'),
          size: row.read<int>('size'),
          title: row.readNullable<String>('title'),
          authors: row.readNullable<String>('authors'),
          seriesIndex: row.readNullable<String>('series_index'),
          language: row.readNullable<String>('language'),
          identifier: row.readNullable<String>('identifier'),
          fingerprint: row.readNullable<String>('fingerprint'),
        ),
    ];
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

  /// The books among [paths], library-relative: each with its id and the key
  /// its title is ordered by. What is no book of the index is left out.
  Future<Map<String, ({int id, String titleKey})>> keysOf(
    Iterable<String> paths,
  ) async {
    final rows = await _db
        .customSelect(
          'SELECT n.path, b.id, b.title_key FROM json_each(?) AS i '
          'CROSS JOIN notes AS n ON n.path = i.value '
          'CROSS JOIN $shelfBooksTable AS b ON b.id = n.id',
          variables: [Variable.withString(jsonEncode(paths.toSet().toList()))],
        )
        .get();
    return {
      for (final row in rows)
        row.read<String>('path'): (
          id: row.read<int>('id'),
          titleKey: row.read<String>('title_key'),
        ),
    };
  }

  /// The authors with [matching] in their name, in the order they are filed.
  Future<List<ShelfName>> authors({String matching = '', int limit = 200}) =>
      _names(
        'SELECT min(name) AS name, name_key AS key, '
        'count(DISTINCT book_id) AS books FROM $shelfAuthorsTable ',
        name: 'name',
        key: 'name_key',
        matching: matching,
        limit: limit,
      );

  /// The series with [matching] in their name, in order.
  Future<List<ShelfName>> series({String matching = '', int limit = 200}) =>
      _names(
        'SELECT min(series) AS name, series_key AS key, count(*) AS books '
        'FROM $shelfBooksTable ',
        name: 'series',
        key: 'series_key',
        matching: matching,
        limit: limit,
        more: 'series IS NOT NULL',
      );

  /// The publishers with [matching] in their name, in order.
  Future<List<ShelfName>> publishers({
    String matching = '',
    int limit = 200,
  }) => _names(
    'SELECT min(publisher) AS name, publisher_key AS key, count(*) AS books '
    'FROM $shelfBooksTable ',
    name: 'publisher',
    key: 'publisher_key',
    matching: matching,
    limit: limit,
    more: 'publisher_key IS NOT NULL',
  );

  Future<List<ShelfName>> _names(
    String select, {
    required String name,
    required String key,
    required String matching,
    required int limit,
    String? more,
  }) async {
    const like = ShelfBookWhere.like;
    final has = '($key $like OR $name $like)';
    final words = matching.split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
    final rows = await _db
        .customSelect(
          '$select${_where([?more, for (final _ in words) has])}'
          'GROUP BY $key ORDER BY $key LIMIT ?',
          variables: [
            for (final word in words) ...[
              Variable.withString(
                ShelfBookWhere.likeAnywhere(nameSortKey(word)),
              ),
              Variable.withString(ShelfBookWhere.likeAnywhere(word)),
            ],
            Variable.withInt(limit),
          ],
        )
        .get();
    return [
      for (final row in rows)
        ShelfName(
          row.read<String>('name'),
          row.read<String>('key'),
          books: row.read<int>('books'),
        ),
    ];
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
    year: row.readNullable<int>('year'),
    publisher: row.readNullable<String>('publisher'),
    language: row.readNullable<String>('language'),
    identifier: row.readNullable<String>('identifier'),
    chapters: row.readNullable<int>('chapters'),
    fingerprint: row.readNullable<String>('fingerprint'),
  );
}

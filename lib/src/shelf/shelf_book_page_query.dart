/// The statements a page of the Shelf's books is read with (#1523).
library;

import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:niman/src/db/shelf_books_table.dart';
import 'package:niman/src/shelf/shelf_book_order.dart';
import 'package:niman/src/shelf/shelf_book_page.dart';
import 'package:niman/src/shelf/shelf_book_where.dart';

/// A stretch of an order, read one way through its index.
typedef ShelfBookStretch = ({bool descending, String? only});

/// The books that pass [where] in [order], one way or the other.
///
/// An order turned over is two stretches: the books that have what it goes
/// by, turned, and then the ones that have not, by title as ever. Read as one
/// they would come first, their key being the last there is.
final class ShelfBookPageQuery {
  /// The query of [order], turned over when [descending] is not its own
  /// direction.
  ///
  /// [counted] is how many chapters the reader counted in the books it
  /// opened, by id: the number their tile shows, which the order of the
  /// chapters goes by too, in place of the index's.
  const new({
    required this.order,
    required this.descending,
    required this.where,
    this.counted = const {},
  });

  /// The order.
  final ShelfBookOrder order;

  /// Whether the greatest key comes first.
  final bool descending;

  /// The books read.
  final ShelfBookWhere where;

  /// The reader's own counts of chapters, by the id of the book.
  final Map<int, int> counted;

  /// The column of a row that has its value for the first of the order's
  /// columns.
  static const String _first = 'order_key';

  /// What is read, one after the other, from where [after] is.
  List<ShelfBookStretch> stretches(ShelfBookCursor? after) {
    final unknown = order.unknown;
    if (unknown == null || descending == order.descending) {
      return [(descending: descending, only: null)];
    }
    return [
      if (after?.values.first != unknown) (descending: descending, only: '<'),
      (descending: order.descending, only: '='),
    ];
  }

  /// The statement that reads at most [limit] rows of [stretch], from where
  /// the row [after] of it is.
  (String, List<Variable>) read(
    ShelfBookStretch stretch, {
    required ShelfBookCursor? after,
    required int limit,
  }) {
    // The reader's counts, but for the books that do not pass.
    final own = order == ShelfBookOrder.chapters && counted.isNotEmpty
        ? where.within(counted.keys.toSet()).among!
        : const <int>{};
    final indexed = _select(
      where.without(own),
      key: 'b.${order.columns.first}',
      stretch: stretch,
      after: after,
      limit: limit,
    );
    if (own.isEmpty) return indexed;
    final byReader = _select(
      where.within(own),
      key: '-c.value',
      from: (
        'FROM json_each(?) AS c '
            'CROSS JOIN $shelfBooksTable AS b ON b.id = CAST(c.key AS INTEGER) '
            'CROSS JOIN notes AS n ON n.id = b.id ',
        [
          Variable.withString(
            jsonEncode({for (final id in own) '$id': counted[id]}),
          ),
        ],
      ),
      stretch: stretch,
      after: after,
      limit: limit,
    );
    return (
      'SELECT * FROM (${indexed.$1}) UNION ALL SELECT * FROM (${byReader.$1}) '
          'ORDER BY ${_by([_first, ...order.columns.skip(1)], stretch)} '
          'LIMIT ?',
      [...indexed.$2, ...byReader.$2, Variable.withInt(limit)],
    );
  }

  /// Where the page after [row], a row of [read], starts.
  ShelfBookCursor cursorOf(QueryRow row) => ShelfBookCursor([
    for (final column in [_first, ...order.columns.skip(1)])
      row.data[column]! as Object,
  ]);

  (String, List<Variable>) _select(
    ShelfBookWhere where, {
    required String key,
    required ShelfBookStretch stretch,
    required ShelfBookCursor? after,
    required int limit,
    (String, List<Variable>)? from,
  }) {
    final (source, sources) = from ?? where.from;
    final (conditions, values) = where.conditions;
    final columns = [
      key,
      for (final column in order.columns.skip(1)) 'b.$column',
    ];
    final than = stretch.descending ? '<' : '>';
    final marks = columns.map((_) => '?').join(', ');
    final all = [
      ...conditions,
      if (stretch.only case final only?) '$key $only ?',
      if (after != null) '(${columns.join(', ')}) $than ($marks)',
    ];
    return (
      'SELECT b.*, n.path, $key AS $_first $source'
          '${all.isEmpty ? '' : 'WHERE ${all.join(' AND ')} '}'
          'ORDER BY ${_by(columns, stretch)} LIMIT ?',
      [
        ...sources,
        ...values,
        if (stretch.only != null) Variable(order.unknown),
        for (final value in after?.values ?? const <Object>[]) Variable(value),
        Variable.withInt(limit),
      ],
    );
  }

  static String _by(List<String> columns, ShelfBookStretch stretch) {
    final way = stretch.descending ? ' DESC' : '';
    return columns.map((column) => '$column$way').join(', ');
  }
}

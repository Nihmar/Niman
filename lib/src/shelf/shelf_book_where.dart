/// Which books a query of the Shelf reads (#1523).
library;

import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:niman/src/core/name_sort_key.dart';
import 'package:niman/src/db/shelf_books_table.dart';
import 'package:niman/src/shelf/book_kind.dart';

/// The condition of a query, made of what the index holds of the books (their
/// kind, authors, series and words) and of sets of them worked out elsewhere.
final class ShelfBookWhere {
  /// The books that pass everything given; nothing is every book.
  const new({
    this.kind,
    this.author,
    this.series,
    this.text = '',
    this.among,
    this.except = const {},
  });

  /// The kind.
  final BookKind? kind;

  /// The key of an author (`BookAuthor.sortKey`).
  final String? author;

  /// The key of a series.
  final String? series;

  /// Words, each to be found somewhere in the title or in an author: the
  /// file's name stands for the title of a book without one.
  final String text;

  /// The ids the books are among; null for any.
  final Set<int>? among;

  /// The ids left out.
  final Set<int> except;

  /// Whether no book can pass.
  bool get isEmpty => among?.isEmpty ?? false;

  /// This with [ids] left out too.
  ShelfBookWhere without(Set<int> ids) => ids.isEmpty
      ? this
      : ShelfBookWhere(
          kind: kind,
          author: author,
          series: series,
          text: text,
          among: among?.difference(ids),
          except: among == null ? {...except, ...ids} : except,
        );

  /// This with only the books [ids] left.
  ShelfBookWhere within(Set<int> ids) => ShelfBookWhere(
    kind: kind,
    author: author,
    series: series,
    text: text,
    among: (among ?? ids).intersection(ids).difference(except),
  );

  /// What the books are read from as `b`, with the file's row as `n`. The
  /// smallest set there is leads, so that a filter that keeps a few books
  /// reads those few, and not an order of them all.
  (String, List<Variable>) get from {
    const joined =
        'CROSS JOIN $shelfBooksTable AS b ON b.id = i.id '
        'CROSS JOIN notes AS n ON n.id = b.id ';
    if (among case final ids?) {
      return (
        'FROM (SELECT value AS id FROM json_each(?)) AS i $joined',
        [Variable.withString(jsonEncode(ids.toList()))],
      );
    }
    if (author case final key?) {
      return (
        'FROM (SELECT DISTINCT book_id AS id FROM $shelfAuthorsTable '
            'WHERE name_key = ?) AS i $joined',
        [Variable.withString(key)],
      );
    }
    return (
      'FROM $shelfBooksTable AS b CROSS JOIN notes AS n ON n.id = b.id ',
      const [],
    );
  }

  /// The conditions, on `b` and `n`, with their values in order.
  (List<String>, List<Variable>) get conditions {
    final where = <String>[];
    final values = <Variable>[];
    if (kind case final kind?) {
      where.add('b.kind = ?');
      values.add(Variable.withInt(kind.stored));
    }
    if (series case final key?) {
      where.add('b.series_key = ?');
      values.add(Variable.withString(key));
    }
    // With [among] given, the author is not what leads the query.
    if (author case final key? when among != null) {
      where.add('EXISTS (${_authorOf('a.name_key = ?')})');
      values.add(Variable.withString(key));
    }
    if (except.isNotEmpty) {
      where.add('b.id NOT IN (SELECT value FROM json_each(?))');
      values.add(Variable.withString(jsonEncode(except.toList())));
    }
    for (final word in _words) {
      final (condition, args) = _has(word);
      where.add(condition);
      values.addAll(args);
    }
    return (where, values);
  }

  Iterable<String> get _words =>
      text.split(RegExp(r'\s+')).where((word) => word.isNotEmpty);

  static String _authorOf(String condition) =>
      'SELECT 1 FROM $shelfAuthorsTable AS a '
      'WHERE a.book_id = b.id AND $condition';

  /// Whether [word] is in the title or in an author. The keys find it whatever
  /// its case and its accents; the names as they are written find a piece of a
  /// number, which a key writes with its length before it (`nameSortKey`).
  static (String, List<Variable>) _has(String word) {
    final key = Variable.withString(likeAnywhere(nameSortKey(word)));
    final written = Variable.withString(likeAnywhere(word));
    return (
      '(b.title_key $like OR coalesce(b.title, n.name) $like '
          'OR EXISTS (${_authorOf('(a.name_key $like OR a.name $like)')}))',
      [key, written, key, written],
    );
  }

  /// A comparison with a pattern of [likeAnywhere].
  static const String like = r"LIKE ? ESCAPE '\'";

  /// The pattern, for [like], of [text] anywhere.
  static String likeAnywhere(String text) =>
      '%${text.replaceAllMapped(RegExp(r'[\\%_]'), (m) => '\\${m[0]}')}%';
}

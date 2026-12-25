/// The order a search asks for in its own text (#1598): `sort:when`, and
/// `sort:-words` for the greatest first.
library;

import 'package:niman/src/search/query/query_filter.dart' show QuerySpan;
import 'package:niman/src/search/query/query_filter_sql.dart';

/// The words of the grammar that order by the note itself, and the column each
/// is; anything else is a property.
const Map<String, String> sortColumns = {
  'modified': 'notes.modified',
  'created': 'notes.created',
  'words': 'notes.words',
  'name': 'notes.name_key',
  'title': 'notes.name_key',
};

/// An order by a property of the notes, or by one of [sortColumns].
///
/// The numbers of a property go by their size and its days by the calendar, a
/// text by its letters; the notes without it are last, whichever way it goes.
final class QuerySort {
  /// By [key], the greatest first with [down].
  const new(this.key, {this.down = false, this.span});

  /// The property, lowercased, or one of [sortColumns].
  final String key;

  /// Whether the greatest is first.
  final bool down;

  /// Where it was typed; null for one that was not.
  final QuerySpan? span;

  /// The column of the note it goes by; null for a property.
  String? get column => sortColumns[key];

  String get _way => down ? ' DESC' : '';

  /// The rows of `notes` that have what it orders by: the tables they are read
  /// out of, the condition for it, and the order.
  ///
  /// A property is walked in its index, so the first notes of a million are
  /// found without ordering the rest. One with several values goes by the first
  /// of them in the alphabet.
  ({String from, String where, String by}) having(SqlArgs args) {
    if (column case final column?) {
      return (
        from: 'notes',
        where: '$column IS NOT NULL',
        by: '$column$_way, notes.id$_way',
      );
    }
    return (
      from:
          'frontmatter_fields o '
          'CROSS JOIN notes ON notes.id = o.note_id',
      where:
          'o.key = ${args.add(key)} AND o.value = '
          '(SELECT min(p.value) FROM frontmatter_fields p '
          'WHERE p.note_id = o.note_id AND p.key = o.key)',
      by: 'o.number$_way, o.day$_way, o.value$_way, o.note_id$_way',
    );
  }

  /// The condition for the notes that do not have it.
  String lacking(SqlArgs args) => column != null
      ? '$column IS NULL'
      : 'NOT EXISTS (SELECT 1 FROM frontmatter_fields o '
            'WHERE o.note_id = notes.id AND o.key = ${args.add(key)})';

  /// The whole order over rows of `notes` found in some other way.
  String over(SqlArgs args) {
    if (column case final column?) {
      return '$column IS NULL, $column$_way, notes.id$_way';
    }
    final ref = args.add(key);
    String first(String column) =>
        '(SELECT o.$column FROM frontmatter_fields o '
        'WHERE o.note_id = notes.id AND o.key = $ref '
        'ORDER BY o.value LIMIT 1)$_way';
    return '${lacking(args)}, '
        '${first('number')}, ${first('day')}, ${first('value')}, notes.path';
  }
}

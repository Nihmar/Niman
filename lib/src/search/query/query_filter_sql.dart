/// A filter as a condition on the index's tables (#1502).
///
/// Every condition goes through an index the tables already have: the tag
/// and field rows by their primary key, `fields_key_value` and
/// `fields_key_worth`, the folder by
/// the unique `path`, the dates by `notes_recent` (and `notes_created`), the
/// links by `links_to` and the primary key of `note_links`. Values are always
/// bound, never written into the statement.
library;

import 'package:niman/src/frontmatter/field_worth.dart';
import 'package:niman/src/links/link_kind.dart';
import 'package:niman/src/search/query/query_filter.dart';

/// The values a statement binds, numbered in the order they are added.
final class SqlArgs {
  /// No values yet.
  new();

  final List<Object?> _values = [];

  /// The values, for the statement's variables.
  List<Object?> get values => _values;

  /// Binds [value] and returns the placeholder that names it.
  String add(Object? value) {
    _values.add(value);
    return '?${_values.length}';
  }
}

/// The condition [filter] puts on `notes`, binding its values in [args].
String filterSql(
  QueryFilter filter,
  SqlArgs args, {
  Map<String, List<String>> folders = const {},
}) {
  final condition = switch (filter.kind) {
    FilterKind.tag =>
      'EXISTS (SELECT 1 FROM note_tags t '
          'WHERE t.note_id = notes.id AND t.tag = ${args.add(filter.value)})',
    FilterKind.field => _field(filter, args),
    FilterKind.folder => _folder(filter, args, folders),
    FilterKind.modified => _dates('notes.modified', filter, args),
    FilterKind.created => _dates('notes.created', filter, args),
    FilterKind.hasLinks =>
      'EXISTS (SELECT 1 FROM note_links l '
          'WHERE l.from_note = notes.id AND l.kind IN ${LinkKind.linksSql})',
    // In the words of the index `notes_tasks`; a note not read yet has none.
    FilterKind.hasTasks =>
      filter.negated
          ? '(ifnull(notes.open_tasks, 0) > 0)'
          : 'notes.open_tasks > 0',
    FilterKind.linksTo => _linksTo(filter, args),
  };
  return filter.negated ? 'NOT $condition' : condition;
}

/// The notes with a value in the range: read out of `fields_key_worth`, a seek
/// for the numbers and one for the days, and never value by value.
String _compared(QueryFilter filter, FieldRange range, SqlArgs args) {
  String between(
    String column,
    Object? from,
    Object? to,
    String over,
    String under,
  ) => [
    if (from != null) '$column $over ${args.add(from)}',
    if (to != null) '$column $under ${args.add(to)}',
  ].join(' AND ');
  // What a note counts, and no property of it.
  if (filter.key == 'words') {
    final (:from, :to, :withFrom, :withTo) = range.number!;
    final words = between(
      'notes.words',
      from,
      to,
      withFrom ? '>=' : '>',
      withTo ? '<=' : '<',
    );
    return '($words)';
  }
  final key = args.add(filter.key);
  final parts = [
    if (range.number case (
      :final from,
      :final to,
      :final withFrom,
      :final withTo,
    ))
      between('number', from, to, withFrom ? '>=' : '>', withTo ? '<=' : '<'),
    if (range.day case (:final from, :final until))
      'number IS NULL AND ${between('day', from, until, '>=', '<')}',
  ];
  final ids = [
    for (final part in parts)
      'SELECT note_id FROM frontmatter_fields WHERE key = $key AND $part',
  ].join(' UNION ALL ');
  return 'notes.id IN ($ids)';
}

/// The ways [value] is looked for. The column is NOCASE, which folds A–Z alone:
/// a word with any other letter is asked for as typed, in small letters, in
/// capitals and with a capital first, each an equality the index answers.
///
/// ponytail: `ÉcOlE` typed otherwise is missed; a folded column would find it,
/// for a schema bump and a rescan.
Set<String> _spellings(String value) {
  final small = value.toLowerCase();
  if (small.codeUnits.every((unit) => unit < 0x80)) return {small};
  final first = String.fromCharCode(small.runes.first);
  return {
    value,
    small,
    value.toUpperCase(),
    first.toUpperCase() + small.substring(first.length),
  };
}

String _field(QueryFilter filter, SqlArgs args) {
  if (filter.range case final range?) return _compared(filter, range, args);
  final key = args.add(filter.key);
  final value = filter.value.trim();
  // An argument the statement has no place for fails it.
  final valued = value.isEmpty
      ? ''
      : " AND f.value IN (${_spellings(value).map(args.add).join(', ')})";
  return 'EXISTS (SELECT 1 FROM frontmatter_fields f '
      'WHERE f.note_id = notes.id AND f.key = $key$valued)';
}

/// Under the folder: a range of the unique `path` index, `folder/` up to
/// `folder0` (`0` follows `/`), with no LIKE and nothing to escape. The folder
/// is typed in any case: [folders] says which real paths the typed one names
/// (`resolveFolders`), none when the library has no such folder.
String _folder(
  QueryFilter filter,
  SqlArgs args,
  Map<String, List<String>> folders,
) {
  final real = folders[filter.value] ?? [filter.value];
  if (real.isEmpty) return '(0)';
  final ranges = <String>[];
  for (final path in real) {
    final from = args.add('$path/');
    final to = args.add('${path}0');
    ranges.add('(notes.path >= $from AND notes.path < $to)');
  }
  return '(${ranges.join(' OR ')})';
}

String _dates(String column, QueryFilter filter, SqlArgs args) {
  final parts = <String>[
    if (filter.from case final from?) '$column >= ${args.add(_seconds(from))}',
    if (filter.until case final until?)
      '$column < ${args.add(_seconds(until))}',
  ];
  return '(${parts.join(' AND ')})';
}

/// How the index stores a time: seconds since the epoch.
int _seconds(DateTime time) => time.millisecondsSinceEpoch ~/ 1000;

/// The notes with a link to the note: found by name (any of its stems or
/// aliases) or, when the target has a folder in it, by path.
String _linksTo(QueryFilter filter, SqlArgs args) {
  final target = filter.value;
  final String targets;
  if (target.contains('/')) {
    final bare = args.add(target);
    final withExt = args.add('$target.md');
    targets = 'SELECT id FROM notes WHERE path = $bare OR path = $withExt';
  } else {
    targets =
        'SELECT note_id FROM note_stems WHERE stem = '
        '${args.add(target.toLowerCase())}';
  }
  return 'notes.id IN (SELECT l.from_note FROM note_links l '
      'WHERE l.to_note IN ($targets) AND l.kind IN ${LinkKind.linksSql})';
}

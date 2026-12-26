/// What a `view` block looks for, said in pieces a form can hold (#1599).
library;

import 'package:meta/meta.dart';
import 'package:niman/src/frontmatter/field_worth.dart' show parseFieldRange;
import 'package:niman/src/search/query/query_parser.dart';
import 'package:niman/src/search/query/search_query.dart';

/// What a condition asks of a property.
enum ViewTest {
  /// It has the value.
  equals,

  /// It has not.
  differs,

  /// The note has the property.
  has,

  /// It has not.
  lacks;

  /// Whether it compares with a value.
  bool get compares => this == equals || this == differs;

  bool get _negated => this == differs || this == lacks;
}

/// One thing asked of the notes: a property, lowercased, and what of it.
typedef ViewCondition = ({String key, ViewTest test, String value});

/// A query of the search box taken apart: the kinds of note, the conditions on
/// their properties, all to hold together, and [rest], the text that is
/// neither.
@immutable
final class ViewFind {
  /// The query of these pieces.
  const new({
    this.kinds = const [],
    this.conditions = const [],
    this.rest = '',
  });

  /// Takes [find] apart, in a library whose properties are [fieldKeys]. One
  /// that would not mean the same put together again is all [rest].
  factory read(String find, {required Set<String> fieldKeys}) {
    final query = parseQuery(find, fieldKeys: fieldKeys);
    var kinds = const <String>[];
    final conditions = <ViewCondition>[];
    final taken = <QuerySpan>[];
    for (final group in query.filterGroups) {
      if (kinds.isEmpty && group.every(_isKind)) {
        kinds = [for (final filter in group) filter.value];
      } else if (group.length == 1 &&
          group.single.kind == FilterKind.field &&
          group.single.range == null) {
        final QueryFilter(:key, :value, :negated) = group.single;
        conditions.add((
          key: key,
          value: value,
          test: value.isEmpty
              ? (negated ? ViewTest.lacks : ViewTest.has)
              : (negated ? ViewTest.differs : ViewTest.equals),
        ));
      } else {
        continue;
      }
      taken.add((start: group.first.span.start, end: group.last.span.end));
    }
    final rest = StringBuffer();
    var from = 0;
    for (final span in taken..sort((a, b) => a.start.compareTo(b.start))) {
      rest.write('${find.substring(from, span.start).trim()} ');
      from = span.end;
    }
    rest.write(find.substring(from).trim());
    final made = ViewFind(
      kinds: kinds,
      conditions: conditions,
      rest: rest.toString().trim(),
    );
    final again = parseQuery(made.text(fieldKeys), fieldKeys: fieldKeys);
    return _meaning(again) == _meaning(query)
        ? made
        : ViewFind(rest: find.trim());
  }

  static bool _isKind(QueryFilter filter) =>
      filter.kind == FilterKind.field &&
      filter.key == 'type' &&
      filter.value.isNotEmpty &&
      filter.range == null &&
      !filter.negated;

  static String _meaning(SearchQuery query) => [
    ...[
      for (final group in query.filterGroups)
        [for (final filter in group) filter.label].join('|'),
    ]..sort(),
    query.containsText,
    for (final word in query.excluded) '-${word.text}',
    if (query.sort case final sort?) 'sort:${sort.down}${sort.key}',
  ].join('\n');

  /// The `type:` of the notes, any of them; none for notes of every kind.
  final List<String> kinds;

  /// What is asked of their properties.
  final List<ViewCondition> conditions;

  /// What is asked besides, in the language of the search box.
  final String rest;

  /// This, with other pieces.
  ViewFind copyWith({
    List<String>? kinds,
    List<ViewCondition>? conditions,
    String? rest,
  }) => ViewFind(
    kinds: kinds ?? this.kinds,
    conditions: conditions ?? this.conditions,
    rest: rest ?? this.rest,
  );

  /// The query, in the language of the search box of a library whose
  /// properties are [fieldKeys]. A condition with nothing to compare with yet
  /// asks nothing.
  String text(Set<String> fieldKeys) => [
    if (kinds.isNotEmpty)
      [for (final kind in kinds) 'type:${_quoted(kind)}'].join(' OR '),
    for (final (:key, :test, :value) in conditions)
      if (!test.compares || value.trim().isNotEmpty)
        '${test._negated ? '-' : ''}${_asked(key, test, value, fieldKeys)}',
    if (rest.trim().isNotEmpty) rest.trim(),
  ].join(' ');

  /// `key:value` reads as a filter only for a property some note has, and not
  /// for the words of the search; `key = value` always does.
  static String _asked(
    String key,
    ViewTest test,
    String value,
    Set<String> fieldKeys,
  ) => !test.compares
      ? '$key=""'
      : key == 'type' || (fieldKeys.contains(key) && !_words.contains(key))
      ? '$key:${_quoted(value)}'
      : '$key = ${_quoted(value)}';

  static const _words = {
    'in',
    'path',
    'modified',
    'created',
    'has',
    'linksto',
    'sort',
  };

  static String _quoted(String value) {
    final text = value.trim();
    return parseFieldRange(text) == null ? QueryFilter.quote(text) : '"$text"';
  }
}

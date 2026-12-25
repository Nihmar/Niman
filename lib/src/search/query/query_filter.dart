/// One recognised filter of a typed search, kept with where it sits in the
/// text so the UI can show it as a chip and take it out again (#1502).
library;

import 'package:niman/src/frontmatter/field_worth.dart';

/// Where a token sits in the typed text: `start` inclusive, `end` exclusive.
typedef QuerySpan = ({int start, int end});

/// What a filter asks of a note.
enum FilterKind {
  /// Carries the tag, `#work`.
  tag,

  /// A frontmatter field holds a value (or has any), `status:draft`.
  field,

  /// Sits under a folder, `in:Projects/2026`.
  folder,

  /// Was last modified in a span of time, `modified:>2026-11-01`.
  modified,

  /// Was created in a span of time, `created:2026`.
  created,

  /// Links to another note, `has:link`.
  hasLinks,

  /// Has a task still to do, `has:task`.
  hasTasks,

  /// Holds a link to a note, `linksto:[[Note]]`.
  linksTo,
}

/// A filter of a search query.
///
/// One class for every kind, a few fields each: the parser builds them, the
/// compiler turns each into a condition on the index's tables
/// (`query_filter_sql.dart`), and the chips show [label].
final class QueryFilter {
  /// A filter of [kind] asking [value] of [key], found at [span].
  const new({
    required this.kind,
    required this.span,
    this.negated = false,
    this.key = '',
    this.value = '',
    this.from,
    this.until,
    this.range,
  });

  /// What the filter asks.
  final FilterKind kind;

  /// Where the filter was typed, with its `-` when it has one.
  final QuerySpan span;

  /// Whether the notes it names are left out (`-#draft`).
  final bool negated;

  /// The frontmatter key, lowercased ([FilterKind.field]).
  final String key;

  /// The tag (normalised), the field's value (empty: any value), the folder
  /// (no leading or trailing slash), the link's target as typed, or a date
  /// as typed (`>2026-11-01`).
  final String value;

  /// The date the span of time starts on, inclusive; null for open-ended.
  final DateTime? from;

  /// The date the span of time ends on, exclusive; null for open-ended.
  final DateTime? until;

  /// The numbers and the days the value of a [FilterKind.field] is asked to be
  /// among, `words:>1000` (#1598); null when it is asked to be [value].
  final FieldRange? range;

  /// The filter as it is typed: what a chip shows, and what the Filters menu
  /// writes into the box.
  String get label {
    final sign = negated ? '-' : '';
    return switch (kind) {
      FilterKind.tag => '$sign#$value',
      FilterKind.field =>
        value.isEmpty ? '$sign$key:*' : '$sign$key:${quote(value)}',
      FilterKind.folder => '${sign}in:${quote(value)}',
      FilterKind.modified => '${sign}modified:$value',
      FilterKind.created => '${sign}created:$value',
      FilterKind.hasLinks => '${sign}has:link',
      FilterKind.hasTasks => '${sign}has:task',
      FilterKind.linksTo => '${sign}linksto:[[$value]]',
    };
  }

  /// [text] in quotes when it has a space or a quote, so it reads back as
  /// one value: a quote inside is doubled, and the parser takes the pair for
  /// the one quote it stands for.
  static String quote(String text) => text.contains(RegExp(r'[\s"]'))
      ? '"${text.replaceAll('"', '""')}"'
      : text;
}

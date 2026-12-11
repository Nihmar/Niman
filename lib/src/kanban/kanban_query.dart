import 'package:niman/src/frontmatter/parser.dart'
    show frontmatterBlock, normalizeTag;
import 'package:yaml/yaml.dart';

/// The frontmatter field a board over a tag groups its cards by when the
/// board names none.
const String defaultQueryField = 'status';

/// A board over a tag query (#1489): its cards are the notes carrying a tag,
/// and its columns the values of one frontmatter field of those notes.
///
/// ```yaml
/// ---
/// type: kanban
/// query: #work
/// group: status
/// columns: [To do, Doing, Done]
/// ---
/// ```
///
/// `query:` is the tag, written as it is in a note (`#work`); `group:` is
/// the field of the cards' notes the columns stand for (`status` when it is
/// absent); `columns:` lists the values in the order the board shows them.
/// The note's body is not read: the board is the query.
final class KanbanQuery {
  /// Creates a query board.
  const new({required this.tag, required this.field, required this.columns});

  /// The tag, normalized and without the `#`.
  final String tag;

  /// The frontmatter field the columns stand for, as the board writes it.
  final String field;

  /// The column names, in the board's order: the values the field takes.
  final List<String> columns;
}

/// The query board [text] declares, or null when its frontmatter has no
/// `query:` that names a tag.
///
/// `query: #work` is read from the line, not from the YAML: a `#` after the
/// colon opens a YAML comment, so the value of that key reads as nothing
/// there. A quoted `query: "#work"` is the same board.
KanbanQuery? readKanbanQuery(String text) {
  final block = frontmatterBlock(text);
  if (block == null || !block.text.contains('query')) return null;
  final tag = _queryTag(block.text);
  if (tag == null) return null;
  final Object? doc;
  try {
    doc = loadYaml(block.text);
  } on Object {
    return null;
  }
  final map = doc is Map ? doc : const <Object?, Object?>{};
  final group = '${map['group'] ?? ''}'.trim();
  return KanbanQuery(
    tag: tag,
    field: group.isEmpty ? defaultQueryField : group,
    columns: _columnNames(map['columns']),
  );
}

final RegExp _queryLine = RegExp(r'^query\s*:\s*(.*)$', caseSensitive: false);

String? _queryTag(String block) {
  for (final raw in block.split('\n')) {
    final match = _queryLine.firstMatch(raw.trimRight());
    if (match == null) continue;
    var value = match.group(1)!.trim();
    if (value.length >= 2 &&
        (value.startsWith('"') && value.endsWith('"') ||
            value.startsWith("'") && value.endsWith("'"))) {
      value = value.substring(1, value.length - 1).trim();
    }
    if (!value.startsWith('#')) return null;
    final tag = normalizeTag(value.split(RegExp(r'\s+')).first);
    return tag.isEmpty ? null : tag;
  }
  return null;
}

List<String> _columnNames(Object? raw) {
  final names = <String>[];
  final seen = <String>{};
  if (raw is List) {
    for (final item in raw) {
      final name = '$item'.trim();
      if (item != null && name.isNotEmpty && seen.add(name.toLowerCase())) {
        names.add(name);
      }
    }
  }
  return names;
}

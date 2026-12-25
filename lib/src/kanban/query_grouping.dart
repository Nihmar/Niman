import 'package:niman/src/frontmatter/edit.dart';
import 'package:niman/src/frontmatter/parser.dart' show frontmatterBlock;
import 'package:niman/src/frontmatter/typed_fields.dart';
import 'package:niman/src/frontmatter/yaml_scalar.dart' show yamlString;
import 'package:niman/src/kanban/kanban_query.dart';
import 'package:niman/src/kanban/query_column.dart';
import 'package:niman/src/kanban/query_note.dart';

/// The columns of [query] over [notes] (#1489): one per listed value, in the
/// order listed, with the notes whose field says it (case apart), and in
/// front of them, only when it holds a note, the unsorted column.
List<QueryColumn> groupQueryCards(KanbanQuery query, List<QueryNote> notes) {
  final byName = <String, List<QueryNote>>{
    for (final name in query.columns) name.toLowerCase(): <QueryNote>[],
  };
  final unsorted = <QueryNote>[];
  for (final note in notes) {
    final cards = byName[note.value?.trim().toLowerCase()];
    (cards ?? unsorted).add(note);
  }
  return [
    if (unsorted.isNotEmpty)
      QueryColumn(name: '', cards: unsorted, unsorted: true),
    for (final name in query.columns)
      QueryColumn(name: name, cards: byName[name.toLowerCase()]!),
  ];
}

/// [text], the text of a card's note, with its [field] set to [value]; a
/// null [value] takes the field away. Only the field's line moves: the
/// frontmatter edit every other write of one key goes through.
///
/// Of a field with several values only the one written [from] becomes [value],
/// or goes when the field has [value] already: the others stay as they are.
String withQueryField(
  String text,
  String field,
  String? value, {
  String? from,
}) {
  if (value == null) return removeFrontmatterKey(text, field);
  final has = from == null ? null : _listOf(text, field);
  if (has == null || has.values.length < 2) {
    return setFrontmatterKey(text, field, yamlString(value));
  }
  bool same(String a, String? b) =>
      a.trim().toLowerCase() == b?.trim().toLowerCase();
  final there = has.values.any((it) => same(it, value));
  return setFrontmatterKey(
    text,
    field,
    frontmatterListYaml([
      for (final (at, it) in has.values.indexed)
        if (!same(it, from))
          has.items[at]
        else if (!there)
          frontmatterFlowItem(value),
    ]),
  );
}

FrontmatterField? _listOf(String text, String field) =>
    frontmatterFieldsIn(frontmatterBlock(text)?.text ?? '').fields
        .where((it) => it.key.toLowerCase() == field.toLowerCase())
        .firstOrNull;

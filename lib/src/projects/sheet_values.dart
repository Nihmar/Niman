/// What a note's properties hold, for the sheet of a project's note (#1591):
/// every value as it reads and as it is written, so one that is not of the
/// kind its field declares is shown as it is, and the others of a list keep
/// their own YAML when one is added or taken away.
library;

import 'package:meta/meta.dart';
import 'package:niman/src/frontmatter/parser.dart';
import 'package:niman/src/frontmatter/typed_fields.dart';
import 'package:niman/src/frontmatter/yaml_scalar.dart';
import 'package:niman/src/links/property_links.dart';
import 'package:niman/src/projects/project_field.dart';
import 'package:yaml/yaml.dart';

/// The value of one property.
@immutable
final class SheetValue {
  /// Creates the value of [key].
  const new({
    required this.key,
    required this.written,
    this.texts = const [],
    this.items = const [],
    this.isList = false,
    this.plain = true,
  });

  /// The property, as the note writes it.
  final String key;

  /// The value as the note writes it.
  final String written;

  /// What it holds, as text: one for a value on its own, none for an empty
  /// property.
  final List<String> texts;

  /// Each of [texts] as an item of a flow list.
  final List<String> items;

  /// Whether it is written as a list.
  final bool isList;

  /// Whether it is a value or a list of them, and no more than that.
  final bool plain;

  /// Whether the property is there and holds nothing.
  bool get isEmpty => plain && texts.isEmpty;

  /// The one value, or empty for none.
  String get text => texts.isEmpty ? '' : texts.first;

  /// Whether a field of [kind] can be edited from here: a set of settings
  /// can not, nor a list where one value is asked for. Neither is a mistake
  /// to put right by rewriting it.
  bool editableAs(ProjectFieldKind kind) =>
      plain && (!isList || kind == ProjectFieldKind.links);
}

/// The properties of the note whose head is [head], by key, lowercased, in the
/// order they are written; null when it has none that can be read.
Map<String, SheetValue>? readSheetValues(String head) {
  final block = frontmatterBlock(head);
  if (block == null) return null;
  final (:frontmatter, :document) = readFrontmatterBlock(block.text);
  if (frontmatter.error != null) return null;
  return {
    if (document != null)
      for (final MapEntry(key: name, value: node) in document.nodes.entries)
        if ('${name is YamlNode ? name.value : name}'.trim() case final key)
          key.toLowerCase(): _valueOf(key, node),
  };
}

SheetValue _valueOf(String key, YamlNode node) {
  final written = node.span.text.trim();
  if (node is YamlList && unquotedLinkOf(node) == null) {
    final items = [for (final item in node.nodes) ?_itemOf(item)];
    return SheetValue(
      key: key,
      written: written,
      texts: [for (final item in items) item.text],
      items: [for (final item in items) item.yaml],
      isList: true,
      plain: items.length == node.nodes.length,
    );
  }
  if (node is YamlScalar && '${node.value ?? ''}'.trim().isEmpty) {
    return SheetValue(key: key, written: '');
  }
  final item = _itemOf(node);
  return SheetValue(
    key: key,
    written: written,
    texts: [?item?.text],
    items: [?item?.yaml],
    plain: item != null,
  );
}

/// [node] as text and as an item of a flow list; null for what is not one
/// value.
({String text, String yaml})? _itemOf(YamlNode node) {
  if (node is YamlList) {
    final link = unquotedLinkOf(node);
    return link == null ? null : (text: link, yaml: yamlDoubleQuoted(link));
  }
  if (node is! YamlScalar || node.value == null) return null;
  final value = node.value;
  final source = node.span.text;
  // `1.10` is a number that reads 1.1: it is shown, and kept, as written.
  final text = value is String ? value.trim() : source;
  return (
    text: text,
    yaml: yamlReadsBack(source, (read) => read == value, inFlow: true)
        ? source
        : frontmatterFlowItem(text),
  );
}

/// [text] as the YAML of a field of [kind]; empty for no value, which leaves
/// the property there with nothing in it, as its template wrote it.
String sheetYaml(ProjectFieldKind kind, String text) {
  if (text.trim().isEmpty) return '';
  return frontmatterFieldYaml(
    switch (kind) {
      ProjectFieldKind.number => FrontmatterFieldType.number,
      ProjectFieldKind.boolean => FrontmatterFieldType.boolean,
      _ => FrontmatterFieldType.text,
    },
    [text],
  );
}

/// The edits of a board's settings (#1489): each a function from the note's
/// text to the new text, touching only the `limits` and `collapsed` entries
/// of the frontmatter. Every other line of the note keeps its bytes, and an
/// edit that changes nothing hands back the very same string.
///
/// Inside those two entries an edit changes only the column it is about: the
/// other entries are written back as they were written, those the board does
/// not understand too (`Done: 0`, `Backlog: none`). A hand-written setting is
/// not the board's to drop.
library;

import 'package:niman/src/frontmatter/edit.dart';
import 'package:niman/src/frontmatter/parser.dart' show frontmatterBlock;
import 'package:niman/src/frontmatter/typed_fields.dart'
    show frontmatterFlowItem;
import 'package:niman/src/frontmatter/yaml_scalar.dart' show yamlDoubleQuoted;
import 'package:niman/src/kanban/kanban_settings.dart';
import 'package:yaml/yaml.dart';

/// [text] with the card limit of column [name] set to [limit]; a null or
/// non-positive [limit] takes it away.
String setColumnLimit(String text, String name, int? limit) {
  final entries = _rawLimits(text);
  final at = entries.indexWhere((entry) => entry.key == name);
  if (limit == null || limit <= 0) {
    if (at < 0) return text;
    return _writeLimits(text, [...entries]..removeAt(at));
  }
  if (at >= 0 && readKanbanSettings(text).limits[name] == limit) return text;
  final entry = (key: name, text: '${_flowKey(name)}: $limit');
  final next = [...entries];
  if (at >= 0) {
    next[at] = entry;
  } else {
    next.add(entry);
  }
  return _writeLimits(text, next);
}

/// [text] with column [name] collapsed, or expanded again.
String setColumnCollapsed(String text, String name, {required bool collapsed}) {
  final items = _rawCollapsed(text);
  final at = items.indexWhere((item) => item.key == name);
  if (collapsed) {
    if (at >= 0) return text;
    return _writeCollapsed(text, [
      ...items,
      (key: name, text: frontmatterFlowItem(name)),
    ]);
  }
  if (at < 0) return text;
  return _writeCollapsed(text, [...items]..removeWhere((i) => i.key == name));
}

/// [text] with the settings of column [from] moved to the name [to]: what a
/// rename of the column's heading does, so the limit and the collapse stay
/// with the column.
String renameColumnSettings(String text, String from, String to) {
  if (from == to) return text;
  var out = text;
  final limits = _rawLimits(out);
  final at = limits.indexWhere((entry) => entry.key == from);
  if (at >= 0) {
    final moved = (
      key: to,
      text: '${_flowKey(to)}: ${_valueOf(limits[at].text)}',
    );
    out = _writeLimits(out, [
      for (var i = 0; i < limits.length; i++)
        if (i == at) moved else if (limits[i].key != to) limits[i],
    ]);
  }
  final items = _rawCollapsed(out);
  final item = items.indexWhere((i) => i.key == from);
  if (item >= 0) {
    out = _writeCollapsed(out, [
      for (var i = 0; i < items.length; i++)
        if (i == item)
          (key: to, text: frontmatterFlowItem(to))
        else if (items[i].key != to)
          items[i],
    ]);
  }
  return out;
}

/// [text] without the settings of column [name]: a column deleted takes
/// them with it.
String dropColumnSettings(String text, String name) {
  var out = text;
  final limits = _rawLimits(out);
  if (limits.any((entry) => entry.key == name)) {
    out = _writeLimits(out, [...limits]..removeWhere((e) => e.key == name));
  }
  final items = _rawCollapsed(out);
  if (items.any((item) => item.key == name)) {
    out = _writeCollapsed(out, [...items]..removeWhere((i) => i.key == name));
  }
  return out;
}

/// One entry of a setting as the note has it: what it names, and its text.
typedef _Raw = ({String key, String text});

/// The value of an entry's text (`Done: 0` is `0`).
String _valueOf(String entry) {
  final colon = entry.lastIndexOf(':');
  final value = colon < 0 ? '' : entry.substring(colon + 1).trim();
  return value.isEmpty ? 'null' : value;
}

/// The frontmatter's [key] value as the YAML parser has it, each part with
/// its span: what lets an edit write the parts it does not change as they
/// were written.
YamlNode? _nodeOf(String text, String key) {
  final block = frontmatterBlock(text);
  if (block == null || !block.text.contains(key)) return null;
  try {
    final doc = loadYamlNode(block.text);
    if (doc is! YamlMap) return null;
    for (final MapEntry(key: name, value: node) in doc.nodes.entries) {
      if (name is YamlScalar && '${name.value}' == key) return node;
    }
  } on Object {
    // A block that does not parse has no entries to keep.
  }
  return null;
}

List<_Raw> _rawLimits(String text) {
  final node = _nodeOf(text, kanbanLimitsKey);
  if (node is! YamlMap) return const [];
  return [
    for (final MapEntry(key: name, value: value) in node.nodes.entries)
      if (name is YamlScalar)
        (
          key: '${name.value}',
          text:
              '${name.span.text}: '
              '${value.span.text.isEmpty ? 'null' : value.span.text}',
        ),
  ];
}

List<_Raw> _rawCollapsed(String text) {
  final node = _nodeOf(text, kanbanCollapsedKey);
  if (node is YamlList) {
    return [
      for (final item in node.nodes)
        if (item is YamlScalar && item.value != null)
          (key: '${item.value}'.trim(), text: item.span.text),
    ];
  }
  if (node is YamlScalar && node.value != null) {
    return [(key: '${node.value}'.trim(), text: node.span.text)];
  }
  return const [];
}

String _writeLimits(String text, List<_Raw> entries) {
  if (entries.isEmpty) return removeFrontmatterKey(text, kanbanLimitsKey);
  return setFrontmatterKey(
    text,
    kanbanLimitsKey,
    '{${entries.map((e) => e.text).join(', ')}}',
  );
}

String _writeCollapsed(String text, List<_Raw> items) {
  if (items.isEmpty) return removeFrontmatterKey(text, kanbanCollapsedKey);
  return setFrontmatterKey(
    text,
    kanbanCollapsedKey,
    '[${items.map((e) => e.text).join(', ')}]',
  );
}

/// A column name as a key of a flow mapping: plain when it is only words,
/// digits, spaces, `_` and `-` (the words of a heading, as they are read
/// back), double-quoted otherwise.
String _flowKey(String name) =>
    RegExp(r'^[\p{L}][\p{L}\p{N} _-]*$', unicode: true).hasMatch(name) &&
        !const {
          'true',
          'false',
          'null',
          'yes',
          'no',
          'on',
          'off',
        }.contains(name.toLowerCase()) &&
        !name.endsWith(' ')
    ? name
    : yamlDoubleQuoted(name);

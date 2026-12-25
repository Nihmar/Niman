/// Editing a map inside the frontmatter, the way `edit.dart` edits the
/// frontmatter itself: on its lines, so that comments, order and what the app
/// does not know stay as they were written.
///
/// A map is handed to the edit as a block of its own, its lines moved to the
/// margin between two `---`, and put back where it was. Inside it a map can be
/// edited the same way.
library;

import 'dart:math' as math;

import 'package:niman/src/frontmatter/edit.dart';
import 'package:niman/src/frontmatter/parser.dart';
import 'package:yaml/yaml.dart';

/// [text] with the map under the top-level frontmatter [key] as [edit] leaves
/// it. A key that is not there is added, and one with nothing in it is given
/// what [edit] writes. A map on one line (`{a: 1}`) is written on more.
///
/// A value that is no map is left alone: null.
String? editFrontmatterMap(
  String text,
  String key,
  String? Function(String inner) edit,
) {
  final node = _valueOf(text, key);
  if (node != null && node is! YamlMap && node.value != null) return null;
  final before = _entryOf(text, key);
  final old = before == null
      ? const <String>[]
      : text.split('\n').sublist(before.start + 1, before.end);
  final flow = node is YamlMap && node.style == CollectionStyle.FLOW;
  final written = flow ? _blockOf(node) : _dedent(old);
  final inner = edit('---\n${written.map((line) => '$line\n').join()}---\n');
  if (inner == null) return null;
  final block = frontmatterBlock(inner);
  final changed = block == null || block.endLine <= 1
      ? const <String>[]
      : inner.split('\n').sublist(1, block.endLine);
  if (before != null && _same(changed, written)) return text;
  // The key keeps its own comment; its value is what follows it.
  final out = setFrontmatterKey(text, key, '');
  final lines = out.split('\n');
  final at = _entryOf(out, key)!.start;
  final eol = lines[at].endsWith('\r') ? '\r' : '';
  final indent =
      _indentOf(lines[at]) +
      (old.isEmpty || flow ? '  ' : _stepOf(lines[at], old));
  lines.insertAll(at + 1, [
    for (final line in changed)
      '${line.trim().isEmpty ? '' : '$indent$line'}$eol',
  ]);
  return lines.join('\n');
}

({String key, int start, int end})? _entryOf(String text, String key) {
  final entries = frontmatterEntries(text);
  return entries.where((entry) => entry.key == key).firstOrNull ??
      entries
          .where((entry) => entry.key.toLowerCase() == key.toLowerCase())
          .firstOrNull;
}

/// The value of [key] in the block of [text]; null without one.
YamlNode? _valueOf(String text, String key) {
  final entry = _entryOf(text, key);
  final block = frontmatterBlock(text);
  if (entry == null || block == null) return null;
  final doc = loadYamlNode(block.text);
  if (doc is! YamlMap) return null;
  for (final MapEntry(key: name, :value) in doc.nodes.entries) {
    if ('${name is YamlNode ? name.value : name}'.trim() == entry.key) {
      return value;
    }
  }
  return null;
}

/// [map] a line to an entry, each value as it is written.
List<String> _blockOf(YamlMap map) => [
  for (final MapEntry(key: name, :value) in map.nodes.entries)
    [
      '${name is YamlNode ? name.span.text : name}:',
      if (value.span.text.trim().isNotEmpty)
        value.span.text.replaceAll(RegExp(r'\s*\n\s*'), ' '),
    ].join(' '),
];

String _indentOf(String line) => RegExp('^[ \t]*').stringMatch(line)!;

/// How far in the lines of [old] are from [parent].
String _stepOf(String parent, List<String> old) {
  final own = _indentOf(parent).length;
  final least = _least(old);
  return least > own ? ' ' * (least - own) : '  ';
}

int _least(List<String> lines) {
  // A comment can stand anywhere: the entries say where the margin is.
  final inside = [
    for (final line in lines)
      if (line.trim().isNotEmpty && !line.trimLeft().startsWith('#')) line,
  ];
  return inside.isEmpty
      ? 0
      : inside.map((line) => _indentOf(line).length).reduce(math.min);
}

List<String> _dedent(List<String> lines) {
  final by = _least(lines);
  return [
    for (final line in lines)
      line
          .substring(math.min(by, _indentOf(line).length))
          .replaceFirst(RegExp(r'\r$'), ''),
  ];
}

bool _same(List<String> a, List<String> b) =>
    a.length == b.length &&
    [for (final (at, line) in a.indexed) line == b[at]].every((it) => it);

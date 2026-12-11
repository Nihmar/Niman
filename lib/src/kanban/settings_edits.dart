/// The edits of a board's settings (#1489): each a function from the note's
/// text to the new text, touching only the `limits` and `collapsed` entries
/// of the frontmatter. Every other line of the note keeps its bytes, and an
/// edit that changes nothing hands back the very same string.
library;

import 'package:niman/src/frontmatter/edit.dart';
import 'package:niman/src/frontmatter/typed_fields.dart'
    show frontmatterFlowItem;
import 'package:niman/src/frontmatter/yaml_scalar.dart' show yamlDoubleQuoted;
import 'package:niman/src/kanban/kanban_settings.dart';

/// [text] with the card limit of column [name] set to [limit]; a null or
/// non-positive [limit] takes it away.
String setColumnLimit(String text, String name, int? limit) {
  final limits = Map<String, int>.of(readKanbanSettings(text).limits);
  if (limit == null || limit <= 0) {
    limits.remove(name);
  } else {
    limits[name] = limit;
  }
  return _writeLimits(text, limits);
}

/// [text] with column [name] collapsed, or expanded again.
String setColumnCollapsed(String text, String name, {required bool collapsed}) {
  final names = <String>{...readKanbanSettings(text).collapsed};
  if (collapsed) {
    names.add(name);
  } else {
    names.remove(name);
  }
  return _writeCollapsed(text, names);
}

/// [text] with the settings of column [from] moved to the name [to]: what a
/// rename of the column's heading does, so the limit and the collapse stay
/// with the column.
String renameColumnSettings(String text, String from, String to) {
  if (from == to) return text;
  final settings = readKanbanSettings(text);
  var out = text;
  final limit = settings.limits[from];
  if (limit != null) {
    final limits = Map<String, int>.of(settings.limits)
      ..remove(from)
      ..[to] = limit;
    out = _writeLimits(out, limits);
  }
  if (settings.collapsed.contains(from)) {
    final names = <String>{...settings.collapsed}
      ..remove(from)
      ..add(to);
    out = _writeCollapsed(out, names);
  }
  return out;
}

/// [text] without the settings of column [name]: a column deleted takes
/// them with it.
String dropColumnSettings(String text, String name) {
  final settings = readKanbanSettings(text);
  var out = text;
  if (settings.limits.containsKey(name)) {
    out = _writeLimits(out, Map<String, int>.of(settings.limits)..remove(name));
  }
  if (settings.collapsed.contains(name)) {
    out = _writeCollapsed(out, <String>{...settings.collapsed}..remove(name));
  }
  return out;
}

String _writeLimits(String text, Map<String, int> limits) {
  if (_sameLimits(readKanbanSettings(text).limits, limits)) return text;
  if (limits.isEmpty) return removeFrontmatterKey(text, kanbanLimitsKey);
  final entries = [
    for (final MapEntry(:key, :value) in limits.entries)
      '${_flowKey(key)}: $value',
  ];
  return setFrontmatterKey(text, kanbanLimitsKey, '{${entries.join(', ')}}');
}

String _writeCollapsed(String text, Set<String> names) {
  final now = readKanbanSettings(text).collapsed;
  if (now.length == names.length && now.containsAll(names)) return text;
  if (names.isEmpty) return removeFrontmatterKey(text, kanbanCollapsedKey);
  final items = [for (final name in names) frontmatterFlowItem(name)];
  return setFrontmatterKey(text, kanbanCollapsedKey, '[${items.join(', ')}]');
}

bool _sameLimits(Map<String, int> a, Map<String, int> b) {
  if (a.length != b.length) return false;
  for (final MapEntry(:key, :value) in a.entries) {
    if (b[key] != value) return false;
  }
  return true;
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

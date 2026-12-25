/// The notes of a `view` block by the value of a field (#1599).
library;

import 'package:niman/src/todo/task_link_label.dart' show taskPlainText;
import 'package:niman/src/views/view_answer.dart';

/// [value] as it reads: a link by its label.
String viewValueText(String value) => taskPlainText(value, markers: true);

String _nameOf(String value) => viewValueText(value).trim().toLowerCase();

/// The [groups] of a row when the one that reads as [from] becomes [to]: once,
/// where it is there already.
List<String> movedGroups(List<String> groups, String from, String to) => {
  for (final value in groups)
    if (_nameOf(value) != _nameOf(from) && _nameOf(value) != _nameOf(to)) value,
  to,
}.toList();

/// The value of [groups] that reads as [name].
String? groupWritten(List<String> groups, String name) =>
    groups.where((value) => _nameOf(value) == _nameOf(name)).firstOrNull;

/// [rows] by what they hold: a group for each value, the ones of [choices]
/// first, in their order, then the others by name. A row with two values is in
/// both. The rows with none are last; on a [board] they are first, and a choice
/// no row has made is a group too, for a card to be put in.
List<ViewGroup> groupRows(
  List<ViewRow> rows, {
  List<String> choices = const [],
  bool board = false,
}) {
  final byName = <String, List<ViewRow>>{};
  final written = <String, String>{};
  for (final row in rows) {
    final names = <String>{};
    for (final value in row.groups.isEmpty ? const [''] : row.groups) {
      final name = _nameOf(value);
      if (!names.add(name)) continue;
      written[name] ??= value.trim();
      (byName[name] ??= []).add(row);
    }
  }
  return [
    for (final value in _ordered(written, choices, board: board))
      ViewGroup(
        name: viewValueText(value).trim(),
        value: value,
        rows: byName[_nameOf(value)] ?? const [],
        count: byName[_nameOf(value)]?.length ?? 0,
      ),
  ];
}

/// The [counts] of the values of a field, in the order of [groupRows]; the
/// ones that read the same are one.
List<ViewGroup> groupCounts(
  List<({String? value, int count})> counts, {
  List<String> choices = const [],
}) {
  final byName = <String, int>{};
  final written = <String, String>{};
  for (final (:value, :count) in counts) {
    final name = _nameOf(value ?? '');
    written[name] ??= value?.trim() ?? '';
    byName[name] = (byName[name] ?? 0) + count;
  }
  return [
    for (final value in _ordered(written, choices, board: false))
      ViewGroup(
        name: viewValueText(value).trim(),
        value: value,
        count: byName[_nameOf(value)]!,
      ),
  ];
}

/// The values [written], by their name, in the order their groups are in.
List<String> _ordered(
  Map<String, String> written,
  List<String> choices, {
  required bool board,
}) {
  final chosen = {for (final choice in choices) _nameOf(choice)};
  final others = [
    for (final name in written.keys)
      if (name.isNotEmpty && !chosen.contains(name)) name,
  ]..sort();
  final none = [if (written.containsKey('')) ''];
  return [
    if (board) ...none,
    for (final choice in choices)
      if (board || written.containsKey(_nameOf(choice))) choice,
    for (final name in others) written[name]!,
    if (!board) ...none,
  ];
}

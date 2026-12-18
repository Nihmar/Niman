/// What the Todo column counts: the open tasks in each due range, and in
/// each project, context and tag.
///
/// Pure logic, no widgets. The range and token rules are the filter's own
/// (`TodoFilter.matches`, `taskTokens`), so a row's count and the list it
/// opens cannot disagree. One pass over the open tasks.
library;

import 'package:niman/src/todo/todo_filter.dart';
import 'package:niman/src/todo/todo_store.dart';

/// One token row of the column: `token` with its sign, its `name` without,
/// and how many open tasks carry it.
typedef TodoTokenCount = ({String token, String name, int count});

/// The counts of one snapshot on one day.
final class TodoColumnCounts {
  const new _({
    required this.ranges,
    required this.projects,
    required this.contexts,
    required this.tags,
  });

  /// Counts the open tasks of [snapshot] as of [today].
  factory of(TodoSnapshot snapshot, DateTime today) {
    final probes = <TodoDueRange, TodoFilter>{
      for (final range in TodoDueRange.values)
        range: TodoFilter(dueRange: range),
    };
    final ranges = <TodoDueRange, int>{
      for (final range in TodoDueRange.values) range: 0,
    };
    final byToken = <String, int>{};
    for (final entry in snapshot.todo) {
      final task = entry.task;
      // A blank line is not a task: the list does not show it either.
      if (task.raw.trim().isEmpty) continue;
      for (final MapEntry(key: range, value: probe) in probes.entries) {
        if (probe.matches(task, today)) ranges[range] = ranges[range]! + 1;
      }
      for (final token in taskTokens(task)) {
        byToken[token] = (byToken[token] ?? 0) + 1;
      }
    }
    List<TodoTokenCount> group(String sign) => <TodoTokenCount>[
      for (final MapEntry(key: token, value: count) in byToken.entries)
        if (token.startsWith(sign))
          (token: token, name: token.substring(1), count: count),
    ]..sort(_byName);
    return TodoColumnCounts._(
      ranges: ranges,
      projects: group('+'),
      contexts: group('@'),
      tags: group('#'),
    );
  }

  /// How many open tasks fall in each due range; [TodoDueRange.all] is the
  /// open tasks.
  final Map<TodoDueRange, int> ranges;

  /// The projects of the open tasks, by name.
  final List<TodoTokenCount> projects;

  /// The contexts of the open tasks, by name.
  final List<TodoTokenCount> contexts;

  /// The tags of the open tasks, by name.
  final List<TodoTokenCount> tags;
}

/// Names in alphabetical order, a capital first among the same letters.
int _byName(TodoTokenCount a, TodoTokenCount b) {
  final byLower = a.name.toLowerCase().compareTo(b.name.toLowerCase());
  return byLower != 0 ? byLower : a.name.compareTo(b.name);
}

/// The counts of the last snapshot and day asked for, derived once for as
/// long as both stay: a filter change or a rebuild asks again and gets the
/// same object.
final class TodoColumnCountsCache {
  TodoSnapshot? _snapshot;
  DateTime? _day;
  TodoColumnCounts? _counts;

  /// How many times the counts were derived, for the tests that say a
  /// filter change does not count again.
  int derivations = 0;

  /// The counts of [snapshot] on [today] (a day, not a moment).
  TodoColumnCounts of(TodoSnapshot snapshot, DateTime today) {
    final cached = _counts;
    if (cached != null && identical(_snapshot, snapshot) && _day == today) {
      return cached;
    }
    _snapshot = snapshot;
    _day = today;
    derivations++;
    return _counts = TodoColumnCounts.of(snapshot, today);
  }
}

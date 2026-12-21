// What the Todo column counts: the open tasks in each due range and in each
// project, context and tag, by the filter's own rules, derived once per
// snapshot and day.
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/todo/parser.dart';
import 'package:niman/src/todo/todo_column_counts.dart';
import 'package:niman/src/todo/todo_filter.dart';
import 'package:niman/src/todo/todo_list_model.dart';
import 'package:niman/src/todo/todo_store.dart';

void main() {
  final today = DateTime(2026, 9, 7);

  List<TodoEntry> entries(List<String> lines) => [
    for (var i = 0; i < lines.length; i++)
      TodoEntry(lineIndex: i, task: parseTodoLine(lines[i])),
  ];

  TodoSnapshot snapshot(List<String> open, [List<String> done = const []]) =>
      TodoSnapshot(todo: entries(open), done: entries(done));

  final lines = [
    'late due:2026-09-01 +home @phone',
    'now due:2026-09-07 +home #urgent',
    'edge due:2026-09-14 @phone',
    'past due:2026-09-15 +Work',
    'undated +work #urgent',
    '',
    '   ',
  ];

  test('the ranges count the open tasks, a blank line not being one', () {
    final counts = TodoColumnCounts.of(snapshot(lines), today);
    expect(counts.ranges, {
      TodoDueRange.all: 5,
      TodoDueRange.overdue: 1,
      TodoDueRange.today: 1,
      // Today through seven days out, both days in.
      TodoDueRange.next7: 2,
      TodoDueRange.noDate: 1,
    });
  });

  test('the groups list each token once per task, by name', () {
    final counts = TodoColumnCounts.of(snapshot(lines), today);
    List<(String, int)> flat(List<TodoTokenCount> tokens) => [
      for (final t in tokens) (t.token, t.count),
    ];
    expect(flat(counts.projects), [('+home', 2), ('+Work', 1), ('+work', 1)]);
    expect(flat(counts.contexts), [('@phone', 2)]);
    expect(flat(counts.tags), [('#urgent', 2)]);
    expect(counts.projects.first.name, 'home', reason: 'no sign in the name');
  });

  test('a task done is not counted, in any row', () {
    final counts = TodoColumnCounts.of(
      snapshot(
        ['one due:2026-09-07 +home'],
        ['x 2026-09-06 gone due:2026-09-07 +home +old @phone #done'],
      ),
      today,
    );
    expect(counts.ranges[TodoDueRange.all], 1);
    expect(counts.ranges[TodoDueRange.today], 1);
    expect(counts.projects.map((t) => t.token), ['+home']);
    expect(counts.contexts, isEmpty);
    expect(counts.tags, isEmpty);
  });

  test('a library without tasks has the five ranges at zero, no group', () {
    final counts = TodoColumnCounts.of(snapshot(const []), today);
    expect(counts.ranges.values, everyElement(0));
    expect(counts.ranges, hasLength(TodoDueRange.values.length));
    expect(counts.projects, isEmpty);
    expect(counts.contexts, isEmpty);
    expect(counts.tags, isEmpty);
  });

  test('a row counts what the list shows when the row is picked', () {
    final all = snapshot(lines);
    final counts = TodoColumnCounts.of(all, today);
    // What the list shows: the model the Todo tab derives.
    int shown(TodoFilter filter) =>
        TodoListModel.derive(all, filter, today).openShown;
    for (final range in TodoDueRange.values) {
      expect(
        counts.ranges[range],
        shown(TodoFilter(dueRange: range)),
        reason: range.name,
      );
    }
    for (final token in [
      ...counts.projects,
      ...counts.contexts,
      ...counts.tags,
    ]) {
      expect(
        token.count,
        shown(TodoFilter(tokens: {token.token})),
        reason: token.token,
      );
    }
  });

  group('the cache', () {
    test('derives once for a snapshot and a day, whatever asks', () {
      final cache = TodoColumnCountsCache();
      final one = snapshot(lines);
      final first = cache.of(one, today);
      expect(cache.of(one, today), same(first));
      expect(cache.of(one, DateTime(2026, 9, 7)), same(first));
      expect(cache.derivations, 1);
    });

    test('derives again for a new snapshot, or for the next day', () {
      final cache = TodoColumnCountsCache();
      final one = snapshot(lines);
      cache
        ..of(one, today)
        ..of(snapshot(lines), today);
      expect(cache.derivations, 2, reason: 'another snapshot');
      final two = snapshot(lines);
      cache
        ..of(two, today)
        ..of(two, DateTime(2026, 9, 8));
      expect(cache.derivations, 4, reason: 'another day');
    });
  });
}

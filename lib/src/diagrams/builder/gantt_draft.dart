/// The Gantt chart the builder edits (#1585): tasks under sections, with
/// their dates as they are written, not as they resolve.
library;

import 'package:flutter/foundation.dart';
import 'package:niman/src/diagrams/builder/gantt_task_draft.dart';
import 'package:niman/src/diagrams/builder/sectioned_draft.dart';
import 'package:niman/src/diagrams/gantt_dates.dart';
import 'package:niman/src/diagrams/gantt_model.dart';
import 'package:niman/src/diagrams/gantt_tasks.dart';
import 'package:niman/src/diagrams/mermaid_error.dart';

export 'package:niman/src/diagrams/builder/gantt_task_draft.dart';

/// The days off of a chart: whether `weekends` is said, the days of the week
/// (Monday 1) and the dates, as written.
typedef GanttDaysOff = ({bool weekends, Set<int> weekdays, List<String> dates});

/// A Gantt chart: its rows and its settings.
@immutable
final class GanttDraft extends SectionedDraft {
  /// Creates a chart.
  new({
    super.rows = const [],
    super.title,
    super.preamble,
    this.dateFormat,
    this.axisFormat = '',
    this.daysOff = const (weekends: false, weekdays: {}, dates: []),
  });

  /// How its dates are written, or null for Mermaid's own way. It is kept,
  /// not edited: every date in the chart is written in it.
  final String? dateFormat;

  /// How the axis writes a date, empty for the default.
  final String axisFormat;

  /// The days its tasks do not count.
  final GanttDaysOff daysOff;

  /// What reads and writes its dates.
  late final GanttDateFormat format = GanttDateFormat.of(
    dateFormat ?? ganttDefaultFormat,
  );

  /// The tasks, in order.
  late final List<GanttTaskDraft> tasks = [...rows.whereType<GanttTaskDraft>()];

  /// The tasks placed in time, or null when one of them cannot be.
  late final List<GanttTask>? placed = _placed();

  List<GanttTask>? _placed() {
    if (tasks.isEmpty) return null;
    try {
      return resolveGanttTasks(
        [
          for (final (i, task) in tasks.indexed)
            (
              label: task.label,
              section: 0,
              line: i + 1,
              tags: const {},
              id: task.id,
              start: task.start,
              end: task.end,
            ),
        ],
        format,
        (
          weekends: daysOff.weekends,
          weekdays: daysOff.weekdays,
          days: {
            for (final date in daysOff.dates)
              if (format.read(date) case final day?)
                DateTime.utc(day.year, day.month, day.day),
          },
        ),
      );
    } on MermaidParseException {
      return null;
    }
  }

  @override
  bool get isComplete =>
      placed != null &&
      // It would be read as two.
      !tasks.any((task) => '${task.start}${task.end}'.contains(','));

  /// Whether [text] is a date as this chart writes them.
  bool isDate(String text) => !text.contains(',') && format.read(text) != null;

  /// The task [key] placed in time, or null.
  GanttTask? placeOf(String key) {
    final at = tasks.indexWhere((task) => task.key == key);
    return at < 0 ? null : placed?[at];
  }

  /// The task [key], or null.
  GanttTaskDraft? task(String? key) => switch (rowWith(key)) {
    final GanttTaskDraft task => task,
    _ => null,
  };

  /// The task with the [id] others name it by, or null.
  GanttTaskDraft? named(String id) {
    for (final task in tasks) {
      if (task.id == id) return task;
    }
    return null;
  }

  GanttDraft _with({
    List<SectionedRow>? rows,
    String? title,
    List<String>? preamble,
    String? axisFormat,
    GanttDaysOff? daysOff,
  }) => GanttDraft(
    rows: rows ?? this.rows,
    title: title == null
        ? this.title
        : title.isEmpty
        ? null
        : title,
    preamble: preamble ?? this.preamble,
    dateFormat: dateFormat,
    axisFormat: axisFormat ?? this.axisFormat,
    daysOff: daysOff ?? this.daysOff,
  );

  @override
  GanttDraft withTitle(String title) => _with(title: title);

  @override
  GanttDraft withPreamble(List<String> preamble) => _with(preamble: preamble);

  /// This chart with its axis dated in [format], empty for the default.
  GanttDraft withAxisFormat(String format) => _with(axisFormat: format);

  /// Whether a date can be a day off: they are parted by spaces and commas.
  bool get canTakeDayOff => !RegExp(r'[\s,]').hasMatch(format.text);

  /// This chart with [daysOff].
  GanttDraft withDaysOff(GanttDaysOff daysOff) => _with(daysOff: daysOff);

  /// Whether the [weekday] (Monday 1) is off.
  bool isOff(int weekday) =>
      daysOff.weekdays.contains(weekday) || (daysOff.weekends && weekday > 5);

  /// This chart with [weekday] off, or worked if it was off.
  GanttDraft toggleWeekday(int weekday) {
    final days = {
      for (var day = 1; day <= 7; day++)
        if (isOff(day) != (day == weekday)) day,
    };
    final weekends = days.containsAll(const [6, 7]);
    return withDaysOff((
      weekends: weekends,
      weekdays: {
        for (final day in days)
          if (!weekends || day < 6) day,
      },
      dates: daysOff.dates,
    ));
  }

  /// This chart with [rows], where every task still has a start: one that
  /// waited for the task before it and now has none, or waits for itself, is
  /// written the date it had.
  @override
  GanttDraft withRows(List<SectionedRow> rows) {
    var next = _with(rows: rows);
    for (var i = 0; i < next.tasks.length; i++) {
      final task = next.tasks[i];
      if (task.start != null) continue;
      if (i > 0 && !next._waits(i - 1, i)) continue;
      next = next._with(
        rows: [
          for (final row in next.rows)
            if (identical(row, task))
              task.withStart(_dateOf(task.key))
            else
              row,
        ],
      );
    }
    return next;
  }

  /// A row's own words change no other's dates.
  @override
  GanttDraft withRow(int index, SectionedRow row) =>
      _with(rows: [...rows]..[index] = row);

  /// The day the task [key] starts, as written; today when that is not
  /// known.
  String _dateOf(String key) {
    final now = DateTime.now();
    return format.write(
      placeOf(key)?.start ?? DateTime.utc(now.year, now.month, now.day),
    );
  }

  /// Whether the task at [from] waits, however far down, for the one at
  /// [to].
  bool _waits(int from, int to) {
    final seen = <int>{};
    final open = [from];
    while (open.isNotEmpty) {
      final at = open.removeLast();
      if (at == to) return true;
      if (seen.add(at)) open.addAll(_waitsFor[at]);
    }
    return false;
  }

  /// For each task, the ones it waits for.
  late final List<List<int>> _waitsFor = () {
    final byId = {for (final (i, task) in tasks.indexed) ?task.id: i};
    return [
      for (final (i, task) in tasks.indexed)
        [
          if (task.start == null && i > 0) i - 1,
          for (final id in [...task.after, ?task.until]) ?byId[id],
        ],
    ];
  }();

  /// Whether the task [key] may wait for the task [other]: only where that
  /// one does not wait for it already.
  bool canWait(String key, String other) {
    final from = tasks.indexWhere((task) => task.key == key);
    final to = tasks.indexWhere((task) => task.key == other);
    return from >= 0 && to >= 0 && !_waits(to, from);
  }

  GanttDraft _withTask(String key, GanttTaskDraft Function(GanttTaskDraft) to) {
    final at = indexOf(key);
    return _with(rows: [...rows]..[at] = to(rows[at] as GanttTaskDraft));
  }

  /// This chart with the task [task] in the place of the one with its key.
  GanttDraft withTask(GanttTaskDraft task) => _withTask(task.key, (_) => task);

  /// This chart with an id for the task [key], for another to name it by,
  /// and the id. Mermaid gives an id only to a task with a start written, so
  /// one that waits for the task before it says so by that one's id.
  (GanttDraft, String) _naming(String key) {
    final at = tasks.indexWhere((task) => task.key == key);
    final task = tasks[at];
    if (task.id case final id?) return (this, id);
    var chart = this;
    var start = task.start;
    if (start == null && at > 0) {
      final (named, before) = _naming(tasks[at - 1].key);
      chart = named;
      start = 'after $before';
    }
    var number = 1;
    while (chart.named('t$number') != null) {
      number++;
    }
    final id = 't$number';
    return (
      chart._withTask(key, (task) => task.named(id, start ?? _dateOf(key))),
      id,
    );
  }

  /// The task [key] starting when the task [other] ends.
  GanttDraft startAfter(String key, String other) {
    if (!canWait(key, other)) return this;
    final (chart, id) = _naming(other);
    return chart._withTask(key, (task) => task.withStart('after $id'));
  }

  /// Whether the task [key] may start when the one before it ends. One with
  /// an id cannot leave its start unwritten.
  bool canFollowPrevious(String key) {
    final at = tasks.indexWhere((task) => task.key == key);
    return at > 0 && !_waits(at - 1, at);
  }

  /// The task [key] starting when the one before it ends.
  GanttDraft startAfterPrevious(String key) {
    if (!canFollowPrevious(key)) return this;
    final at = tasks.indexWhere((task) => task.key == key);
    return tasks[at].id == null
        ? _withTask(key, (task) => task.withStart(null))
        : startAfter(key, tasks[at - 1].key);
  }

  /// The task [key] starting on the day it now does, whatever moves.
  GanttDraft startOnDate(String key) =>
      _withTask(key, (task) => task.withStart(_dateOf(key)));

  /// The task [key] lasting until the task [other] starts.
  GanttDraft lastUntil(String key, String other) {
    if (!canWait(key, other)) return this;
    final (chart, id) = _naming(other);
    return chart._withTask(key, (task) => task.copyWith(end: 'until $id'));
  }

  /// When the task [key] ends before the days off push it on.
  DateTime? _endOf(String key) {
    final task = this.task(key);
    final start = placeOf(key)?.start;
    if (task == null || start == null) return null;
    if (ganttDuration(task.end) case final lasts?) return start.add(lasts);
    if (task.until case final id?) {
      final other = named(id);
      return other == null ? null : placeOf(other.key)?.start;
    }
    return format.read(task.end);
  }

  /// The task [key] ending on the day it now does.
  GanttDraft endOnDate(String key) {
    final now = DateTime.now();
    final end = _endOf(key) ?? DateTime.utc(now.year, now.month, now.day);
    return _withTask(key, (task) => task.copyWith(end: format.write(end)));
  }

  /// The task [key] as long as it now is, whenever it starts.
  GanttDraft lastAsNow(String key) {
    final start = placeOf(key)?.start;
    final hours = start == null
        ? 0
        : (_endOf(key)?.difference(start).inHours ?? 0);
    final lasts = hours <= 0
        ? '1d'
        : hours % 24 == 0
        ? '${hours ~/ 24}d'
        : '${hours}h';
    return _withTask(key, (task) => task.copyWith(end: lasts));
  }

  /// This chart with a new task after the row [key], or last, and its key.
  /// It lasts a day, from when the one before it ends.
  (GanttDraft, String) addTask(String? key) {
    final fresh = freshKey;
    final from = key == null ? -1 : indexOf(key);
    final at = from < 0 ? rows.length : from + 1;
    // Before every other it starts with the first of them.
    final isFirst = !rows.take(at).any((row) => row is GanttTaskDraft);
    return (
      _with(
        rows: [...rows]
          ..insert(
            at,
            GanttTaskDraft(
              key: fresh,
              end: '1d',
              start: isFirst ? _dateOf(tasks.firstOrNull?.key ?? '') : null,
            ),
          ),
      ),
      fresh,
    );
  }

  /// Without the row at [index]. The tasks that waited for the one removed
  /// keep the dates they had.
  @override
  GanttDraft removeRow(int index) {
    final gone = rows[index];
    if (gone is! GanttTaskDraft || gone.id == null) {
      return withRows([...rows]..removeAt(index));
    }
    return withRows([
      for (final row in rows)
        if (!identical(row, gone))
          if (row is GanttTaskDraft) _without(row, gone) else row,
    ]);
  }

  GanttTaskDraft _without(GanttTaskDraft task, GanttTaskDraft gone) {
    var left = task;
    if (task.after.contains(gone.id)) {
      left = left.withStart(_dateOf(task.key));
    }
    if (task.until == gone.id) left = left.copyWith(end: _dateOf(gone.key));
    return left;
  }

  @override
  bool operator ==(Object other) =>
      other is GanttDraft &&
      listEquals(other.rows, rows) &&
      other.title == title &&
      listEquals(other.preamble, preamble) &&
      other.dateFormat == dateFormat &&
      other.axisFormat == axisFormat &&
      other.daysOff.weekends == daysOff.weekends &&
      setEquals(other.daysOff.weekdays, daysOff.weekdays) &&
      listEquals(other.daysOff.dates, daysOff.dates);

  @override
  int get hashCode => Object.hash(
    Object.hashAll(rows),
    title,
    Object.hashAll(preamble),
    dateFormat,
    axisFormat,
    daysOff.weekends,
  );
}

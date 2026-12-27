import 'package:niman/src/diagrams/builder/sectioned_draft.dart';
import 'package:niman/src/diagrams/gantt_dates.dart';

/// One task of a Gantt chart, its dates as they are written.
final class GanttTaskDraft extends SectionedRow {
  /// Creates a task.
  const new({
    required super.key,
    required this.end,
    this.label = '',
    this.id,
    this.start,
    this.done = false,
    this.active = false,
    this.critical = false,
    this.milestone = false,
  });

  /// Its name.
  final String label;

  /// The id others name it by, or null. One with an id has a [start].
  final String? id;

  /// A date in the chart's format, `after` and ids, or null: when the task
  /// before it ends.
  final String? start;

  /// A duration, a date in the chart's format, or `until` and an id.
  final String end;

  /// Whether it is finished.
  final bool done;

  /// Whether it is under way.
  final bool active;

  /// Whether it is on the critical path.
  final bool critical;

  /// Whether it is a point in time.
  final bool milestone;

  @override
  int get rank => 1;

  @override
  String get text => label;

  /// The ids it starts after; empty when it does not start `after` any.
  List<String> get after => _ids(start, 'after ');

  /// The id it lasts until, or null.
  String? get until => _ids(end, 'until ').firstOrNull;

  /// The number of its duration and its unit — `3` and `d` — as far as they
  /// are written, or null when it has another end.
  (String amount, String unit)? get lasts {
    final match = RegExp(r'^([\d.]*)\s*(ms|s|m|h|d|w)$').firstMatch(end);
    return match == null ? null : (match.group(1)!, match.group(2)!);
  }

  /// Whether its duration, if that is what it has, is one.
  bool get isDuration => ganttDuration(end) != null;

  @override
  GanttTaskDraft withText(String text) => copyWith(label: text);

  /// This task with [start], null for the end of the one before.
  GanttTaskDraft withStart(String? start) => _copy(start, id: id);

  /// This task named [id] and starting at [start].
  GanttTaskDraft named(String id, String? start) => _copy(start, id: id);

  GanttTaskDraft _copy(String? start, {String? id}) => GanttTaskDraft(
    key: key,
    label: label,
    id: id,
    start: start,
    end: end,
    done: done,
    active: active,
    critical: critical,
    milestone: milestone,
  );

  /// This task with some of it changed.
  GanttTaskDraft copyWith({
    String? label,
    String? end,
    bool? done,
    bool? active,
    bool? critical,
    bool? milestone,
  }) => GanttTaskDraft(
    key: key,
    id: id,
    start: start,
    label: label ?? this.label,
    end: end ?? this.end,
    done: done ?? this.done,
    active: active ?? this.active,
    critical: critical ?? this.critical,
    milestone: milestone ?? this.milestone,
  );

  @override
  bool operator ==(Object other) =>
      other is GanttTaskDraft &&
      other.label == label &&
      other.id == id &&
      other.start == start &&
      other.end == end &&
      other.done == done &&
      other.active == active &&
      other.critical == critical &&
      other.milestone == milestone;

  @override
  int get hashCode =>
      Object.hash(label, id, start, end, done, active, critical, milestone);
}

List<String> _ids(String? text, String word) =>
    text != null && text.startsWith(word)
    ? text.substring(word.length).split(' ')
    : const [];

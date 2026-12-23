import 'package:flutter/foundation.dart';
import 'package:niman/src/journal/journal_insights.dart';

/// How long a stretch the Statistics page shows.
enum StatisticsSpan {
  /// Seven days, from the library's first day of the week.
  week,

  /// A calendar month.
  month,

  /// A calendar year.
  year,
}

/// The days from `start` up to `end`, which is not one of them.
typedef DayRange = ({DateTime start, DateTime end});

/// A week, a month or a year on the Statistics page (#1576), and the parts
/// its bars are of.
@immutable
final class StatisticsPeriod {
  const new _(this.span, this.start, this.end, this.firstDayIndex);

  /// The [span] that holds `day`, weeks starting on `firstDayIndex` as
  /// Material counts it: 0 for Sunday.
  factory of(StatisticsSpan span, DateTime day, {required int firstDayIndex}) {
    final (start, end) = switch (span) {
      StatisticsSpan.week => () {
        final start = journalWeekStart(day, firstDayIndex);
        return (start, DateTime(start.year, start.month, start.day + 7));
      }(),
      StatisticsSpan.month => (
        DateTime(day.year, day.month),
        DateTime(day.year, day.month + 1),
      ),
      StatisticsSpan.year => (DateTime(day.year), DateTime(day.year + 1)),
    };
    return StatisticsPeriod._(span, start, end, firstDayIndex);
  }

  /// How long it is.
  final StatisticsSpan span;

  /// Its first day.
  final DateTime start;

  /// The day after its last.
  final DateTime end;

  /// The day its weeks start on, 0 for Sunday.
  final int firstDayIndex;

  /// Its last day.
  DateTime get last => DateTime(end.year, end.month, end.day - 1);

  /// Whether [day] is in it.
  bool holds(DateTime day) => !day.isBefore(start) && day.isBefore(end);

  /// The one before it.
  StatisticsPeriod get previous => StatisticsPeriod.of(
    span,
    DateTime(start.year, start.month, start.day - 1),
    firstDayIndex: firstDayIndex,
  );

  /// The one after it.
  StatisticsPeriod get next =>
      StatisticsPeriod.of(span, end, firstDayIndex: firstDayIndex);

  /// What its bars are of: a week's days, a month's weeks, each cut to the
  /// month, a year's months.
  List<DayRange> get parts {
    final parts = <DayRange>[];
    var at = start;
    while (at.isBefore(end)) {
      final next = switch (span) {
        StatisticsSpan.week => DateTime(at.year, at.month, at.day + 1),
        StatisticsSpan.month => () {
          final week = journalWeekStart(at, firstDayIndex);
          return DateTime(week.year, week.month, week.day + 7);
        }(),
        StatisticsSpan.year => DateTime(at.year, at.month + 1),
      };
      parts.add((start: at, end: next.isAfter(end) ? end : next));
      at = next;
    }
    return parts;
  }

  @override
  bool operator ==(Object other) =>
      other is StatisticsPeriod &&
      span == other.span &&
      start == other.start &&
      firstDayIndex == other.firstDayIndex;

  @override
  int get hashCode => Object.hash(span, start, firstDayIndex);
}

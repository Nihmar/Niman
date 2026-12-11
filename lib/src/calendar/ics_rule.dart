/// An `RRULE` of an `.ics` file (#1491): read, mapped to the `rec:` rule
/// `calendar.txt` writes when it has one for it, and expanded into days when
/// it has not.
///
/// Mapped, since `rec:` says it: every N days, weeks (on listed weekdays),
/// months (on the day of the month the event starts on, up to the 28th, or on
/// its nth weekday) and years. Everything else the rule can say — a day of
/// the month other than the start's, several days in a month, a set position,
/// a week number, the hour — has no `rec:`: such a rule is expanded into the
/// days it falls on. One this module cannot expand either (an hourly rule,
/// `BYSETPOS`, `BYWEEKNO`, `BYYEARDAY`) does not parse: [IcsRule.parse] is
/// null, and the event is kept on its first day.
///
/// Pure Dart, no I/O.
library;

import 'package:meta/meta.dart';
import 'package:niman/src/core/recurrence/recurrence_rule.dart';
import 'package:niman/src/core/recurrence/recurrence_unit.dart';
import 'package:niman/src/core/recurrence/recurrence_weekday.dart';

/// The frequencies a rule counts in.
enum IcsFrequency {
  /// `DAILY`.
  daily,

  /// `WEEKLY`.
  weekly,

  /// `MONTHLY`.
  monthly,

  /// `YEARLY`.
  yearly,
}

/// A rule of an `.ics` file.
@immutable
final class IcsRule {
  /// A rule; use [IcsRule.parse].
  const new({
    required this.frequency,
    required this.interval,
    this.count,
    this.until,
    this.byDay = const <({int? nth, int weekday})>[],
    this.byMonthDay = const <int>[],
    this.byMonth = const <int>[],
    this.weekStart = DateTime.monday,
  });

  /// The rule written as [value], or null for one with no readable
  /// frequency or one this module does not read: an hourly rule, a
  /// `BYSETPOS`, a `BYWEEKNO`, a `BYYEARDAY`.
  static IcsRule? parse(String value, {DateTime? Function(String)? dateOf}) {
    final parts = <String, String>{};
    for (final part in value.split(';')) {
      final eq = part.indexOf('=');
      if (eq > 0) {
        parts[part.substring(0, eq).toUpperCase()] = part.substring(eq + 1);
      }
    }
    final frequency = switch (parts['FREQ']?.toUpperCase()) {
      'DAILY' => IcsFrequency.daily,
      'WEEKLY' => IcsFrequency.weekly,
      'MONTHLY' => IcsFrequency.monthly,
      'YEARLY' => IcsFrequency.yearly,
      _ => null,
    };
    if (frequency == null) return null;
    for (final key in const ['BYSETPOS', 'BYWEEKNO', 'BYYEARDAY']) {
      if (parts.containsKey(key)) return null;
    }
    final interval = int.tryParse(parts['INTERVAL'] ?? '1') ?? 0;
    if (interval < 1 || interval > RecurrenceRule.maxInterval) return null;
    final count = parts['COUNT'] == null ? null : int.tryParse(parts['COUNT']!);
    if (parts.containsKey('COUNT') && (count == null || count < 1)) return null;
    final until = parts['UNTIL'] == null ? null : dateOf?.call(parts['UNTIL']!);
    final byDay = <({int? nth, int weekday})>[];
    for (final item in (parts['BYDAY'] ?? '').split(',')) {
      if (item.isEmpty) continue;
      final m = RegExp(r'^([+-]?\d{1,2})?(MO|TU|WE|TH|FR|SA|SU)$')
          .firstMatch(item.toUpperCase());
      if (m == null) return null;
      byDay.add((
        nth: m[1] == null ? null : int.parse(m[1]!),
        weekday: weekdayFromCode(m[2]!)!,
      ));
    }
    List<int>? numbers(String key, int min, int max) {
      final text = parts[key];
      if (text == null) return const <int>[];
      final out = <int>[];
      for (final item in text.split(',')) {
        final n = int.tryParse(item);
        if (n == null || n == 0 || n < min || n > max) return null;
        out.add(n);
      }
      return out;
    }

    final byMonthDay = numbers('BYMONTHDAY', -31, 31);
    final byMonth = numbers('BYMONTH', 1, 12);
    if (byMonthDay == null || byMonth == null) return null;
    final wkst = weekdayFromCode((parts['WKST'] ?? 'MO').toLowerCase());
    return IcsRule(
      frequency: frequency,
      interval: interval,
      count: count,
      until: until,
      byDay: byDay,
      byMonthDay: byMonthDay,
      byMonth: byMonth,
      weekStart: wkst ?? DateTime.monday,
    );
  }

  /// What the interval counts.
  final IcsFrequency frequency;

  /// Every how many of them.
  final int interval;

  /// How many occurrences, the first included, or null.
  final int? count;

  /// The last day, or null.
  final DateTime? until;

  /// `BYDAY`: weekdays (`DateTime.monday` to `sunday`), each with its nth
  /// in the month when one is written.
  final List<({int? nth, int weekday})> byDay;

  /// `BYMONTHDAY`, negative counting from the month's end.
  final List<int> byMonthDay;

  /// `BYMONTH`.
  final List<int> byMonth;

  /// `WKST`: the day weeks start on.
  final int weekStart;

  /// The `rec:` rule that is this one for an event starting on [start], or
  /// null when `calendar.txt` has none for it.
  RecurrenceRule? recurrenceFor(DateTime start) {
    final plainDays = byDay.every((d) => d.nth == null);
    switch (frequency) {
      case IcsFrequency.daily:
        if (byDay.isNotEmpty || byMonthDay.isNotEmpty || byMonth.isNotEmpty) {
          return null;
        }
        return RecurrenceRule(unit: RecurrenceUnit.day, interval: interval);
      case IcsFrequency.weekly:
        if (byMonthDay.isNotEmpty || byMonth.isNotEmpty || !plainDays) {
          return null;
        }
        // A week counted from another day than Monday is not a rec: week.
        if (interval > 1 && weekStart != DateTime.monday) return null;
        final days = {for (final d in byDay) d.weekday}.toList()..sort();
        final own =
            days.isEmpty || (days.length == 1 && days.first == start.weekday);
        return RecurrenceRule(
          unit: RecurrenceUnit.week,
          interval: interval,
          weekdays: own ? const <int>[] : days,
        );
      case IcsFrequency.monthly:
        if (byMonth.isNotEmpty) return null;
        if (byDay.length == 1 && byDay.first.nth != null) {
          if (byMonthDay.isNotEmpty) return null;
          final nth = byDay.first.nth!;
          if (nth != -1 && (nth < 1 || nth > 4)) return null;
          final rule = NthWeekday(nth, byDay.first.weekday);
          if (!rule.matches(start)) return null;
          return RecurrenceRule(
            unit: RecurrenceUnit.month,
            interval: interval,
            nthWeekday: rule,
          );
        }
        if (byDay.isNotEmpty) return null;
        final dayOk =
            byMonthDay.isEmpty ||
            (byMonthDay.length == 1 && byMonthDay.first == start.day);
        // A day past the 28th is skipped by a short month here, and
        // clamped by `rec:1m`.
        if (!dayOk || start.day > 28) return null;
        return RecurrenceRule(unit: RecurrenceUnit.month, interval: interval);
      case IcsFrequency.yearly:
        if (byDay.isNotEmpty) return null;
        final monthOk =
            byMonth.isEmpty ||
            (byMonth.length == 1 && byMonth.first == start.month);
        final dayOk =
            byMonthDay.isEmpty ||
            (byMonthDay.length == 1 && byMonthDay.first == start.day);
        if (!monthOk || !dayOk) return null;
        // 29 February clamps to 28 in `rec:`, and is skipped here.
        if (start.month == 2 && start.day == 29) return null;
        return RecurrenceRule(unit: RecurrenceUnit.year, interval: interval);
    }
  }

  /// Whether [day] is one this rule falls on, [start] being the first.
  bool _falls(DateTime day, DateTime start) {
    switch (frequency) {
      case IcsFrequency.daily:
        if (_daysBetween(start, day) % interval != 0) return false;
      case IcsFrequency.weekly:
        final weeks = _daysBetween(_weekOf(start), _weekOf(day)) ~/ 7;
        if (weeks % interval != 0) return false;
      case IcsFrequency.monthly:
        final months = (day.year - start.year) * 12 + day.month - start.month;
        if (months % interval != 0) return false;
      case IcsFrequency.yearly:
        if ((day.year - start.year) % interval != 0) return false;
    }
    if (byMonth.isNotEmpty) {
      if (!byMonth.contains(day.month)) return false;
    } else if (frequency == IcsFrequency.yearly && day.month != start.month) {
      return false;
    }
    if (byMonthDay.isNotEmpty) {
      final last = DateTime(day.year, day.month + 1, 0).day;
      if (!byMonthDay.any(
        (n) => n > 0 ? n == day.day : last + n + 1 == day.day,
      )) {
        return false;
      }
    }
    if (byDay.isNotEmpty) {
      if (!byDay.any((d) => d.weekday == day.weekday && _nthOk(d.nth, day))) {
        return false;
      }
    } else if (byMonthDay.isEmpty) {
      switch (frequency) {
        case IcsFrequency.daily:
          break;
        case IcsFrequency.weekly:
          if (day.weekday != start.weekday) return false;
        case IcsFrequency.monthly:
        case IcsFrequency.yearly:
          if (day.day != start.day) return false;
      }
    }
    return true;
  }

  bool _nthOk(int? nth, DateTime day) {
    // Only a monthly or a yearly rule counts weekdays in a month.
    if (nth == null || frequency == IcsFrequency.weekly) return true;
    if (nth > 0) return (day.day - 1) ~/ 7 + 1 == nth;
    final last = DateTime(day.year, day.month + 1, 0).day;
    return (last - day.day) ~/ 7 + 1 == -nth;
  }

  DateTime _weekOf(DateTime day) {
    final back = (day.weekday - weekStart + 7) % 7;
    return DateTime(day.year, day.month, day.day - back);
  }

  /// The days the rule falls on from [start], the first included, no later
  /// than [limit] nor [until], at most [count] and [cap] of them.
  List<DateTime> days(
    DateTime start, {
    required DateTime limit,
    int cap = 1000,
  }) {
    final out = <DateTime>[start];
    final last = until != null && until!.isBefore(limit) ? until! : limit;
    var day = DateTime(start.year, start.month, start.day + 1);
    var guard = 0;
    while (!day.isAfter(last) && out.length < cap && guard++ < 40000) {
      if (count != null && out.length >= count!) break;
      if (_falls(day, start)) out.add(day);
      day = DateTime(day.year, day.month, day.day + 1);
    }
    return count != null && out.length > count! ? out.sublist(0, count) : out;
  }

  static int _daysBetween(DateTime from, DateTime to) => DateTime.utc(
    to.year,
    to.month,
    to.day,
  ).difference(DateTime.utc(from.year, from.month, from.day)).inDays;
}

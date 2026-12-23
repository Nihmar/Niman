import 'package:niman/src/activity/activity_totals.dart';
import 'package:niman/src/activity/file_activity.dart';
import 'package:niman/src/activity/statistic.dart';
import 'package:niman/src/activity/statistics_period.dart';

/// Everything the Statistics page counts, by day (#1576): what the library's
/// files say and what the record holds.
final class ActivityHistory {
  /// The history of [files], and of the days [recorded].
  factory of(
    FileActivity files, [
    Map<DateTime, ActivityTotals> recorded = const {},
  ]) {
    final days = <DateTime, Map<Statistic, int>>{};
    void put(Statistic statistic, Map<DateTime, int> counts) {
      for (final MapEntry(key: day, value: count) in counts.entries) {
        if (count > 0) (days[day] ??= {})[statistic] = count;
      }
    }

    put(Statistic.tasks, files.tasks);
    put(Statistic.journal, files.journal);
    put(Statistic.books, files.books);
    for (final MapEntry(key: day, value: totals) in recorded.entries) {
      for (final statistic in Statistic.values) {
        final number = statistic.number;
        if (number == null || totals[number] <= 0) continue;
        (days[day] ??= {})[statistic] = totals[number];
      }
    }
    return ActivityHistory._(days);
  }

  new _(this._days);

  final Map<DateTime, Map<Statistic, int>> _days;

  /// Whether [statistic] was ever counted.
  bool has(Statistic statistic) =>
      _days.values.any((day) => day.containsKey(statistic));

  /// The first day with anything of [statistic], null for none.
  DateTime? firstOf(Statistic statistic) {
    DateTime? first;
    for (final MapEntry(key: day, value: counts) in _days.entries) {
      if (!counts.containsKey(statistic)) continue;
      if (first == null || day.isBefore(first)) first = day;
    }
    return first;
  }

  /// How much of [statistic] there was on [day], a date.
  int on(DateTime day, Statistic statistic) => _days[day]?[statistic] ?? 0;

  /// How much of [statistic] there was in [period].
  int total(Statistic statistic, StatisticsPeriod period) {
    var total = 0;
    for (final MapEntry(key: day, value: counts) in _days.entries) {
      if (period.holds(day)) total += counts[statistic] ?? 0;
    }
    return total;
  }

  /// How many kinds of thing were done on [day]: a task, a journal entry, a
  /// book finished, reading, studying, writing. Kinds and not amounts, since
  /// minutes and tasks do not add up.
  int kindsOn(DateTime day) {
    final counts = _days[day];
    if (counts == null) return 0;
    return {
      for (final statistic in counts.keys)
        switch (statistic) {
          Statistic.cards => Statistic.study,
          Statistic.notes => Statistic.words,
          _ => statistic,
        },
    }.length;
  }
}

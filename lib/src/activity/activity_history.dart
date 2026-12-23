import 'package:niman/src/activity/activity_totals.dart';
import 'package:niman/src/activity/file_activity.dart';
import 'package:niman/src/activity/statistic.dart';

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

  /// The first day with anything, null for none.
  late final DateTime? first = _days.keys.fold(
    null,
    (first, day) => first == null || day.isBefore(first) ? day : first,
  );

  /// How much of [statistic] there was on [day], a date.
  int on(DateTime day, Statistic statistic) => _days[day]?[statistic] ?? 0;

  /// How much of [statistic] there was from [start] up to [end], which is not
  /// counted.
  int total(Statistic statistic, DateTime start, DateTime end) {
    var total = 0;
    for (final MapEntry(key: day, value: counts) in _days.entries) {
      if (day.isBefore(start) || !day.isBefore(end)) continue;
      total += counts[statistic] ?? 0;
    }
    return total;
  }

  /// How many days from [start] up to [end], which is not counted, had
  /// anything of [among].
  int activeDays(
    DateTime start,
    DateTime end, {
    required Set<Statistic> among,
  }) => _days.keys
      .where((day) => !day.isBefore(start) && day.isBefore(end))
      .where((day) => kindsOn(day, among: among) > 0)
      .length;

  /// How many kinds of thing [among] these were done on [day]: a task, a
  /// journal entry, a book finished, reading, studying, writing. Kinds and not
  /// amounts, since minutes and tasks do not add up.
  int kindsOn(DateTime day, {required Set<Statistic> among}) {
    final counts = _days[day];
    if (counts == null) return 0;
    return {
      for (final statistic in counts.keys.where(among.contains))
        switch (statistic) {
          Statistic.cards => Statistic.study,
          Statistic.notes => Statistic.words,
          _ => statistic,
        },
    }.length;
  }
}

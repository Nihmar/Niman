/// What the journal says of its entries without keeping anything new
/// (#1486): the streak of days written, the entries of the same date in the
/// years before, and the days of a week.
///
/// Pure: the caller lists the days that have an entry (`journalDays`).
library;

/// The days in a row, ending [today] or the day before, that have an entry
/// in [days]: a streak is not broken by a day that has not been written yet.
int journalStreak(Iterable<DateTime> days, DateTime today) {
  final set = days.toSet();
  var day = DateTime(today.year, today.month, today.day);
  if (!set.contains(day)) day = DateTime(day.year, day.month, day.day - 1);
  var streak = 0;
  while (set.contains(day)) {
    streak++;
    day = DateTime(day.year, day.month, day.day - 1);
  }
  return streak;
}

/// The entries of [days] written on [today]'s date in an earlier year,
/// newest year first, at most [limit]. A 29th of February matches only the
/// leap years that have it.
List<DateTime> journalOnThisDay(
  Iterable<DateTime> days,
  DateTime today, {
  int limit = 5,
}) {
  final same = [
    for (final day in days)
      if (day.year < today.year &&
          day.month == today.month &&
          day.day == today.day)
        day,
  ]..sort((a, b) => b.compareTo(a));
  return same.length <= limit ? same : same.sublist(0, limit);
}

/// The first day of the week holding [day], a week starting on
/// [firstDayIndex] as Material counts it: 0 for Sunday, 1 for Monday, 6 for
/// Saturday.
DateTime journalWeekStart(DateTime day, int firstDayIndex) {
  final back = (day.weekday % 7 - firstDayIndex + 7) % 7;
  return DateTime(day.year, day.month, day.day - back);
}

/// The seven days of the week starting on [start].
List<DateTime> journalWeekDays(DateTime start) => [
  for (var i = 0; i < 7; i++) DateTime(start.year, start.month, start.day + i),
];

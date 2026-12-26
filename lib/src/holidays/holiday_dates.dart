/// When each [Holiday] falls, and which one a day is decorated for.
library;

import 'package:niman/src/core/calendar_days.dart';
import 'package:niman/src/core/language.dart';
import 'package:niman/src/holidays/holiday.dart';

/// The days one holiday is decorated for, the first and the last, and the one
/// it falls on among them.
typedef HolidaySpan = ({
  Holiday holiday,
  DateTime first,
  DateTime last,
  DateTime day,
});

/// The spans of [holiday] whose day is in [year], as [language] keeps it: one,
/// or two where Christmas is kept twice, or none past the end of a table.
List<HolidaySpan> holidaySpans(
  Holiday holiday,
  AppLanguage language,
  int year,
) {
  HolidaySpan around(DateTime day, {int before = 0, int after = 0}) => (
    holiday: holiday,
    first: addCalendarDays(day, -before),
    last: addCalendarDays(day, after),
    day: day,
  );
  DateTime on(int month, int day) => DateTime(year, month, day);

  switch (holiday) {
    case Holiday.newYear:
      return [around(on(12, 31), after: 1)];
    case Holiday.valentine:
      return [around(on(2, 14))];
    case Holiday.easter:
      final sunday = _orthodox.contains(language)
          ? orthodoxEaster(year)
          : westernEaster(year);
      return [around(sunday, before: 1, after: 1)];
    case Holiday.bookDay:
      return [around(on(4, 23))];
    case Holiday.halloween:
      // Over at midnight: 1 November is a day of mourning in many places.
      return [around(on(10, 31), before: 2)];
    case Holiday.christmas:
      return [
        if (_christmasInJanuary.contains(language))
          around(on(1, 7), before: 7, after: 1),
        if (!_christmasInJanuary.contains(language) ||
            language == AppLanguage.belarusian)
          around(on(12, 25), before: 7, after: 1),
      ];
    case Holiday.epiphany:
      return [around(on(1, 6), before: 1)];
    case Holiday.lunarNewYear:
      return [
        if (_lunarNewYears[year] case (final month, final day)?)
          around(on(month, day), before: 1),
      ];
    case Holiday.carnival:
      return [around(addCalendarDays(westernEaster(year), -47), before: 5)];
    case Holiday.firstMarch:
      return [around(on(3, 1))];
    case Holiday.midsummer:
      return [
        switch (language) {
          // The Friday of 19 to 25 June.
          AppLanguage.swedish || AppLanguage.finnish => around(
            on(6, 25 - (on(6, 25).weekday - DateTime.friday) % 7),
            after: 1,
          ),
          AppLanguage.lithuanian => around(on(6, 24), before: 1),
          _ => around(on(6, 23), after: 1),
        },
      ];
    case Holiday.diwali:
      return [
        if (_diwalis[year] case (final month, final day)?)
          around(on(month, day)),
      ];
    case Holiday.saintNicholas:
      return [
        around(
          on(12, switch (language) {
            AppLanguage.dutch || AppLanguage.czech => 5,
            _ => 6,
          }),
        ),
      ];
  }
}

/// The holiday [today] is decorated for in [language], of the ones [isOn], or
/// null. One at a time: one that falls today before one that is near, then a
/// big one, then the language's own.
HolidaySpan? holidayOf(
  DateTime today,
  AppLanguage language, {
  required bool Function(Holiday holiday) isOn,
}) {
  final day = DateTime(today.year, today.month, today.day);
  HolidaySpan? best;
  var bestRank = -1;
  for (final holiday in Holiday.values) {
    if (!isOn(holiday)) continue;
    // A span near the turn of the year is its neighbour's: 1 January is
    // December's, and 31 December may be January's.
    for (var year = day.year - 1; year <= day.year + 1; year++) {
      for (final span in holidaySpans(holiday, language, year)) {
        if (day.isBefore(span.first) || day.isAfter(span.last)) continue;
        final rank =
            (_fallsOn(span, day) ? 4 : 0) +
            (holiday.big ? 2 : 0) +
            (holiday.languages?.contains(language) ?? false ? 1 : 0);
        if (rank > bestRank) (best, bestRank) = (span, rank);
      }
    }
  }
  return best;
}

/// The span of [holiday] that [today] is in, or the next one to come.
HolidaySpan? nextHolidaySpan(
  Holiday holiday,
  AppLanguage language,
  DateTime today,
) {
  final day = DateTime(today.year, today.month, today.day);
  for (var year = day.year - 1; year <= day.year + 1; year++) {
    for (final span in holidaySpans(holiday, language, year)) {
      if (!day.isAfter(span.last)) return span;
    }
  }
  return null;
}

/// Whether [holiday]'s eggs are the red ones of the Orthodox Easter.
bool hasRedEggs(Holiday holiday, AppLanguage language) =>
    holiday == Holiday.easter && _orthodox.contains(language);

/// Whether [span] falls on [day] itself; New Year's does on both its days.
bool _fallsOn(HolidaySpan span, DateTime day) =>
    day == span.day || span.holiday == Holiday.newYear;

/// Easter Sunday of the Western churches in [year] (the Gregorian computus, as
/// Meeus, Jones and Butcher wrote it).
DateTime westernEaster(int year) {
  final a = year % 19;
  final b = year ~/ 100;
  final c = year % 100;
  final f = (b + 8) ~/ 25;
  final g = (b - f + 1) ~/ 3;
  final h = (19 * a + b - b ~/ 4 - g + 15) % 30;
  final l = (32 + 2 * (b % 4) + 2 * (c ~/ 4) - h - c % 4) % 7;
  final m = (a + 11 * h + 22 * l) ~/ 451;
  final n = h + l - 7 * m + 114;
  return DateTime(year, n ~/ 31, n % 31 + 1);
}

/// Easter Sunday of the Orthodox churches in [year]: the Julian computus, read
/// on the Gregorian calendar.
DateTime orthodoxEaster(int year) {
  final d = (19 * (year % 19) + 15) % 30;
  final e = (2 * (year % 4) + 4 * (year % 7) - d + 34) % 7;
  final n = d + e + 114;
  final ahead = year ~/ 100 - year ~/ 400 - 2;
  return DateTime(year, n ~/ 31, n % 31 + 1 + ahead);
}

const Set<AppLanguage> _orthodox = {
  AppLanguage.greek,
  AppLanguage.romanian,
  AppLanguage.bulgarian,
  AppLanguage.serbian,
  AppLanguage.macedonian,
  AppLanguage.ukrainian,
  AppLanguage.belarusian,
};

/// The languages whose churches keep Christmas by the Julian calendar. In
/// Belarus both days are holidays.
const Set<AppLanguage> _christmasInJanuary = {
  AppLanguage.serbian,
  AppLanguage.macedonian,
  AppLanguage.belarusian,
};

/// The first day of the lunar year, by month and day.
///
/// A table and not a calculation: ICU's Chinese calendar is a day off in 2027
/// and in 2030, whose new moons fall within ten minutes of midnight in Beijing.
/// These are the days of the astronomical new moon there. To be made longer
/// before it ends; after it, nothing is decorated.
const Map<int, (int, int)> _lunarNewYears = {
  2026: (2, 17),
  2027: (2, 6),
  2028: (1, 26),
  2029: (2, 13),
  2030: (2, 3),
  2031: (1, 23),
  2032: (2, 11),
  2033: (1, 31),
  2034: (2, 19),
  2035: (2, 8),
  2036: (1, 28),
  2037: (2, 15),
  2038: (2, 4),
  2039: (1, 24),
  2040: (2, 12),
};

/// Diwali's main day, Lakshmi Puja, by month and day: the evening of the new
/// moon in India. Through 2030 as the Indian calendars print it, then by the
/// same rule; 2036 and 2037 are too close to sunset to tell by it.
const Map<int, (int, int)> _diwalis = {
  2026: (11, 8),
  2027: (10, 29),
  2028: (10, 17),
  2029: (11, 5),
  2030: (10, 26),
  2031: (11, 14),
  2032: (11, 2),
  2033: (10, 22),
  2034: (11, 10),
  2035: (10, 30),
};

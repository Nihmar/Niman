/// The calendars a story is dated by (#1595): the real one, and the ones a note
/// of `type: story-calendar` makes up.
library;

import 'package:meta/meta.dart';
import 'package:niman/src/projects/sheet_values.dart';
import 'package:niman/src/projects/story_date.dart';

/// The `type:` of a note that is a calendar.
const String storyCalendarNoteType = 'story-calendar';

/// The property of a project note that names its main calendar.
const String projectCalendarKey = 'calendar';

/// The property of a calendar that says the main calendar's day its own first
/// day falls on.
const String calendarDayOneKey = 'day_one';

/// The days a month has more in a leap year, and which years those are: one in
/// the first of `every`, but not one in the second, but one in the third, as
/// the 4, 100 and 400 of the real calendar.
typedef StoryLeap = ({int days, List<int> every});

/// A month of an invented calendar: its name, how many days it has, and how
/// many more in a leap year.
typedef StoryMonth = ({String name, int days, StoryLeap? leap});

/// The years a leap day comes, out of [text], `4` or `4/100/400`; null when
/// they say nothing: each is a multiple of the one before it.
List<int>? leapYearsOf(String text) {
  final every = [for (final it in text.split('/')) int.tryParse(it.trim())];
  var last = 1;
  for (final years in every) {
    if (years == null || years <= last || years % last != 0) return null;
    last = years;
  }
  return every.nonNulls.toList();
}

/// A calendar: how many days its months have, and what they are called.
///
/// An invented one has the same months every year, some of them longer in the
/// leap ones.
@immutable
final class StoryCalendar {
  /// The calendar of the note at [path].
  const new({
    required String this.path,
    this.name = '',
    this.months = const [],
    this.broken = const [],
    this.week = const [],
    this.era = '',
    this.eraBefore = '',
    this.dayOne,
  });

  /// The real calendar, leap years included.
  const new real()
    : path = null,
      name = '',
      months = const [],
      broken = const [],
      week = const [],
      era = '',
      eraBefore = '',
      dayOne = null;

  /// The calendar the note at [path] writes in its [text].
  factory read(String text, {required String path, required String name}) {
    final values = readSheetValues(text) ?? const <String, SheetValue>{};
    final months = <StoryMonth>[];
    final broken = <String>[];
    for (final written in values['months']?.texts ?? const <String>[]) {
      final month = _monthOf(written);
      month == null ? broken.add(written) : months.add(month);
    }
    return StoryCalendar(
      path: path,
      name: name,
      months: months,
      broken: broken,
      week: values['week']?.texts ?? const [],
      era: values['era']?.text ?? '',
      eraBefore: values['era_before']?.text ?? '',
      dayOne: StoryDate.tryParse(values[calendarDayOneKey]?.text),
    );
  }

  static final RegExp _month = RegExp(
    r'^([^+]*[^+\s])\s+(\d{1,4})(?:\s*\+\s*(\d{1,4})\s+every\s+([\d/ ]+))?$',
  );

  /// The month `Wind 36` or `Wind 36 +1 every 4` writes; null for one that
  /// does not say its days.
  static StoryMonth? _monthOf(String written) {
    final match = _month.firstMatch(written);
    final days = int.tryParse(match?.group(2) ?? '') ?? 0;
    if (days < 1 || days > 1000) return null;
    final more = match!.group(3);
    if (more == null) return (name: match.group(1)!, days: days, leap: null);
    final every = leapYearsOf(match.group(4)!);
    final leap = int.parse(more);
    return every == null || leap < 1 || leap > 1000
        ? null
        : (name: match.group(1)!, days: days, leap: (days: leap, every: every));
  }

  /// The library-relative path of its note; null for the real one.
  final String? path;

  /// What it is called: its note's name; empty for the real one.
  final String name;

  /// Its months, in order; none for the real one.
  final List<StoryMonth> months;

  /// The lines of `months:` that say no number of days, as written.
  final List<String> broken;

  /// The names of the days of its week; none for a calendar without weeks,
  /// and for the real one, whose names are the app's.
  final List<String> week;

  /// What is written after the year.
  final String era;

  /// What is written after a year before the first, in place of its sign.
  final String eraBefore;

  /// The day of the main calendar its first day falls on, for one that is not
  /// the main one.
  final StoryDate? dayOne;

  /// Whether it is the real one.
  bool get isReal => path == null;

  /// Whether days can be counted by it: every month says how long it is.
  bool get counts => isReal || (months.isNotEmpty && broken.isEmpty);

  /// How many months a year has.
  int get monthCount => isReal ? 12 : months.length;

  /// How many days the week has; 0 for a calendar without weeks.
  int get weekLength => isReal ? 7 : week.length;

  /// How many days the year of an invented calendar has, when it is no leap
  /// one.
  int get yearLength => months.fold(0, (sum, month) => sum + month.days);

  /// How many more it can have in a leap one.
  int get leapDays =>
      months.fold(0, (sum, month) => sum + (month.leap?.days ?? 0));

  /// How many leap years of [every] there are from the year 1 to [year]; less
  /// than none before it.
  static int _leapsTo(int year, List<int> every) {
    var count = 0;
    for (final (i, years) in every.indexed) {
      final times = (year - year % years) ~/ years;
      count += i.isEven ? times : -times;
    }
    return count;
  }

  /// How many days [month] of an invented calendar has in [year].
  static int _daysOf(StoryMonth month, int year) => switch (month.leap) {
    (:final days, :final every)
        when _leapsTo(year, every) > _leapsTo(year - 1, every) =>
      month.days + days,
    _ => month.days,
  };

  /// The place in the count of the first day of [year] of an invented calendar.
  int _firstOf(int year) => months.fold(
    (year - 1) * yearLength,
    (sum, month) => switch (month.leap) {
      (:final days, :final every) => sum + days * _leapsTo(year - 1, every),
      null => sum,
    },
  );

  /// How many days [month] of [year] has; 0 for one there is not.
  int daysIn(int year, int month) => month < 1 || month > monthCount
      ? 0
      : isReal
      ? DateTime.utc(year, month + 1, 0).day
      : _daysOf(months[month - 1], year);

  /// The place of [date] in the count of days, 0 for the first day of the
  /// first year; null for a day the calendar does not have.
  int? dayOf(StoryDate date) {
    if (!counts) return null;
    if (date.day < 1 || date.day > daysIn(date.year, date.month)) return null;
    if (isReal) {
      return DateTime.utc(
        date.year,
        date.month,
        date.day,
      ).difference(DateTime.utc(1)).inDays;
    }
    var days = _firstOf(date.year) + date.day - 1;
    for (final month in months.take(date.month - 1)) {
      days += _daysOf(month, date.year);
    }
    return days;
  }

  /// The day at [day] of the count, at the time [minutes].
  StoryDate at(int day, {int? minutes}) {
    if (isReal) {
      final date = DateTime.utc(1).add(Duration(days: day));
      return StoryDate(date.year, date.month, date.day, minutes: minutes);
    }
    // The year by its mean length, then the one the day is in: a year or two
    // from it at the most.
    var mean = yearLength.toDouble();
    for (final month in months) {
      if (month.leap case (:final days, :final every)) {
        for (final (i, years) in every.indexed) {
          mean += (i.isEven ? days : -days) / years;
        }
      }
    }
    var year = (day / mean).floor() + 1;
    while (_firstOf(year) > day) {
      year--;
    }
    while (_firstOf(year + 1) <= day) {
      year++;
    }
    var rest = day - _firstOf(year);
    var month = 0;
    while (rest >= _daysOf(months[month], year)) {
      rest -= _daysOf(months[month], year);
      month++;
    }
    return StoryDate(year, month + 1, rest + 1, minutes: minutes);
  }

  /// The place in the week of the day at [day] of the count.
  int weekdayOf(int day) => day % weekLength;
}

/// The calendars of a project: the main one, which its notes are written in,
/// and the others, which are ways to read a date and to type it.
@immutable
final class ProjectCalendars {
  /// The calendars [main] and [others]; one that does not say which day of the
  /// main one it starts on cannot be used, and is left out.
  new({
    this.main = const StoryCalendar.real(),
    Iterable<StoryCalendar> others = const [],
    this.named,
    this.inherited = false,
    this.near,
  }) : others = [
         for (final other in others)
           if (other.counts && _offsetOf(main, other) != null) other,
       ];

  /// The calendar the notes are written in.
  final StoryCalendar main;

  /// The path of the note the project names as its main calendar. It is not
  /// [main] while its months are still to be written.
  final String? named;

  /// Whether the main calendar is that of the project this one is part of,
  /// naming none itself.
  final bool inherited;

  /// The others that can be read.
  final List<StoryCalendar> others;

  /// A day the project is about, for a picker with nothing to start from.
  final StoryDate? near;

  /// Every one, the main one first.
  List<StoryCalendar> get all => [main, ...others];

  static int? _offsetOf(StoryCalendar main, StoryCalendar other) =>
      other.dayOne == null ? null : main.dayOf(other.dayOne!);

  /// [date], of the main calendar, as [calendar] says it; null for a day the
  /// main one does not have.
  StoryDate? inCalendar(StoryDate date, StoryCalendar calendar) {
    if (calendar.path == main.path) return date;
    final day = main.dayOf(date);
    final offset = _offsetOf(main, calendar);
    return day == null || offset == null
        ? null
        : calendar.at(day - offset, minutes: date.minutes);
  }

  /// The day of the main calendar that is [date] of [calendar]; null for a day
  /// [calendar] does not have.
  StoryDate? fromCalendar(StoryDate date, StoryCalendar calendar) {
    if (calendar.path == main.path) return date;
    final day = calendar.dayOf(date);
    final offset = _offsetOf(main, calendar);
    return day == null || offset == null
        ? null
        : main.at(day + offset, minutes: date.minutes);
  }

  /// The day of the main calendar [calendar] starts on, when its [theirs] is
  /// the main one's [date]; null when one of the two is no day.
  StoryDate? dayOneOf(
    StoryCalendar calendar, {
    required StoryDate theirs,
    required StoryDate date,
  }) {
    final day = main.dayOf(date);
    final their = calendar.dayOf(theirs);
    return day == null || their == null ? null : main.at(day - their);
  }
}

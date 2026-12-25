/// A day of a story (#1595): a year, a month and a day in numbers, with a time
/// or without one, always of the project's main calendar.
library;

import 'package:meta/meta.dart';

/// One day, as a note writes it: `312-08-17`, or `312-08-17 14:30`.
///
/// What the numbers are called is the calendar's to say; which of two days
/// comes first needs no calendar.
@immutable
final class StoryDate implements Comparable<StoryDate> {
  /// Creates the day.
  const new(this.year, this.month, this.day, {this.minutes});

  static final RegExp _written = RegExp(
    r'^(-?\d{1,5})-(\d{1,2})-(\d{1,2})(?:[ T](\d{1,2}):(\d{2})(?::\d{2})?)?$',
  );

  /// The day [text] writes; null when it writes none.
  static StoryDate? tryParse(String? text) {
    final match = _written.firstMatch(text?.trim() ?? '');
    if (match == null) return null;
    int number(int group) => int.parse(match.group(group)!);
    final hour = match.group(4) == null ? null : number(4);
    final minute = hour == null ? 0 : number(5);
    if (number(2) < 1 || number(3) < 1) return null;
    if ((hour ?? 0) > 23 || minute > 59) return null;
    return StoryDate(
      number(1),
      number(2),
      number(3),
      minutes: hour == null ? null : hour * 60 + minute,
    );
  }

  /// The year; one before the first is negative.
  final int year;

  /// The month, from 1.
  final int month;

  /// The day of the month, from 1.
  final int day;

  /// The time, in minutes from midnight; null for a day with no time.
  final int? minutes;

  /// The time as it is written, `14:30`; empty without one.
  String get time => switch (minutes) {
    null => '',
    final minutes =>
      '${'${minutes ~/ 60}'.padLeft(2, '0')}:'
          '${'${minutes % 60}'.padLeft(2, '0')}',
  };

  /// The same day at [minutes]; at no time for null.
  StoryDate at(int? minutes) => StoryDate(year, month, day, minutes: minutes);

  /// In the order they happen; a day with no time is before its hours.
  @override
  int compareTo(StoryDate other) {
    if (year != other.year) return year.compareTo(other.year);
    if (month != other.month) return month.compareTo(other.month);
    if (day != other.day) return day.compareTo(other.day);
    return (minutes ?? -1).compareTo(other.minutes ?? -1);
  }

  @override
  bool operator ==(Object other) => other is StoryDate && compareTo(other) == 0;

  @override
  int get hashCode => Object.hash(year, month, day, minutes);

  /// As a note writes it.
  @override
  String toString() {
    final day =
        '$year-${'$month'.padLeft(2, '0')}-${'${this.day}'.padLeft(2, '0')}';
    return minutes == null ? day : '$day $time';
  }
}

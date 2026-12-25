/// What the text of a property is worth (#1598): the number or the day it
/// writes, which the index keeps beside it to compare and to order by.
library;

import 'package:niman/src/projects/story_date.dart';

/// The number [text] writes; null for any other text.
double? fieldNumber(String text) {
  final number = double.tryParse(text.trim());
  return number == null || !number.isFinite ? null : number;
}

/// The day [text] writes, real or of a story, as a number that grows with it;
/// null for any other text.
int? fieldDay(String text) {
  final date = StoryDate.tryParse(text);
  return date == null
      ? null
      : dayWorth(date.year, date.month, date.day, date.minutes);
}

/// The worth of a day: by its year, then its month, then the day. A day with no
/// time ([minutes]) is before its hours. A month or a day past the last, up to
/// 99, is after all of them, which is how the end of a year is written.
int dayWorth(int year, [int month = 0, int day = 0, int? minutes]) =>
    ((year * 100 + month) * 100 + day) * 1441 +
    (minutes == null ? 0 : minutes + 1);

/// What a comparison asks of a value: numbers from one to another, and days
/// from one, inclusive, to another, exclusive. `312` can be either.
typedef FieldRange = ({
  ({double? from, double? to, bool withFrom, bool withTo})? number,
  ({int? from, int? until})? day,
});

final RegExp _compared = RegExp(r'^(>=|<=|>|<|=)(.+)$');
final RegExp _dated = RegExp(r'^(-?\d{1,5})(?:-(\d{1,2}))?$');

/// The range [value] asks for: `>1000`, `>=3.5`, `<312-08`, `=312`, `18..30`,
/// `2026-01..`; null when it is a text like any other.
///
/// A year is all of it, and so is a month: `<=312-08` has the whole of August.
FieldRange? parseFieldRange(String value) {
  final match = _compared.firstMatch(value);
  if (match != null) {
    final bound = _Bound.of(match.group(2)!);
    if (bound == null) return null;
    return switch (match.group(1)) {
      '>' => _range(from: bound, withFrom: false),
      '>=' => _range(from: bound),
      '<' => _range(to: bound, withTo: false),
      '<=' => _range(to: bound),
      _ => _range(from: bound, to: bound),
    };
  }
  final dots = value.indexOf('..');
  if (dots < 0) return null;
  final (from, to) = (value.substring(0, dots), value.substring(dots + 2));
  if (from.isEmpty && to.isEmpty) return null;
  final (first, last) = (_Bound.of(from), _Bound.of(to));
  if (from.isNotEmpty && first == null || to.isNotEmpty && last == null) {
    return null;
  }
  return _range(from: first, to: last);
}

FieldRange? _range({
  _Bound? from,
  _Bound? to,
  bool withFrom = true,
  bool withTo = true,
}) {
  final number =
      (from == null || from.number != null) &&
      (to == null || to.number != null);
  final day =
      (from == null || from.day != null) && (to == null || to.day != null);
  if (!number && !day) return null;
  return (
    number: number
        ? (
            from: from?.number,
            to: to?.number,
            withFrom: withFrom,
            withTo: withTo,
          )
        : null,
    day: day
        ? (
            from: withFrom ? from?.day?.start : from?.day?.end,
            until: withTo ? to?.day?.end : to?.day?.start,
          )
        : null,
  );
}

/// One end of a range, as a number and as the days it names.
final class _Bound {
  const new({this.number, this.day});

  static _Bound? of(String text) {
    final number = fieldNumber(text);
    ({int start, int end})? day;
    if (_dated.firstMatch(text) case final match?) {
      final year = int.parse(match.group(1)!);
      final month = int.tryParse(match.group(2) ?? '');
      day = month == null
          ? (start: dayWorth(year), end: dayWorth(year + 1))
          : (start: dayWorth(year, month), end: dayWorth(year, month + 1));
    } else if (StoryDate.tryParse(text) case final date?) {
      final start = dayWorth(date.year, date.month, date.day, date.minutes);
      day = (
        start: start,
        end: date.minutes == null
            ? dayWorth(date.year, date.month, date.day + 1)
            : start + 1,
      );
    }
    return number == null && day == null
        ? null
        : _Bound(number: number, day: day);
  }

  final double? number;
  final ({int start, int end})? day;
}

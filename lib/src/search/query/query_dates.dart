/// The date of a `modified:` or `created:` filter (#1502): a year, a month or
/// a day, with the comparison in front of it.
library;

/// The span of time a date filter names: from `from`, inclusive, until
/// `until`, exclusive; either is null when the span has no such end.
typedef DateSpan = ({DateTime? from, DateTime? until});

final RegExp _date = RegExp(
  r'^(>=|<=|>|<|=)?(\d{4})(?:-(\d{1,2})(?:-(\d{1,2}))?)?$',
);

/// The span [value] names, in the local time zone, or null when it is not a
/// date filter's value — a month past 12, a day the month does not have.
///
/// `2026` is that whole year, `2026-11` that month, `2026-11-03` that day;
/// `>` takes the notes after the period and `>=` from its start, `<` before
/// its start and `<=` up to its end.
///
/// `2026-01..2026-03` is from the start of the one to the end of the other,
/// and either can be left out (#1598).
DateSpan? parseDateValue(String value) {
  final dots = value.indexOf('..');
  if (dots >= 0) {
    final (from, to) = (value.substring(0, dots), value.substring(dots + 2));
    final first = from.isEmpty ? null : parseDateValue('>=$from');
    final last = to.isEmpty ? null : parseDateValue('<=$to');
    if (first == null && last == null) return null;
    if (from.isNotEmpty && first == null) return null;
    if (to.isNotEmpty && last == null) return null;
    return (from: first?.from, until: last?.until);
  }
  final match = _date.firstMatch(value);
  if (match == null) return null;
  final year = int.parse(match.group(2)!);
  final month = match.group(3);
  final day = match.group(4);
  final m = month == null ? 1 : int.parse(month);
  final d = day == null ? 1 : int.parse(day);
  final start = DateTime(year, m, d);
  // `DateTime` rolls an impossible date over; the date asked for is only
  // one when it reads back as written.
  if (start.year != year || start.month != m || start.day != d) return null;
  final end = day != null
      ? DateTime(year, m, d + 1)
      : month != null
      ? DateTime(year, m + 1)
      : DateTime(year + 1);
  return switch (match.group(1)) {
    '>' => (from: end, until: null),
    '>=' => (from: start, until: null),
    '<' => (from: null, until: start),
    '<=' => (from: null, until: end),
    _ => (from: start, until: end),
  };
}

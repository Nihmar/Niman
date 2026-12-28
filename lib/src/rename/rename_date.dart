/// The date written in a file's name.
library;

/// A date found in a name, and where.
typedef NameDate = ({DateTime date, int start, int end});

/// `2024-03-12`, `2024.3.12`, `2024_03_12`, `20240312`.
final RegExp _yearFirst = RegExp(
  r'(?<!\d)(\d{4})(?:([-._])(\d{1,2})\2(\d{1,2})|(\d{2})(\d{2}))(?!\d)',
);

/// `12-03-2024`, `12.3.2024`, `12_03_2024`.
final RegExp _yearLast = RegExp(
  r'(?<!\d)(\d{1,2})([-._])(\d{1,2})\2(\d{4})(?!\d)',
);

/// The first date in [name], or null. A date with the year last is read day
/// first, or month first where it can be nothing else (`03-25-2024`).
NameDate? dateInName(String name) {
  NameDate? first;
  void found(Match match, DateTime? date) {
    if (date == null) return;
    if (first != null && first!.start <= match.start) return;
    first = (date: date, start: match.start, end: match.end);
  }

  for (final m in _yearFirst.allMatches(name)) {
    found(m, _date(m[1]!, m[3] ?? m[5]!, m[4] ?? m[6]!));
  }
  for (final m in _yearLast.allMatches(name)) {
    found(m, _date(m[4]!, m[3]!, m[1]!) ?? _date(m[4]!, m[1]!, m[3]!));
  }
  return first;
}

/// The day, or null when the calendar has none: eight digits are often a
/// number and not a date.
DateTime? _date(String year, String month, String day) {
  final (y, m, d) = (int.parse(year), int.parse(month), int.parse(day));
  if (y < 1000 || m < 1 || m > 12 || d < 1) return null;
  final date = DateTime.utc(y, m, d);
  return date.month == m ? date : null;
}

/// How a date is written in a name.
enum RenameDateFormat {
  /// `2024-03-12`, which sorts as it reads.
  iso,

  /// `2024-03`.
  month,

  /// `12-03-2024`.
  dayFirst,

  /// Not at all: the date is taken out.
  none;

  /// [date] written so.
  String write(DateTime date) {
    final year = '${date.year}'.padLeft(4, '0');
    final month = '${date.month}'.padLeft(2, '0');
    final day = '${date.day}'.padLeft(2, '0');
    return switch (this) {
      iso => '$year-$month-$day',
      RenameDateFormat.month => '$year-$month',
      dayFirst => '$day-$month-$year',
      none => '',
    };
  }
}

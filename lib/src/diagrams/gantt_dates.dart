/// The dates of a Gantt chart (#530): reading them in the chart's
/// `dateFormat`, writing them in its `axisFormat`, and the durations
/// between.
///
/// Mermaid takes a dayjs format to read a date (`YYYY-MM-DD`) and a d3
/// strftime one to write the axis (`%d/%m`); both are kept to the tokens a
/// note uses. Every date is UTC, so no daylight-saving hour stretches a
/// day.
library;

/// The dayjs tokens a `dateFormat` is read with, longest first.
const List<String> _readTokens = [
  'YYYY',
  'YY',
  'MM',
  'M',
  'DD',
  'D',
  'HH',
  'H',
  'mm',
  'm',
  'ss',
  's',
  'X',
  'x',
];

/// The `dateFormat` of a chart that names none.
const String ganttDefaultFormat = 'YYYY-MM-DD';

/// The month names the axis writes with `%b` and `%B`.
const List<String> _months = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

/// The day names the axis writes with `%a` and `%A`, Monday first.
const List<String> _days = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

/// The first instant a chart holds: the year 0000, the first `YYYY` writes.
final DateTime ganttEarliest = DateTime.utc(0);

/// The first instant past what a chart holds: the end of the year 9999, the
/// last `YYYY` writes. Every date a chart reads, and every end a duration
/// gives, falls before it, so nothing the chart computes from them —
/// excluded days, ticks a step past the end — leaves `DateTime`'s range.
final DateTime ganttLatest = DateTime.utc(10000);

/// A `dateFormat` made into a reader of dates.
final class GanttDateFormat {
  /// Reads dates written in the dayjs [format].
  factory of(String format) {
    final tokens = <String>[];
    final pattern = StringBuffer('^');
    var i = 0;
    while (i < format.length) {
      final token = _readTokens.firstWhere(
        (t) => format.startsWith(t, i),
        orElse: () => '',
      );
      if (token.isEmpty) {
        pattern.write(RegExp.escape(format[i]));
        i++;
        continue;
      }
      tokens.add(token);
      pattern.write(switch (token) {
        'YYYY' => r'(\d{4})',
        'X' || 'x' => r'(\d+)',
        _ when token.length == 2 => r'(\d{2})',
        _ => r'(\d{1,2})',
      });
      i += token.length;
    }
    pattern.write(r'$');
    return GanttDateFormat._(format, RegExp(pattern.toString()), tokens);
  }

  new _(this.text, this._pattern, this._tokens);

  /// The format as written.
  final String text;

  final RegExp _pattern;
  final List<String> _tokens;

  /// [text] as a date, or null when it is not written in this format.
  DateTime? read(String text) {
    final match = _pattern.firstMatch(text.trim());
    if (match == null) return null;
    var year = 1970;
    var month = 1;
    var day = 1;
    var hour = 0;
    var minute = 0;
    var second = 0;
    for (var i = 0; i < _tokens.length; i++) {
      // A timestamp's digits may be more than an int holds.
      final value = int.tryParse(match.group(i + 1)!);
      if (value == null) return null;
      switch (_tokens[i]) {
        case 'YYYY':
          year = value;
        case 'YY':
          year = 2000 + value;
        case 'MM' || 'M':
          month = value;
        case 'DD' || 'D':
          day = value;
        case 'HH' || 'H':
          hour = value;
        case 'mm' || 'm':
          minute = value;
        case 'ss' || 's':
          second = value;
        case 'X' || 'x':
          // Compared before it is multiplied, which could wrap round.
          final perUnit = _tokens[i] == 'X' ? 1000 : 1;
          if (value >= ganttLatest.millisecondsSinceEpoch ~/ perUnit) {
            return null;
          }
          return DateTime.fromMillisecondsSinceEpoch(
            value * perUnit,
            isUtc: true,
          );
      }
    }
    if (month < 1 || month > 12 || day < 1 || day > 31) return null;
    if (hour > 23 || minute > 59 || second > 59) return null;
    final date = DateTime.utc(year, month, day, hour, minute, second);
    // 31 February rolls over into March: not a date.
    return date.month == month && date.day == day ? date : null;
  }

  /// [date] written in this format, which says no more of it than its tokens
  /// do: an hour is lost in `YYYY-MM-DD`.
  String write(DateTime date) {
    final out = StringBuffer();
    for (var i = 0; i < text.length;) {
      final token = _readTokens.firstWhere(
        (t) => text.startsWith(t, i),
        orElse: () => '',
      );
      out.write(switch (token) {
        '' => text[i],
        'YYYY' => date.year.toString().padLeft(4, '0'),
        'YY' => _two(date.year % 100),
        'MM' => _two(date.month),
        'M' => date.month,
        'DD' => _two(date.day),
        'D' => date.day,
        'HH' => _two(date.hour),
        'H' => date.hour,
        'mm' => _two(date.minute),
        'm' => date.minute,
        'ss' => _two(date.second),
        's' => date.second,
        'X' => date.millisecondsSinceEpoch ~/ 1000,
        _ => date.millisecondsSinceEpoch,
      });
      i += token.isEmpty ? 1 : token.length;
    }
    return out.toString();
  }
}

/// A duration as Mermaid writes one — `3d`, `2w`, `12h`, `30m`, `1.5d` —
/// or null when [text] is none.
Duration? ganttDuration(String text) {
  final match = RegExp(r'^(\d+(?:\.\d+)?)\s*(ms|s|m|h|d|w)$')
      .firstMatch(text.trim());
  if (match == null) return null;
  final amount = double.parse(match.group(1)!);
  final unit = switch (match.group(2)!) {
    'ms' => 1,
    's' => 1000,
    'm' => 60 * 1000,
    'h' => 60 * 60 * 1000,
    'd' => 24 * 60 * 60 * 1000,
    _ => 7 * 24 * 60 * 60 * 1000,
  };
  final milliseconds = amount * unit;
  // Longer than every chart — or than a double, at Infinity — it is the
  // whole span and a millisecond: too long, whatever it was, and with no
  // `round()` of a number an int cannot hold.
  final longest = ganttLatest.difference(ganttEarliest).inMilliseconds;
  return Duration(
    milliseconds: milliseconds > longest ? longest + 1 : milliseconds.round(),
  );
}

/// [date] written in the strftime [format] the axis uses.
String formatGanttDate(DateTime date, String format) {
  final out = StringBuffer();
  for (var i = 0; i < format.length; i++) {
    if (format[i] != '%' || i + 1 == format.length) {
      out.write(format[i]);
      continue;
    }
    i++;
    out.write(switch (format[i]) {
      'Y' => '${date.year}',
      'y' => _two(date.year % 100),
      'm' => _two(date.month),
      'd' => _two(date.day),
      'e' => '${date.day}',
      'H' => _two(date.hour),
      'I' => _two((date.hour + 11) % 12 + 1),
      'M' => _two(date.minute),
      'S' => _two(date.second),
      'p' => date.hour < 12 ? 'AM' : 'PM',
      'b' => _months[date.month - 1].substring(0, 3),
      'B' => _months[date.month - 1],
      'a' => _days[date.weekday - 1].substring(0, 3),
      'A' => _days[date.weekday - 1],
      'j' => _three(date.difference(DateTime.utc(date.year)).inDays + 1),
      '%' => '%',
      final other => '%$other',
    });
  }
  return out.toString();
}

String _two(int value) => value.toString().padLeft(2, '0');

String _three(int value) => value.toString().padLeft(3, '0');

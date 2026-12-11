/// Exporting `calendar.txt` as an `.ics` file (#1491): every event of the
/// file, or those of a range of days, as a `VEVENT`.
///
/// A time is written as the clock the line has it at — floating, with no
/// zone — except one written with a `Z`, which stays UTC. A `rec:` is an
/// `RRULE` (with its `until:` and `except:`), a clock `rem:` an alarm.
/// Goals (a week's, a month's, a year's) are not events and are left out.
///
/// Pure Dart, no I/O.
library;

import 'package:meta/meta.dart';
import 'package:niman/src/calendar/calendar_entry.dart';
import 'package:niman/src/calendar/calendar_event_draft.dart';
import 'package:niman/src/calendar/calendar_recurrence.dart';
import 'package:niman/src/calendar/parser.dart';
import 'package:niman/src/core/recurrence/recurrence_unit.dart';

/// What an export wrote.
@immutable
final class IcsExport {
  /// The file's [text], holding [events] events.
  const new(this.text, this.events, this.openEnded);

  /// The `.ics` file, with CRLF line ends.
  final String text;

  /// How many events.
  final int events;

  /// The repeating events whose rule `.ics` cannot say (every N business
  /// days), written once.
  final int openEnded;
}

/// The events of [entries] — the parsed lines of `calendar.txt` — from
/// [from] to [to], inclusive (null: from the first, to the last), as an
/// `.ics` file made at [now].
///
/// A repeating event is in a range when one of its days is.
IcsExport calendarToIcs(
  List<CalendarEntry> entries, {
  required DateTime now,
  DateTime? from,
  DateTime? to,
}) {
  final out = <String>[
    'BEGIN:VCALENDAR',
    'VERSION:2.0',
    'PRODID:-//Niman//calendar.txt//EN',
    'CALSCALE:GREGORIAN',
  ];
  var count = 0;
  var openEnded = 0;
  final seen = <String, int>{};
  for (final entry in entries) {
    final line = entry.line;
    final day = line.date;
    if (line.kind != CalendarLineKind.day || day == null) continue;
    for (final event in line.events) {
      if (event.isEmpty) continue;
      final recurrence = event.recurrence;
      if (!_inRange(day, recurrence, from, to)) continue;
      final lines = _vevent(event, day, recurrence, now, seen);
      if (lines == null) continue;
      out.addAll(lines.lines);
      count++;
      if (lines.openEnded) openEnded++;
    }
  }
  out.add('END:VCALENDAR');
  return IcsExport('${out.map(_fold).join('\r\n')}\r\n', count, openEnded);
}

bool _inRange(
  DateTime day,
  CalendarRecurrence? recurrence,
  DateTime? from,
  DateTime? to,
) {
  if (from == null && to == null) return true;
  final low = from ?? DateTime(1900);
  final high = to ?? DateTime(9999);
  if (recurrence == null) return !day.isBefore(low) && !day.isAfter(high);
  return recurrence
      .occurrences(anchor: day, from: low.isBefore(day) ? day : low, to: high)
      .isNotEmpty;
}

({List<String> lines, bool openEnded})? _vevent(
  CalendarEvent event,
  DateTime day,
  CalendarRecurrence? recurrence,
  DateTime now,
  Map<String, int> seen,
) {
  final draft = calendarDraftOf(event);
  final time = event.time;
  final start = time?.first;
  final end = time?.isRange == true ? time!.end : null;
  final text = draft.text;
  if (text.isEmpty && start == null) return null;
  final key = '${_date(day)}|${event.raw.trim()}';
  final n = seen[key] = (seen[key] ?? 0) + 1;
  final uid = 'niman-${_hash(key)}-$n@niman';
  final utc = start?.utc ?? false;
  final lines = <String>[
    'BEGIN:VEVENT',
    'UID:$uid',
    'DTSTAMP:${_stamp(now.toUtc(), utc: true)}',
  ];
  var openEnded = false;
  if (start == null) {
    lines
      ..add('DTSTART;VALUE=DATE:${_date(day)}')
      ..add(
        'DTEND;VALUE=DATE:${_date(DateTime(day.year, day.month, day.day + 1))}',
      );
  } else {
    lines.add('DTSTART:${_clock(day, start.minutes, utc: utc)}');
    if (end != null) {
      final next = end.minutes < start.minutes
          ? DateTime(day.year, day.month, day.day + 1)
          : day;
      lines.add('DTEND:${_clock(next, end.minutes, utc: end.utc)}');
    }
  }
  if (text.isNotEmpty) lines.add('SUMMARY:${_escape(text)}');
  if (recurrence != null) {
    final rule = _rrule(recurrence, day, start != null, utc);
    if (rule == null) {
      openEnded = true;
    } else {
      lines.add(rule);
      final except = recurrence.bounds.except.toList()..sort();
      if (except.isNotEmpty) {
        lines.add(
          start == null
              ? 'EXDATE;VALUE=DATE:${except.map(_date).join(',')}'
              : 'EXDATE:${_clocks(except, start.minutes, utc: utc)}',
        );
      }
    }
  }
  final reminder = draft.reminderMinutes;
  if (start != null && reminder != null && reminder < start.minutes) {
    lines.addAll([
      'BEGIN:VALARM',
      'ACTION:DISPLAY',
      'DESCRIPTION:${_escape(text.isEmpty ? 'Reminder' : text)}',
      'TRIGGER:-PT${start.minutes - reminder}M',
      'END:VALARM',
    ]);
  }
  lines.add('END:VEVENT');
  return (lines: lines, openEnded: openEnded);
}

/// The `RRULE` of [recurrence], or null for a rule `.ics` has no word for.
String? _rrule(
  CalendarRecurrence recurrence,
  DateTime day,
  bool timed,
  bool utc,
) {
  final rule = recurrence.rule;
  final parts = <String>[];
  switch (rule.unit) {
    case RecurrenceUnit.day:
      parts.add('FREQ=DAILY');
    case RecurrenceUnit.week:
      parts.add('FREQ=WEEKLY');
      if (rule.weekdays.isNotEmpty) {
        parts.add('BYDAY=${rule.weekdays.map(_weekday).join(',')}');
      }
    case RecurrenceUnit.month:
      parts.add('FREQ=MONTHLY');
      final nth = rule.nthWeekday;
      if (nth != null) parts.add('BYDAY=${nth.nth}${_weekday(nth.weekday)}');
    case RecurrenceUnit.year:
      parts.add('FREQ=YEARLY');
    case RecurrenceUnit.businessDay:
      if (rule.interval != 1) return null;
      parts
        ..add('FREQ=WEEKLY')
        ..add('BYDAY=MO,TU,WE,TH,FR');
  }
  if (rule.interval > 1 && rule.unit != RecurrenceUnit.businessDay) {
    parts.add('INTERVAL=${rule.interval}');
  }
  final until = recurrence.bounds.until;
  if (until != null) {
    // A date-time start takes a date-time end.
    parts.add(
      'UNTIL=${timed ? _clock(until, 23 * 60 + 59, utc: utc) : _date(until)}',
    );
  }
  return 'RRULE:${parts.join(';')}';
}

String _weekday(int weekday) =>
    const ['MO', 'TU', 'WE', 'TH', 'FR', 'SA', 'SU'][weekday - 1];

String _two(int n) => n.toString().padLeft(2, '0');

String _date(DateTime day) =>
    '${day.year.toString().padLeft(4, '0')}${_two(day.month)}${_two(day.day)}';

String _clock(DateTime day, int minutes, {required bool utc}) =>
    '${_date(day)}T${_two(minutes ~/ 60)}${_two(minutes % 60)}00'
    '${utc ? 'Z' : ''}';

String _clocks(List<DateTime> days, int minutes, {required bool utc}) =>
    [for (final day in days) _clock(day, minutes, utc: utc)].join(',');

String _stamp(DateTime at, {required bool utc}) =>
    '${_date(at)}T${_two(at.hour)}${_two(at.minute)}${_two(at.second)}'
    '${utc ? 'Z' : ''}';

String _escape(String text) => text
    .replaceAll(r'\', r'\\')
    .replaceAll(';', r'\;')
    .replaceAll(',', r'\,')
    .replaceAll('\n', r'\n');

/// A short stable name for [text]: FNV-1a, in hex.
String _hash(String text) {
  var hash = 0x811c9dc5;
  for (final unit in text.codeUnits) {
    hash = ((hash ^ unit) * 0x01000193) & 0xffffffff;
  }
  return hash.toRadixString(16).padLeft(8, '0');
}

/// [line] folded at 75 octets of UTF-8, a continuation starting with a
/// space, as RFC 5545 wants.
String _fold(String line) {
  final out = StringBuffer();
  var octets = 0;
  var limit = 75;
  for (final rune in line.runes) {
    final size = rune < 0x80
        ? 1
        : rune < 0x800
        ? 2
        : rune < 0x10000
        ? 3
        : 4;
    if (octets + size > limit) {
      out.write('\r\n ');
      octets = 0;
      limit = 74;
    }
    out.writeCharCode(rune);
    octets += size;
  }
  return out.toString();
}

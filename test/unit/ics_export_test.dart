// A calendar line reads better in two strings than past 80 columns.
// ignore_for_file: no_adjacent_strings_in_list
// Exporting calendar.txt as .ics (#1491).
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/calendar/calendar_file.dart';
import 'package:niman/src/calendar/calendar_store.dart';
import 'package:niman/src/calendar/ics_export.dart';
import 'package:niman/src/calendar/ics_import.dart';
import 'package:niman/src/calendar/ics_parse.dart';

final DateTime now = DateTime.utc(2026, 5, 1, 12);

IcsExport export(List<String> lines, {DateTime? from, DateTime? to}) =>
    calendarToIcs(
      calendarSnapshotOf(calendarFileOf(lines)).entries,
      now: now,
      from: from,
      to: to,
    );

List<String> unfolded(String text) =>
    text.replaceAll('\r\n ', '').trimRight().split('\r\n');

void main() {
  test('a timed event, an all-day one, a goal that is not an event', () {
    final made = export([
      '2026 The year of the move +home',
      '2026-05-12 w20 Tue  9-10:30 Standup +work. Holiday.',
    ]);
    final lines = unfolded(made.text);
    expect(made.events, 2);
    expect(lines.first, 'BEGIN:VCALENDAR');
    expect(lines.last, 'END:VCALENDAR');
    expect(lines, contains('DTSTART:20260512T090000'));
    expect(lines, contains('DTEND:20260512T103000'));
    expect(lines, contains('SUMMARY:Standup +work'));
    expect(lines, contains('DTSTART;VALUE=DATE:20260512'));
    expect(lines, contains('DTEND;VALUE=DATE:20260513'));
    expect(lines.where((l) => l.startsWith('UID:')).toSet().length, 2);
  });

  test('every line ends CRLF and none is longer than 75 octets', () {
    final made = export([
      '2026-05-12 w20 Tue  9 ${'A long title with ünïcode ' * 8}.',
    ]);
    expect(made.text.endsWith('\r\n'), isTrue);
    expect(made.text.replaceAll('\r\n', '').contains('\n'), isFalse);
    for (final line in made.text.split('\r\n')) {
      expect(utf8.encode(line).length, lessThanOrEqualTo(75));
    }
    expect(
      unfolded(made.text).any((l) => l.startsWith('SUMMARY:A long')),
      isTrue,
    );
  });

  test('a rec: is an RRULE with its end, its skips and its alarm', () {
    final made = export([
      '2026-05-12 w20 Tue  9 Gym rec:1w;tu,th until:2026-06-30 '
          'except:2026-05-14 rem:08:45.',
      '2026-05-13 w20 Wed  Board rec:1m;2tu.',
    ]);
    final lines = unfolded(made.text);
    expect(
      lines,
      contains('RRULE:FREQ=WEEKLY;BYDAY=TU,TH;UNTIL=20260630T235900'),
    );
    expect(lines, contains('EXDATE:20260514T090000'));
    expect(lines, contains('TRIGGER:-PT15M'));
    expect(lines, contains('RRULE:FREQ=MONTHLY;BYDAY=2TU'));
    expect(lines.where((l) => l.contains('rec:')), isEmpty);
  });

  test('a range keeps the days in it and the series that reach it', () {
    final lines = [
      '2026-05-01 w18 Fri  Early.',
      '2026-05-12 w20 Tue  Inside.',
      '2026-04-07 w15 Tue  Series rec:1w.',
      '2026-06-30 w27 Tue  Late.',
    ];
    final made = export(
      lines,
      from: DateTime(2026, 5, 10),
      to: DateTime(2026, 5, 20),
    );
    final text = unfolded(made.text).join('\n');
    expect(text, contains('SUMMARY:Inside'));
    expect(text, contains('SUMMARY:Series'));
    expect(text, isNot(contains('SUMMARY:Early')));
    expect(text, isNot(contains('SUMMARY:Late')));
    expect(made.events, 2);
  });

  test('a rule .ics has no word for is written once and counted', () {
    final made = export(['2026-05-12 w20 Tue  Pay rec:2b.']);
    expect(made.openEnded, 1);
    expect(made.text, isNot(contains('RRULE')));
  });

  test('what is exported imports back as events the file already has', () {
    final file = calendarFileOf([
      '2026-05-12 w20 Tue  9-10:30 Standup +work rec:1w;tu,th until:2026-06-30 '
          'except:2026-05-14 rem:08:45. Dentist.',
      '2026-05-20 w21 Wed  Trip.',
    ]);
    final made = calendarToIcs(calendarSnapshotOf(file).entries, now: now);
    final plan = planIcsImport(made.text, today: DateTime(2026, 5));
    final (next, report) = applyIcsImport(file, plan);
    expect(report.imported, 0);
    expect(report.duplicates, 3);
    expect(
      utf8.decode(encodeCalendarFile(next)),
      utf8.decode(encodeCalendarFile(file)),
    );
    expect(parseIcs(made.text).events.length, 3);
  });
}

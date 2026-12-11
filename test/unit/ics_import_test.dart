// An .ics reads as a script, a property to a string: adjacent ones join.
// ignore_for_file: no_adjacent_strings_in_list
// Importing an .ics file into calendar.txt (#1491): events, the rules that
// map to rec:, the ones that are expanded, and a file that stays as it was.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/calendar/calendar_file.dart';
import 'package:niman/src/calendar/calendar_store.dart';
import 'package:niman/src/calendar/ics_import.dart';

final DateTime today = DateTime(2026, 5);

String ics(List<String> events) => [
  'BEGIN:VCALENDAR',
  'VERSION:2.0',
  for (final event in events) ...['BEGIN:VEVENT', event, 'END:VEVENT'],
  'END:VCALENDAR',
].join('\r\n');

/// The file after importing [text] into [lines], and the report.
(List<String>, IcsImportReport) run(
  String text, [
  List<String> lines = const [],
]) {
  final file = calendarFileOf(lines);
  final (next, report) = applyIcsImport(
    file,
    planIcsImport(text, today: today),
  );
  final out = utf8.decode(encodeCalendarFile(next));
  return (out.isEmpty ? <String>[] : out.trimRight().split('\n'), report);
}

void main() {
  test('a timed event becomes a line of its day', () {
    final (lines, report) = run(
      ics([
        'UID:a\nDTSTART:20260512T090000\nDTEND:20260512T100000\n'
            'SUMMARY:Standup',
      ]),
    );
    expect(report.imported, 1);
    expect(lines.single, endsWith('9-10 Standup.'));
    expect(lines.single, startsWith('2026-05-12'));
  });

  test('an all-day event has no time; a multi-day one is a line a day', () {
    final (lines, report) = run(
      ics([
        'UID:a\nDTSTART;VALUE=DATE:20260512\nSUMMARY:Holiday',
        'UID:b\nDTSTART;VALUE=DATE:20260520\nDTEND;VALUE=DATE:20260523\n'
            'SUMMARY:Trip',
      ]),
    );
    expect(report.imported, 4);
    expect(lines.where((l) => l.contains('Trip')).length, 3);
    expect(lines.first, endsWith('Holiday.'));
  });

  test("a UTC time is written on the device's clock", () {
    final utc = DateTime.utc(2026, 5, 12, 7, 30);
    final local = utc.toLocal();
    final (lines, _) = run(
      ics(['UID:a\nDTSTART:20260512T073000Z\nSUMMARY:Call']),
    );
    final day =
        '${local.year}-${local.month.toString().padLeft(2, '0')}'
        '-${local.day.toString().padLeft(2, '0')}';
    expect(lines.single, startsWith(day));
    final clock = local.minute == 0
        ? '${local.hour}'
        : '${local.hour}:${local.minute.toString().padLeft(2, '0')}';
    expect(lines.single, contains(' $clock Call.'));
  });

  test('folded lines, escapes and a title full of dots stay one event', () {
    final (lines, report) = run(
      'BEGIN:VCALENDAR\r\nBEGIN:VEVENT\r\nUID:a\r\n'
      'DTSTART;VALUE=DATE:20260512\r\n'
      'SUMMARY:Dr. Smith\\, the long\r\n  dentist\\; visit\r\n'
      'DESCRIPTION:ignored\r\nEND:VEVENT\r\nEND:VCALENDAR\r\n',
    );
    expect(report.imported, 1);
    expect(lines.single, endsWith('Dr Smith, the long dentist, visit.'));
  });

  test('an alarm before the start is a rem:', () {
    final (lines, _) = run(
      ics([
        'UID:a\nDTSTART:20260512T090000\nSUMMARY:Standup\n'
            'BEGIN:VALARM\nTRIGGER:-PT15M\nACTION:DISPLAY\nEND:VALARM',
      ]),
    );
    expect(lines.single, contains('Standup rem:08:45.'));
  });

  group('rules', () {
    test('a weekly rule on weekdays is a rec:, with its end and skips', () {
      final (lines, report) = run(
        ics([
          'UID:a\nDTSTART:20260512T090000\nSUMMARY:Gym\n'
              'RRULE:FREQ=WEEKLY;BYDAY=TU,TH;UNTIL=20260630T000000Z\n'
              'EXDATE:20260514T090000',
        ]),
      );
      expect(report.recurring, 1);
      expect(report.expandedEvents, 0);
      expect(lines.single, contains('Gym rec:1w;tu,th until:2026-06-'));
      expect(lines.single, contains('except:2026-05-14'));
    });

    test('every second Tuesday of the month, and a plain monthly rule', () {
      final (lines, report) = run(
        ics([
          'UID:a\nDTSTART;VALUE=DATE:20260512\nSUMMARY:Board\n'
              'RRULE:FREQ=MONTHLY;BYDAY=2TU',
          'UID:b\nDTSTART;VALUE=DATE:20260512\nSUMMARY:Rent\n'
              'RRULE:FREQ=MONTHLY;INTERVAL=2',
          'UID:c\nDTSTART;VALUE=DATE:20260512\nSUMMARY:Cake\n'
              'RRULE:FREQ=YEARLY',
          'UID:d\nDTSTART;VALUE=DATE:20260512\nSUMMARY:Water\n'
              'RRULE:FREQ=DAILY;INTERVAL=3',
        ]),
      );
      expect(report.recurring, 4);
      final all = lines.join('\n');
      expect(all, contains('Board rec:1m;2tu'));
      expect(all, contains('Rent rec:2m'));
      expect(all, contains('Cake rec:1y'));
      expect(all, contains('Water rec:3d'));
    });

    test('a count becomes the day of the last occurrence', () {
      final (lines, _) = run(
        ics([
          'UID:a\nDTSTART;VALUE=DATE:20260512\nSUMMARY:Course\n'
              'RRULE:FREQ=WEEKLY;COUNT=4',
        ]),
      );
      // 12, 19, 26 May and 2 June.
      expect(lines.single, contains('Course rec:1w until:2026-06-02'));
    });

    test('a rule rec: cannot say is written day by day, and counted', () {
      final (lines, report) = run(
        ics([
          'UID:a\nDTSTART;VALUE=DATE:20260512\nSUMMARY:Pay\n'
              'RRULE:FREQ=MONTHLY;BYMONTHDAY=1,15;COUNT=6',
        ]),
      );
      expect(report.expandedEvents, 1);
      expect(report.expandedLines, 6);
      expect(report.recurring, 0);
      // 12 May is the first; then 15 May, 1 and 15 June, 1 and 15 July.
      expect(lines.where((l) => l.contains('Pay.')).length, 6);
      expect(lines.any((l) => l.startsWith('2026-06-01')), isTrue);
      expect(lines.any((l) => l.startsWith('2026-07-15')), isTrue);
    });

    test('a monthly rule on the 31st is expanded: short months skip it', () {
      final (lines, report) = run(
        ics([
          'UID:a\nDTSTART;VALUE=DATE:20260131\nSUMMARY:Close\n'
              'RRULE:FREQ=MONTHLY;COUNT=4',
        ]),
      );
      expect(report.expandedEvents, 1);
      // 31 Jan, 31 Mar, 31 May, 31 Jul.
      expect(lines.length, 4);
      expect(lines.any((l) => l.startsWith('2026-02')), isFalse);
    });

    test('a rule that cannot be read is kept on its first day', () {
      final (lines, report) = run(
        ics([
          'UID:a\nDTSTART;VALUE=DATE:20260512\nSUMMARY:Odd\n'
              'RRULE:FREQ=MONTHLY;BYDAY=MO,TU;BYSETPOS=-1',
        ]),
      );
      expect(report.unsupported, 1);
      expect(lines.length, 1);
    });

    test('a changed occurrence takes its day out of the series', () {
      final (lines, report) = run(
        ics([
          'UID:s\nDTSTART:20260512T090000\nSUMMARY:Sync\nRRULE:FREQ=WEEKLY',
          'UID:s\nRECURRENCE-ID:20260519T090000\nDTSTART:20260519T140000\n'
              'SUMMARY:Sync moved',
        ]),
      );
      expect(report.imported, 2);
      expect(
        lines.any((l) => l.contains('Sync rec:1w except:2026-05-19')),
        isTrue,
      );
      expect(lines.any((l) => l.contains('14 Sync moved.')), isTrue);
    });
  });

  group('the file', () {
    const existing = [
      '2026-05-04 w19 Mon  Reading week.',
      '2026-05-12 w20 Tue  8 Dentist.',
      '2026-06-01 w23 Mon  Deadline.',
    ];

    test('lines nobody touched keep their bytes, in order', () {
      final (lines, report) = run(
        ics([
          'UID:a\nDTSTART;VALUE=DATE:20260520\nSUMMARY:Trip',
          'UID:b\nDTSTART:20260512T090000\nSUMMARY:Standup',
        ]),
        existing,
      );
      expect(report.imported, 2);
      expect(lines, contains(existing[0]));
      expect(lines, contains(existing[2]));
      // The day that had a line gets its event in time order.
      expect(
        lines.firstWhere((l) => l.startsWith('2026-05-12')),
        '2026-05-12 w20 Tue  8 Dentist. 9 Standup.',
      );
      // And a new day goes where the dates put it.
      final dates = [for (final l in lines) l.substring(0, 10)];
      expect(dates, [...dates]..sort());
    });

    test('importing twice adds nothing the second time', () {
      final text = ics([
        'UID:a\nDTSTART:20260512T090000\nSUMMARY:Standup\nRRULE:FREQ=WEEKLY',
        'UID:b\nDTSTART;VALUE=DATE:20260520\nSUMMARY:Trip',
      ]);
      final file = calendarFileOf(existing);
      final (once, first) = applyIcsImport(
        file,
        planIcsImport(text, today: today),
      );
      final (twice, second) = applyIcsImport(
        once,
        planIcsImport(text, today: today),
      );
      expect(first.imported, 2);
      expect(second.imported, 0);
      expect(second.duplicates, 2);
      expect(
        utf8.decode(encodeCalendarFile(twice)),
        utf8.decode(encodeCalendarFile(once)),
      );
    });

    test('events with no start or no words are left out and counted', () {
      final (lines, report) = run(
        ics([
          'UID:a\nSUMMARY:No start',
          'UID:b\nDTSTART;VALUE=DATE:20260512',
          'UID:c\nDTSTART;VALUE=DATE:20260513\nSUMMARY:Fine',
        ]),
      );
      expect(report.imported, 1);
      expect(report.skipped, 2);
      expect(lines.single, endsWith('Fine.'));
    });
  });
}

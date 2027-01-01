// #730 phase 1: the calendar store — reading `calendar.txt` off the UI
// isolate, the snapshot's own lookups (a day's events in time order, the
// goals that apply, the days with events) and the probe the controller
// skips reloads by.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/calendar/calendar_occurrence_edits.dart';
import 'package:niman/src/calendar/calendar_store.dart';
import 'package:niman/src/calendar/calendar_writer.dart';
import 'package:path/path.dart' as p;

void main() {
  late Directory root;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('niman_calendar_');
  });

  tearDown(() async {
    if (root.existsSync()) await root.delete(recursive: true);
  });

  void write(String content, {bool bom = false}) {
    File(p.join(root.path, calendarFileName))
        .writeAsStringSync('${bom ? '\uFEFF' : ''}$content');
  }

  Future<CalendarStore> store() async => CalendarStore(root: root.path);

  test('a missing file reads as empty and does not exist', () async {
    final snapshot = await (await store()).load();
    expect(snapshot.exists, isFalse);
    expect(snapshot.entries, isEmpty);
    expect(snapshot.isEmpty, isTrue);
    expect(snapshot.daysWithEvents, isEmpty);
  });

  test('the file is parsed line by line, indexes included', () async {
    write(
      '2026  The year of the move +home\n'
      '2026-10  Finish the thesis draft\n'
      '2026-10-12 w42  Writing week\n'
      '2026-10-12 w42 Mon  9-12 thesis chapter 3 +thesis @library.\n',
    );
    final snapshot = await (await store()).load();
    expect(snapshot.entries, hasLength(4));
    expect(snapshot.entries[1].lineIndex, 1);
    expect(snapshot.entries[1].line.kind.name, 'monthGoal');
    expect(snapshot.exists, isTrue);
    expect(snapshot.validUtf8, isTrue);
  });

  test("a day's events come in time order, untimed ones last", () async {
    write(
      '2026-10-12 w42 Mon  13:30-14 call. lunch with Marta. 9-12 library.\n',
    );
    final snapshot = await (await store()).load();
    final events = snapshot.eventsFor(DateTime(2026, 10, 12));
    expect(events.map((e) => e.event.raw), [
      '9-12 library',
      '13:30-14 call',
      'lunch with Marta',
    ]);
    expect(events.first.lineIndex, 0);
    expect(events.first.event.projects, isEmpty);
    expect(events.last.untimed, isTrue);
  });

  test('two lines for one day: every event is shown', () async {
    write(
      '2026-10-12 w42 Mon  9-12 a.\n'
      '2026-10-12 w42 Mon  18-19 b.\n',
    );
    final snapshot = await (await store()).load();
    expect(snapshot.eventsFor(DateTime(2026, 10, 12)), hasLength(2));
  });

  test("another day's events are not shown", () async {
    write('2026-10-12 w42 Mon  9-12 a.\n');
    final snapshot = await (await store()).load();
    expect(snapshot.eventsFor(DateTime(2026, 10, 13)), isEmpty);
  });

  test('the goals that apply to a day, week then month then year', () async {
    write(
      '2026  The year of the move\n'
      '2026-10  Finish the thesis draft\n'
      '2026-10-12 w42  Writing week\n',
    );
    final snapshot = await (await store()).load();
    final goals = snapshot.goalsFor(DateTime(2026, 10, 14));
    expect(goals.map((g) => g.line.goalText), [
      'Writing week',
      'Finish the thesis draft',
      'The year of the move',
    ]);
    expect(goals.first.lineIndex, 2);
  });

  test("the days with events: the calendar's second dot", () async {
    write(
      '2026-10-12 w42 Mon  9-12 a.\n'
      '2026-10-13 w42 Tue\n'
      '2026-10-14 w42 Wed  9-12 b. 10-11 c.\n',
    );
    final snapshot = await (await store()).load();
    expect(snapshot.daysWithEvents, {
      DateTime(2026, 10, 12),
      DateTime(2026, 10, 14),
    });
    expect(snapshot.hasEventsOn(DateTime(2026, 10, 13)), isFalse);
    expect(snapshot.hasEventsOn(DateTime(2026, 10, 14)), isTrue);
  });

  test('a localized weekday head reads as a day', () async {
    // The parser is given every language the app ships, so a file written
    // in one of them reads its own day heads (#730).
    write('2026-10-05 w41 lun  9-12 biblioteca.\n');
    final snapshot = await (await store()).load();
    expect(snapshot.entries.single.line.kind.name, 'day');
    expect(snapshot.eventsFor(DateTime(2026, 10, 5)), hasLength(1));
  });

  test('a byte-order mark is kept and not a line', () async {
    write('2026-10-05 w41 Mon  9-12 a.\n', bom: true);
    final snapshot = await (await store()).load();
    expect(snapshot.bom, isTrue);
    expect(snapshot.entries, hasLength(1));
  });

  test('a file that is not UTF-8 is loaded, and marked', () async {
    File(p.join(root.path, calendarFileName)).writeAsBytesSync([
      ...'2026-10-05 w41 Mon  9-12 a.\n'.codeUnits,
      0xFF,
      0xFE,
    ]);
    final snapshot = await (await store()).load();
    expect(snapshot.validUtf8, isFalse);
    expect(snapshot.entries.first.line.kind.name, 'day');
  });

  test('the probe follows the file: missing, written, written again', () async {
    final at = await store();
    final missing = await at.probe();
    expect(missing.exists, isFalse);
    expect(missing.size, -1);

    write('2026-10-05 w41 Mon  9-12 a.\n');
    final first = await at.probe();
    expect(first.exists, isTrue);
    expect(first.size, greaterThan(0));
    expect(first.modified, isNotNull);

    write('2026-10-05 w41 Mon  9-12 a.\n2026-10-06 w41 Tue\n');
    final second = await at.probe();
    expect(second == first, isFalse, reason: 'the file moved');
  });

  test(
    'the same file probes equal, so a quiet revision reads nothing',
    () async {
      write('2026-10-05 w41 Mon  9-12 a.\n');
      final at = await store();
      expect(await at.probe(), await at.probe());
    },
  );

  group('the writes (#730 phase 3)', () {
    String onDisk() =>
        File(p.join(root.path, calendarFileName)).readAsStringSync();

    test('an add writes the file, making it when it is missing', () async {
      final at = await store();
      final snapshot = await at.addEvent(
        DateTime(2026, 10, 12),
        const CalendarEventDraft(
          text: 'thesis chapter 3 +thesis',
          startMinutes: 9 * 60,
          endMinutes: 12 * 60,
          reminderMinutes: 8 * 60 + 45,
        ),
      );
      expect(
        onDisk(),
        '2026-10-12 w42 Mon  9-12 thesis chapter 3 +thesis rem:08:45.\n',
      );
      expect(snapshot.entries.single.line.kind.name, 'day');
      expect(snapshot.exists, isTrue);
    });

    test(
      'the form is offered the tokens, not the tags its rows write',
      () async {
        write('2026-10-12 w42 Mon  9 run +gym @park rec:1w rem:08:30.\n');
        expect(calendarSnapshotTokens(await (await store()).load()), {
          '+gym',
          '@park',
        });
      },
    );

    test('an add joins the day that is already there', () async {
      write('2026-10-12 w42 Mon  9-12 thesis.\n');
      final at = await store();
      await at.addEvent(
        DateTime(2026, 10, 12),
        const CalendarEventDraft(text: 'lunch', startMinutes: 13 * 60),
      );
      expect(onDisk(), '2026-10-12 w42 Mon  9-12 thesis. 13 lunch.\n');
    });

    test('an edit rewrites only its own event', () async {
      write('2026-10-05 w41 Mon  9-12 a.\n2026-10-12 w42 Mon  9-12 thesis.\n');
      final at = await store();
      final snapshot = await at.load();
      final event = snapshot.eventsFor(DateTime(2026, 10, 12)).single;
      await at.updateEvent(
        CalendarEventRef(
          line: event.lineIndex,
          day: DateTime(2026, 10, 12),
          start: event.event.start,
        ),
        const CalendarEventDraft(
          text: 'thesis chapter 4',
          startMinutes: 9 * 60,
          endMinutes: 12 * 60,
        ),
      );
      expect(
        onDisk(),
        '2026-10-05 w41 Mon  9-12 a.\n'
        '2026-10-12 w42 Mon  9-12 thesis chapter 4.\n',
        reason: 'the first line came back byte for byte',
      );
    });

    test('a delete takes the event, and the file with it', () async {
      write('2026-10-12 w42 Mon  9-12 thesis. 13 lunch.\n');
      final at = await store();
      final event = (await at.load()).eventsFor(DateTime(2026, 10, 12)).first;
      final snapshot = await at.deleteEvent(
        CalendarEventRef(
          line: event.lineIndex,
          day: DateTime(2026, 10, 12),
          start: event.event.start,
        ),
      );
      expect(onDisk(), '2026-10-12 w42 Mon  13 lunch.\n');
      expect(snapshot.eventsFor(DateTime(2026, 10, 12)), hasLength(1));
    });

    test('a skip, an edit of one and an end write the rule line', () async {
      write('2026-10-05 w41 Mon  9 standup rec:1w.\n13 lunch\n');
      final at = await store();
      final rule = CalendarEventRef(
        line: 0,
        day: DateTime(2026, 10, 5),
        start: 20,
      );
      await at.skipOccurrence(rule, DateTime(2026, 10, 12));
      expect(
        onDisk(),
        '2026-10-05 w41 Mon  9 standup rec:1w except:2026-10-12.\n13 lunch\n',
      );

      final snapshot = await at.updateOccurrence(
        rule,
        DateTime(2026, 10, 19),
        const CalendarEventDraft(text: 'planning', startMinutes: 10 * 60),
        CalendarOccurrenceScope.thisOne,
      );
      expect(onDisk(), contains('2026-10-19 w43 Mon  10 planning.'));
      expect(
        snapshot.eventsFor(DateTime(2026, 10, 19)).single.repeats,
        isFalse,
      );

      await at.deleteOccurrence(
        rule,
        DateTime(2026, 10, 26),
        CalendarOccurrenceScope.thisAndFollowing,
      );
      expect(
        onDisk(),
        startsWith(
          '2026-10-05 w41 Mon  9 standup rec:1w except:2026-10-12,2026-10-19 '
          'until:2026-10-25.\n',
        ),
      );
    });

    test(
      'an occurrence the rule does not reach leaves the file alone',
      () async {
        write('2026-10-05 w41 Mon  9 standup rec:1w.\n');
        final before = onDisk();
        final at = await store();
        await at.skipOccurrence(
          CalendarEventRef(line: 0, day: DateTime(2026, 10, 5), start: 20),
          DateTime(2026, 10, 7),
        );
        expect(onDisk(), before);
      },
    );

    test('an event the file no longer holds is left alone', () async {
      write('2026-10-12 w42 Mon  9-12 thesis.\n');
      final before = onDisk();
      final at = await store();
      await at.deleteEvent(
        CalendarEventRef(line: 0, day: DateTime(2026, 10, 13), start: 20),
      );
      expect(onDisk(), before);
    });

    test('a file that is not UTF-8 is never written to', () async {
      File(
        p.join(root.path, calendarFileName),
      ).writeAsBytesSync([...'2026-10-05 w41 Mon  9-12 a.\n'.codeUnits, 0xFF]);
      final at = await store();
      final snapshot = await at.load();
      expect(snapshot.validUtf8, isFalse);
      expect(
        () => at.addEvent(
          DateTime(2026, 10, 12),
          const CalendarEventDraft(text: 'lunch', startMinutes: 13 * 60),
        ),
        throwsStateError,
      );
    });
  });
}

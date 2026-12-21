// What the journal's views share: the month, the day picked, the days with an
// entry and the latest entries' first words — read when the journal is on
// screen, and again when the library changes.
import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/ui/journal/journal_controller.dart';

void main() {
  final today = DateTime(2026, 5, 14);
  late List<DateTime> days;
  late int reads;
  late Map<DateTime, String> texts;
  late ValueNotifier<bool> shown;
  late JournalController journal;

  setUp(() {
    days = [DateTime(2026, 5), DateTime(2026, 5, 9), today];
    reads = 0;
    texts = {
      for (final day in days) day: '# ${day.day}\n\nWords of ${day.day}.',
    };
    shown = ValueNotifier(true);
    journal = JournalController(
      entryDays: () async {
        reads++;
        return days;
      },
      readEntry: (day) async => texts[day] ?? '',
      today: today,
      recent: 2,
      isShown: () => shown.value,
      shownChanges: shown,
    );
  });

  tearDown(() {
    journal.dispose();
    shown.dispose();
  });

  test('starts on the month of today, with today selected', () {
    expect(journal.month, DateTime(2026, 5));
    expect(journal.selected, today);
    expect(journal.loaded, isFalse);
    expect(journal.days, isEmpty);
  });

  test('a day, a month and today are picked', () {
    var told = 0;
    journal
      ..addListener(() => told++)
      ..select(DateTime(2026, 4, 30));
    expect(journal.selected, DateTime(2026, 4, 30));
    expect(journal.month, DateTime(2026, 5), reason: 'the month stays');
    journal.select(DateTime(2026, 4, 30), showMonth: true);
    expect(journal.month, DateTime(2026, 4));
    expect(told, 2);

    journal.select(DateTime(2026, 4, 30), showMonth: true);
    expect(told, 2, reason: 'the same day, the same month: nothing to say');

    journal.showMonth(DateTime(2026, 7, 20));
    expect(journal.month, DateTime(2026, 7));
    journal.toToday();
    expect(journal.selected, today);
    expect(journal.month, DateTime(2026, 5));
  });

  test(
    'reads the days with an entry, then the first words of the latest',
    () async {
      journal.refresh();
      await pumpEventQueue();

      expect(journal.loaded, isTrue);
      expect(journal.days, days);
      expect(journal.daySet, days.toSet());
      expect(journal.latest, [today, DateTime(2026, 5, 9)]);
      expect(journal.summaryOf(today), 'Words of 14.');
      expect(journal.summaryOf(DateTime(2026, 5)), isNull);
      expect(journal.version, 1);
    },
  );

  test('a library change reads again; the same revision does not', () async {
    journal.refresh();
    await pumpEventQueue();
    expect(reads, 1);

    journal.revision = 0;
    await pumpEventQueue();
    expect(reads, 1);

    days = [...days, DateTime(2026, 5, 13)];
    journal.revision = 1;
    await pumpEventQueue();
    expect(reads, 2);
    expect(journal.days, days);
    expect(journal.version, 2);
  });

  test('out of sight it reads nothing, and reads once shown', () async {
    shown.value = false;
    journal
      ..refresh()
      ..revision = 1;
    await pumpEventQueue();
    expect(reads, 0);
    expect(journal.loaded, isFalse);

    shown.value = true;
    await pumpEventQueue();
    expect(reads, 1);
    expect(journal.loaded, isTrue);

    shown
      ..value = false
      ..value = true;
    await pumpEventQueue();
    expect(reads, 1, reason: 'nothing changed while it was away');
  });

  test('nothing is told after it is let go', () async {
    final gate = Completer<List<DateTime>?>();
    final slow = JournalController(
      entryDays: () => gate.future,
      readEntry: (day) async => '',
      today: today,
    );
    var told = 0;
    slow
      ..addListener(() => told++)
      ..refresh()
      ..dispose();
    gate.complete(days);
    await pumpEventQueue();
    expect(told, 0);
  });

  test(
    'a reading overtaken by a later one is dropped, whenever it ends',
    () async {
      final answers = <Completer<List<DateTime>?>>[];
      final slow = JournalController(
        entryDays: () {
          final answer = Completer<List<DateTime>?>();
          answers.add(answer);
          return answer.future;
        },
        readEntry: (day) async => '',
        today: today,
      );
      addTearDown(slow.dispose);
      slow
        ..refresh()
        ..revision = 1;
      expect(answers, hasLength(2));

      final newer = [DateTime(2026, 5, 9), today];
      answers[1].complete(newer);
      await pumpEventQueue();
      answers[0].complete([DateTime(2026, 5)]);
      await pumpEventQueue();
      expect(slow.days, newer);
      expect(slow.version, 1);
    },
  );

  test('a reading that fails leaves the days as they were, loaded', () async {
    var fail = false;
    final failing = JournalController(
      entryDays: () async {
        if (fail) throw const FileSystemException('gone');
        return days;
      },
      readEntry: (day) async => '',
      today: today,
    );
    addTearDown(failing.dispose);
    failing.refresh();
    await pumpEventQueue();
    fail = true;
    failing.revision = 1;
    await pumpEventQueue();
    expect(failing.loaded, isTrue);
    expect(failing.days, days);
  });

  test('a library with none open is read as no entries', () async {
    journal.refresh();
    await pumpEventQueue();
    final none = JournalController(
      entryDays: () async => null,
      readEntry: (day) async => '',
      today: today,
    );
    addTearDown(none.dispose);
    none.refresh();
    await pumpEventQueue();
    expect(none.loaded, isTrue);
    expect(none.days, isEmpty);
  });
}

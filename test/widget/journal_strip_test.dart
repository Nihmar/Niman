// #7: the strip over a journal entry — its day, and the entries around it.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/ui/journal/journal_sources.dart';
import 'package:niman/src/ui/journal/journal_strip.dart';
import 'package:niman/src/ui/journal/journal_strip_tallies.dart';
import 'package:niman/src/ui/unsaved_notes.dart';

import '../fakes/detail_pane_harness.dart';

void main() {
  final today = DateTime(2026, 9, 23);

  Future<List<String>> pump(
    WidgetTester tester, {
    required DateTime day,
    List<DateTime> days = const [],
    JournalSources? sources,
  }) async {
    final calls = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: JournalStrip(
            day: day,
            today: today,
            entryDays: () async => days,
            onPrevious: () => calls.add('previous'),
            onNext: () => calls.add('next'),
            tallies: sources == null
                ? null
                : JournalStripTallies(
                    day: day,
                    sources: sources,
                    onPressed: () => calls.add('day'),
                  ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return calls;
  }

  testWidgets('the tasks of the day are counted at its right, and follow the '
      'list; a library without the calendar has no events', (tester) async {
    final list = ValueNotifier(const ['Call', 'Pay']);
    addTearDown(list.dispose);
    final calls = await pump(
      tester,
      day: today,
      sources: JournalSources(dueOn: (_) => list.value, tasksChanged: list),
    );
    final tasks = find.byKey(const Key('journal-strip-tasks'));
    expect(find.descendant(of: tasks, matching: find.text('2')), findsOne);
    expect(find.byKey(const Key('journal-strip-events')), findsNothing);
    final at = tester.getRect(tasks);

    list.value = const [];
    await tester.pump();
    expect(find.descendant(of: tasks, matching: find.text('0')), findsOne);
    expect(tester.getRect(tasks), at, reason: 'nothing moves at zero');
    await tester.tap(tasks);
    expect(calls, ['day']);
  });

  testWidgets('a narrow pane keeps the days and drops the counts', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(420, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pump(
      tester,
      day: today,
      sources: JournalSources(dueOn: (_) => const ['Call']),
    );
    expect(tester.takeException(), isNull);
    expect(find.byKey(const Key('journal-strip-tasks')), findsNothing);
    expect(find.byKey(const Key('journal-next')), findsOne);
  });

  for (final scale in [1.0, 1.6]) {
    testWidgets('fits any width a pane has, with text x$scale, and moves '
        'through the days still', (tester) async {
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      for (var width = 200.0; width <= 700; width += 20) {
        tester.view.physicalSize = Size(width, 700);
        final calls = await pump(
          tester,
          day: today,
          days: [DateTime(2026, 9, 21), today],
        );
        expect(tester.takeException(), isNull, reason: 'at $width');
        await tester.tap(find.byKey(const Key('journal-previous')));
        expect(calls, ['previous'], reason: 'at $width');
        expect(
          find.text('Mon 21'),
          (width - 12) / scale >= JournalStrip.sidesWidth
              ? findsOne
              : findsNothing,
          reason: 'at $width',
        );
      }
    });
  }

  testWidgets('today: its date, the badge, and nowhere further', (
    tester,
  ) async {
    final calls = await pump(
      tester,
      day: today,
      days: [DateTime(2026, 9, 21), today],
    );
    expect(find.text('Wednesday 23 September 2026'), findsOne);
    expect(find.byKey(const Key('journal-today-badge')), findsOne);
    expect(find.text('Mon 21'), findsOne, reason: 'the entry before');
    final next = tester.widget<TextButton>(
      find.byKey(const Key('journal-next')),
    );
    expect(next.onPressed, isNull);
    await tester.tap(find.byKey(const Key('journal-previous')));
    expect(calls, ['previous']);
  });

  testWidgets('a past day: the entries around it, skipping the gaps', (
    tester,
  ) async {
    final calls = await pump(
      tester,
      day: DateTime(2026, 9, 14),
      days: [DateTime(2026, 9), DateTime(2026, 9, 14), today],
    );
    expect(find.byKey(const Key('journal-today-badge')), findsNothing);
    expect(find.text('Tue 1'), findsOne);
    expect(find.text('Wed 23'), findsOne);
    await tester.tap(find.byKey(const Key('journal-next')));
    expect(calls, ['next']);
  });

  testWidgets('with nothing around, the days next to it', (tester) async {
    await pump(tester, day: DateTime(2026, 9, 14));
    expect(find.text('Sun 13'), findsOne);
    expect(find.text('Tue 15'), findsOne);
  });

  // #1217: Zen is the note and nothing else, the strip included.
  group('over a note in the detail pane', () {
    Future<void> open(WidgetTester tester, {required bool zen}) async {
      paneNotes['a.md'] = 'an entry';
      final tracker = UnsavedTracker();
      addTearDown(tracker.dispose);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: detailPane(
              'a.md',
              tracker: tracker,
              paths: const ['a.md'],
              zen: zen,
              header: (_) => JournalStrip(
                day: today,
                today: today,
                entryDays: () async => const [],
                onPrevious: () {},
                onNext: () {},
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('out of Zen the entry has its strip', (tester) async {
      await open(tester, zen: false);
      expect(find.byType(JournalStrip), findsOne);
    });

    testWidgets('in Zen it has none', (tester) async {
      await open(tester, zen: true);
      expect(find.byType(JournalStrip), findsNothing);
    });
  });
}

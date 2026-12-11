// #1486: the journal's streak, On this day and the weekly review.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/ui/journal/journal_browser.dart';

void main() {
  // A Thursday.
  final today = DateTime(2026, 9, 24);
  final entries = {
    DateTime(2025, 9, 24): 'A year ago I wrote this',
    DateTime(2026, 9, 21): 'Monday: the plan',
    DateTime(2026, 9, 22): 'Tuesday',
    DateTime(2026, 9, 23): 'Wednesday',
    DateTime(2026, 9, 24): 'Today',
  };

  Future<List<DateTime>> pump(
    WidgetTester tester, {
    List<String> Function(DateTime day)? doneOn,
  }) async {
    final opened = <DateTime>[];
    tester.view.physicalSize = const Size(420, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: JournalBrowser(
            today: today,
            entryDays: () async => entries.keys.toList()..sort(),
            readEntry: (day) async => entries[day] ?? '',
            onOpenDay: (day, {confirmed = false}) => opened.add(day),
            doneOn: doneOn,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return opened;
  }

  testWidgets('the streak counts the days in a row, today included', (
    tester,
  ) async {
    await pump(tester);
    expect(find.text('Streak in days: 4'), findsOne);
  });

  testWidgets('On this day lists the same date of an earlier year', (
    tester,
  ) async {
    final opened = await pump(tester);
    expect(find.byKey(const Key('journal-on-this-day-2025')), findsOne);
    expect(
      find.descendant(
        of: find.byKey(const Key('journal-on-this-day-2025')),
        matching: find.text('A year ago I wrote this'),
      ),
      findsOne,
    );
    await tester.tap(find.byKey(const Key('journal-on-this-day-2025')));
    expect(opened, [DateTime(2025, 9, 24)]);
  });

  testWidgets('the weekly review lists the week and moves by weeks', (
    tester,
  ) async {
    final opened = await pump(
      tester,
      doneOn: (day) => day == DateTime(2026, 9, 22) ? ['Ship the report'] : [],
    );
    await tester.tap(find.byKey(const Key('journal-weekly-review')));
    await tester.pumpAndSettle();
    // The week of the 24th starts on Sunday the 20th in English.
    expect(find.byKey(const Key('journal-week-day-9-21')), findsOne);
    expect(find.byKey(const Key('journal-week-day-9-22')), findsOne);
    final review = find.byType(Dialog);
    expect(
      find.descendant(of: review, matching: find.text('Monday: the plan')),
      findsOne,
    );
    expect(find.text('Ship the report'), findsOne);
    expect(find.byKey(const Key('journal-week-day-9-19')), findsNothing);

    await tester.tap(
      find.descendant(of: review, matching: find.text('Monday: the plan')),
    );
    await tester.pumpAndSettle();
    expect(opened.last, DateTime(2026, 9, 21));
  });

  testWidgets('a week with nothing says so', (tester) async {
    await pump(tester);
    await tester.tap(find.byKey(const Key('journal-weekly-review')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('journal-week-next')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('journal-week-empty')), findsOne);
  });
}

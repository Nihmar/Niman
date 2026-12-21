// The Journal destination stays cheap to come and go from: its body is
// mounted once and kept, a plain switch neither builds nor mounts it again,
// and while it is out of sight it reads and builds nothing — a change
// waits for the moment it is shown.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/app.dart';
import 'package:niman/src/library/library_state.dart';
import 'package:niman/src/ui/journal/journal_browser.dart';
import 'package:niman/src/ui/journal/journal_calendar.dart';
import 'package:niman/src/ui/strings.dart';

import '../fakes/fake_library_session.dart';
import '../fakes/shell_harness.dart';

void main() {
  group('the browser', () {
    final today = DateTime(2026, 5, 14);
    late ValueNotifier<bool> shown;
    late ValueNotifier<int> calendar;
    late ValueNotifier<int> revision;
    late int entryReads;
    late int monthReads;

    setUp(() {
      shown = ValueNotifier(true);
      calendar = ValueNotifier(0);
      revision = ValueNotifier(0);
      entryReads = 0;
      monthReads = 0;
    });

    tearDown(() {
      shown.dispose();
      calendar.dispose();
      revision.dispose();
    });

    Future<void> pump(WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ValueListenableBuilder<int>(
              valueListenable: revision,
              builder: (context, revision, _) => JournalBrowser(
                today: today,
                large: true,
                entryDays: () async {
                  entryReads++;
                  return [today];
                },
                readEntry: (day) async => '',
                onOpenDay: (day, {confirmed = false}) {},
                revision: revision,
                eventsOn: (day) => const [],
                eventDaysIn: (from, to) {
                  monthReads++;
                  return const {};
                },
                calendarChanged: calendar,
                isShown: () => shown.value,
                shownChanges: shown,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('reads the entries when it first shows', (tester) async {
      await pump(tester);
      expect(entryReads, 1);
    });

    testWidgets('what hangs on the entries shows once they are read', (
      tester,
    ) async {
      final days = Completer<List<DateTime>?>();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: JournalBrowser(
              today: today,
              large: true,
              entryDays: () => days.future,
              readEntry: (day) async => '',
              onOpenDay: (day, {confirmed = false}) {},
            ),
          ),
        ),
      );
      final calendar = tester.getRect(find.byType(JournalCalendar));
      expect(
        find.byKey(const Key('journal-day-card')),
        findsNothing,
        reason: 'it would say the day has no entry, then change',
      );

      days.complete([today]);
      await tester.pump();
      final card = tester.getRect(find.byKey(const Key('journal-day-card')));
      expect(find.text(AppStrings.journalNoEntry), findsNothing);
      await tester.pumpAndSettle();
      expect(tester.getRect(find.byType(JournalCalendar)), calendar);
      expect(
        tester.getRect(find.byKey(const Key('journal-day-card'))),
        card,
        reason: 'nothing on screen moves',
      );
    });

    testWidgets('entries that cannot be read leave the rest usable', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: JournalBrowser(
              today: today,
              large: true,
              entryDays: () async => null,
              readEntry: (day) async => '',
              onOpenDay: (day, {confirmed = false}) {},
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.byKey(const Key('journal-day-card')), findsOne);
    });

    testWidgets('a change of the calendar waits for the journal to be shown', (
      tester,
    ) async {
      await pump(tester);
      final built = monthReads;

      shown.value = false;
      calendar.value++;
      await tester.pump();
      expect(monthReads, built, reason: 'nothing is built out of sight');

      shown.value = true;
      await tester.pump();
      expect(monthReads, built + 1, reason: 'it catches up, once');

      shown.value = false;
      await tester.pump();
      shown.value = true;
      await tester.pump();
      expect(monthReads, built + 1, reason: 'a switch with no change is free');

      calendar.value++;
      await tester.pump();
      expect(monthReads, built + 2, reason: 'shown, it follows at once');
    });

    testWidgets('a change of the entries is read once it is shown', (
      tester,
    ) async {
      await pump(tester);
      shown.value = false;
      revision.value++;
      await tester.pumpAndSettle();
      expect(entryReads, 1, reason: 'nothing is read out of sight');

      shown.value = true;
      await tester.pumpAndSettle();
      expect(entryReads, 2);

      shown.value = false;
      await tester.pump();
      shown.value = true;
      await tester.pumpAndSettle();
      expect(entryReads, 2, reason: 'a switch with no change reads nothing');
    });
  });

  group('the phone', () {
    late FakeLibrarySession controller;
    late FakeFilePicker filePicker;

    setUp(() {
      controller = FakeLibrarySession();
      filePicker = useFakeFilePicker();
    });

    testWidgets('a plain switch away and back builds nothing again', (
      tester,
    ) async {
      setSurfaceSize(tester, const Size(390, 844));
      await tester.pumpWidget(
        ProviderScope(
          overrides: [librarySessionProvider.overrideWithValue(controller)],
          child: const NimanApp(),
        ),
      );
      await tester.pump();
      await openLibrary(tester, filePicker);

      await tester.tap(find.byKey(const Key('tab-journal')));
      await settle(tester);
      final browser = tester.widget<JournalBrowser>(
        find.byType(JournalBrowser),
      );
      final state = tester.state(find.byType(JournalBrowser));
      final calendar = tester.widget<JournalCalendar>(
        find.byType(JournalCalendar),
      );

      await tester.tap(find.byKey(const Key('tab-files')));
      await settle(tester);
      expect(find.byType(JournalBrowser), findsNothing, reason: 'out of sight');
      expect(
        find.byType(JournalBrowser, skipOffstage: false),
        findsOne,
        reason: 'still mounted',
      );
      await tester.tap(find.byKey(const Key('tab-journal')));
      await settle(tester);

      // The same body, the same state, and a build that did not run: a
      // build makes a new calendar widget, a shell rebuild a new browser.
      expect(
        identical(tester.widget(find.byType(JournalBrowser)), browser),
        isTrue,
      );
      expect(identical(tester.state(find.byType(JournalBrowser)), state), true);
      expect(
        identical(tester.widget(find.byType(JournalCalendar)), calendar),
        isTrue,
      );
      await controller.close();
      await controller.dispose();
    });
  });
}

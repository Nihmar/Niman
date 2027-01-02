// The Journal place on a wide window: its column (the month, today, the
// latest entries) and its day page (the day's entry, events and tasks), which
// share one controller; and the entry opened inside the place, which keeps
// the column and the rail where they are.
import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/app.dart';
import 'package:niman/src/calendar/calendar_file.dart';
import 'package:niman/src/calendar/calendar_store.dart';
import 'package:niman/src/core/settings/features.dart';
import 'package:niman/src/core/settings/library_features.dart';
import 'package:niman/src/journal/journal_settings.dart';
import 'package:niman/src/library/library_state.dart';
import 'package:niman/src/ui/journal/journal_calendar.dart';
import 'package:niman/src/ui/journal/journal_column.dart';
import 'package:niman/src/ui/journal/journal_column_row.dart';
import 'package:niman/src/ui/journal/journal_controller.dart';
import 'package:niman/src/ui/journal/journal_day_page.dart';
import 'package:niman/src/ui/journal/journal_event_editor.dart';
import 'package:niman/src/ui/journal/journal_sources.dart';
import 'package:niman/src/ui/note_view.dart';
import 'package:niman/src/ui/rail/shell_rail.dart';
import 'package:niman/src/ui/shell_detail_pane.dart';
import 'package:niman/src/ui/shell_navigation.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/tree.dart';
import 'package:niman/src/ui/window_controller.dart';

import '../fakes/fake_library_session.dart';
import '../fakes/fake_window_controller.dart';
import '../fakes/shell_harness.dart';

void main() {
  final today = DateTime(2026, 10, 12);
  final earlier = DateTime(2026, 10, 10);

  CalendarSnapshot calendarFile() => calendarSnapshotOf(
    const CalendarFileContent(
      lines: [
        CalendarRawLine(
          '2026-10-12 w42 Mon  13:30-14 call with Marta @phone.',
          '\n',
        ),
      ],
    ),
  );

  group('the day page', () {
    late JournalController journal;
    late List<DateTime> dueAsked;
    late List<DateTime> eventsAsked;
    late ValueNotifier<int> tasks;
    late ValueNotifier<bool> shown;
    late Completer<List<DateTime>?> days;
    late List<DateTime> added;

    setUp(() {
      dueAsked = [];
      eventsAsked = [];
      added = [];
      tasks = ValueNotifier(0);
      shown = ValueNotifier(true);
      journal = JournalController(
        entryDays: () => days.future,
        readEntry: (day) async => '# Day\n\nThe windows arrived early.',
        today: today,
      );
    });

    tearDown(() {
      journal.dispose();
      tasks.dispose();
      shown.dispose();
    });

    JournalSources sources() {
      final at = calendarFile();
      return JournalSources(
        eventsOn: (day) {
          eventsAsked.add(day);
          return at.eventsFor(day);
        },
        dueOn: (day) {
          dueAsked.add(day);
          return day == today ? ['call the bank'] : const [];
        },
        tasksChanged: tasks,
        onAddTask: added.add,
        onAddEvent: (day, event) {},
      );
    }

    Widget page(JournalSources from) => MaterialApp(
      home: Scaffold(
        body: JournalDayPage(
          controller: journal,
          sources: from,
          onOpenDay: (day, {confirmed = false}) {},
          isShown: () => shown.value,
          shownChanges: shown,
        ),
      ),
    );

    Future<void> pump(
      WidgetTester tester, {
      JournalSources? from,
      bool resolve = true,
    }) async {
      // Made here: a completer of the test's zone, whose callbacks fake time
      // runs.
      days = Completer();
      setSurfaceSize(tester, const Size(1000, 900));
      await tester.pumpWidget(page(from ?? sources()));
      journal.refresh();
      if (resolve) days.complete([earlier, today]);
      await settle(tester);
      await settle(tester);
    }

    String title(WidgetTester tester) =>
        tester.widget<Text>(find.byKey(const Key('journal-page-title'))).data!;

    testWidgets('the day is the title, and "today" is beside it when it is', (
      tester,
    ) async {
      await pump(tester);
      expect(title(tester), 'Monday 12 October');
      expect(find.byKey(const Key('journal-page-today')), findsOne);

      journal.select(earlier);
      await settle(tester);
      expect(title(tester), 'Saturday 10 October');
      expect(find.byKey(const Key('journal-page-today')), findsNothing);
    });

    testWidgets("a pointer's entry is a row, and its actions stand by their "
        'headings', (tester) async {
      await pump(tester);
      final row = find.byKey(const Key('journal-page-open'));
      expect(
        tester.getSize(row).width,
        JournalDayPage.readingWidth,
        reason: 'a click anywhere on it opens it',
      );
      final heading = tester.getRect(find.text(AppStrings.journalEvents));
      final add = tester.getRect(
        find.byKey(const Key('journal-page-add-event')),
      );
      expect(add.left - heading.right, lessThan(16));
      expect(find.byType(FilledButton), findsNothing);
    }, variant: TargetPlatformVariant.only(TargetPlatform.linux));

    testWidgets('an entry shows its first words and Open; a day with none '
        'says so, with Write', (tester) async {
      await pump(tester);
      expect(find.text('The windows arrived early.'), findsOne);
      expect(find.byKey(const Key('journal-page-open')), findsOne);
      expect(find.byKey(const Key('journal-page-write')), findsNothing);

      journal.select(DateTime(2026, 10, 11));
      await settle(tester);
      expect(find.text(AppStrings.journalNoEntry), findsOne);
      expect(find.byKey(const Key('journal-page-write')), findsOne);
      expect(find.byKey(const Key('journal-page-open')), findsNothing);
    });

    testWidgets('what is under the entry stays where it is whether the day '
        'has one, the entries are read yet, or its words have come', (
      tester,
    ) async {
      await pump(tester, resolve: false);
      final entry = find.byKey(const Key('journal-page-entry'));
      final heading = find.text(AppStrings.journalEvents);
      final before = (tester.getRect(entry), tester.getTopLeft(heading));
      expect(find.byKey(const Key('journal-page-open')), findsNothing);
      expect(find.byKey(const Key('journal-insights')), findsNothing);

      days.complete([earlier, today]);
      await settle(tester);
      await settle(tester);
      expect((tester.getRect(entry), tester.getTopLeft(heading)), before);

      journal.select(DateTime(2026, 10, 11));
      await settle(tester);
      expect((tester.getRect(entry), tester.getTopLeft(heading)), before);
      // What hangs on the entries comes last, under the rest.
      expect(
        tester.getTopLeft(find.byKey(const Key('journal-insights'))).dy,
        greaterThan(tester.getBottomLeft(heading).dy),
      );
    });

    testWidgets('reads at a width of its own, from the left', (tester) async {
      await pump(tester);
      final entry = tester.getRect(find.byKey(const Key('journal-page-entry')));
      expect(entry.width, JournalDayPage.readingWidth);
      expect(entry.left, lessThan(100));
    });

    testWidgets('the day has its events and its tasks, each with its own '
        'action', (tester) async {
      await pump(tester);
      expect(find.text('13:30-14'), findsOne);
      expect(find.text('call the bank'), findsOne);
      expect(find.text(AppStrings.journalDayTasks), findsOne);

      await tester.tap(find.byKey(const Key('journal-page-add-task')));
      await settle(tester);
      expect(added, [today]);

      await tester.tap(find.byKey(const Key('journal-page-add-event')));
      await settle(tester);
      expect(find.byType(JournalEventEditor), findsOne);
    });

    testWidgets('a section the library has off is not there', (tester) async {
      await pump(tester, from: const JournalSources());
      expect(find.text(AppStrings.journalEvents), findsNothing);
      expect(find.text(AppStrings.journalDayTasks), findsNothing);
      expect(find.byKey(const Key('journal-page-add-event')), findsNothing);
      expect(find.byKey(const Key('journal-page-add-task')), findsNothing);
      expect(find.byKey(const Key('journal-page-entry')), findsOne);
    });

    testWidgets('an action the shell cannot write with is not offered', (
      tester,
    ) async {
      await pump(
        tester,
        from: JournalSources(
          eventsOn: calendarFile().eventsFor,
          dueOn: (day) => const [],
        ),
      );
      expect(find.text(AppStrings.journalEvents), findsOne);
      expect(find.byKey(const Key('journal-page-add-event')), findsNothing);
      expect(find.byKey(const Key('journal-page-add-task')), findsNothing);
    });

    group('with a pointer', () {
      final linux = TargetPlatformVariant.only(TargetPlatform.linux);
      Finder key(String name) => find.byKey(Key(name));

      JournalSources writing(List<String> written) => JournalSources(
        eventsOn: calendarFile().eventsFor,
        onAddEvent: (day, event) => written.add(event.text),
        onEditEvent: (entry, event, scope) => written.add(event.text),
        onDeleteEvent: (entry, scope) {},
      );

      testWidgets('Add event opens under its button, ready to type, and Enter '
          'writes it', (tester) async {
        final written = <String>[];
        await pump(tester, from: writing(written));
        final button = tester.getRect(key('journal-page-add-event'));
        await tester.tap(key('journal-page-add-event'));
        await tester.pumpAndSettle();

        expect(find.byType(BottomSheet), findsNothing);
        final panel = tester.getRect(key('form-popover'));
        expect(panel.top, greaterThan(button.bottom));
        expect(panel.left, moreOrLessEquals(button.left, epsilon: 1));
        final field = tester.widget<EditableText>(
          find.descendant(
            of: key('calendar-event-text'),
            matching: find.byType(EditableText),
          ),
        );
        expect(field.focusNode.hasFocus, isTrue);
        // The day, its two times and the rest are fields beside each other.
        expect(
          tester.getCenter(key('calendar-event-start')).dy,
          moreOrLessEquals(
            tester.getCenter(key('calendar-event-day')).dy,
            epsilon: 4,
          ),
        );

        await tester.enterText(key('calendar-event-text'), 'dentist');
        await tester.testTextInput.receiveAction(TextInputAction.done);
        await tester.pumpAndSettle();
        expect(written, ['dentist']);
        expect(key('form-popover'), findsNothing);
      }, variant: linux);

      testWidgets('the panel stays in the window while its calendar is open, '
          'and Esc closes it', (tester) async {
        await pump(tester, from: writing([]));
        await tester.tap(key('journal-page-add-event'));
        await tester.pumpAndSettle();
        await tester.tap(key('calendar-event-day'));
        await tester.pumpAndSettle();
        expect(key('calendar-event-day-panel'), findsOneWidget);
        final window = Offset.zero & tester.view.physicalSize;
        final panel = tester.getRect(key('form-popover'));
        expect(window.expandToInclude(panel), window);

        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        expect(key('form-popover'), findsNothing);
      }, variant: linux);

      testWidgets('an event opens its menu at the row, not a sheet', (
        tester,
      ) async {
        await pump(tester, from: writing([]));
        await tester.tap(find.textContaining('call with Marta'));
        await tester.pumpAndSettle();
        expect(find.byType(BottomSheet), findsNothing);
        expect(key('journal-event-menu'), findsOneWidget);
        await tester.tap(key('journal-event-edit'));
        await tester.pumpAndSettle();
        expect(key('form-popover'), findsOneWidget);
      }, variant: linux);
    });

    testWidgets('what a day holds is worked out when the day or the tasks '
        'change, not on a build', (tester) async {
      await pump(tester);
      expect(dueAsked, [today]);
      expect(eventsAsked, [today]);

      // The parent builds again, twice: the same page, the same day.
      for (var i = 0; i < 2; i++) {
        await tester.pumpWidget(page(sources()));
      }
      expect(dueAsked, [today]);
      expect(eventsAsked, [today]);

      journal.select(earlier);
      await settle(tester);
      expect(dueAsked, [today, earlier]);

      tasks.value++;
      await settle(tester);
      expect(dueAsked, [today, earlier, earlier]);
      expect(eventsAsked, [today, earlier, earlier]);
    });

    testWidgets('out of sight it works out nothing, and catches up once '
        'shown', (tester) async {
      await pump(tester);
      expect(dueAsked, [today]);

      shown.value = false;
      journal.select(earlier);
      tasks.value++;
      await settle(tester);
      expect(dueAsked, [today], reason: 'nothing is built while hidden');

      shown.value = true;
      await settle(tester);
      expect(dueAsked, [today, earlier]);
      expect(title(tester), 'Saturday 10 October');
    });
  });

  group('the column', () {
    late JournalController journal;
    late Completer<List<DateTime>?> days;
    late List<DateTime> opened;
    late List<(DateTime, Offset)> menus;
    var pickedDays = 0;

    setUp(() {
      opened = [];
      menus = [];
      pickedDays = 0;
      journal = JournalController(
        entryDays: () => days.future,
        readEntry: (day) async => '# Day\n\nWords of ${day.day}.',
        today: today,
      );
    });

    tearDown(() => journal.dispose());

    Future<void> pump(
      WidgetTester tester, {
      bool resolve = true,
      TargetPlatform platform = TargetPlatform.windows,
    }) async {
      // Made here: a completer of the test's zone, whose callbacks fake time
      // runs.
      days = Completer();
      setSurfaceSize(tester, const Size(1000, 900));
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(platform: platform),
          home: Scaffold(
            body: SizedBox(
              width: 280,
              child: JournalColumn(
                controller: journal,
                sources: JournalSources(
                  eventDaysIn: calendarFile().eventDaysIn,
                  onEntryMenu: (day, position) => menus.add((day, position)),
                ),
                headerHeight: 40,
                onPickDay: () => pickedDays++,
                onOpenEntry: opened.add,
              ),
            ),
          ),
        ),
      );
      journal.refresh();
      if (resolve) days.complete([earlier, today]);
      await settle(tester);
      await settle(tester);
    }

    String monthTitle(WidgetTester tester) => tester
        .widget<Text>(find.byKey(const Key('journal-header-title')))
        .data!;

    testWidgets("the header is the month's name, with the arrows at its "
        'right', (tester) async {
      await pump(tester);
      final header = tester.getRect(find.byKey(const Key('journal-header')));
      expect(header.height, 40);
      expect(monthTitle(tester), 'October 2026');
      expect(
        tester.getTopRight(find.byKey(const Key('journal-month-next'))).dx,
        lessThanOrEqualTo(header.right),
      );
      // The calendar's own header is not drawn a second time.
      expect(find.byKey(const Key('journal-month')), findsNothing);

      await tester.tap(find.byKey(const Key('journal-month-next')));
      await settle(tester);
      expect(monthTitle(tester), 'November 2026');
      await tester.tap(find.byKey(const Key('journal-month-previous')));
      await settle(tester);
      await tester.tap(find.byKey(const Key('journal-month-previous')));
      await settle(tester);
      expect(journal.month, DateTime(2026, 9));
    });

    testWidgets('a day is picked and today comes back, and the page beside '
        'is told', (tester) async {
      await pump(tester);
      await tester.tap(find.byKey(const Key('journal-day-10')));
      await settle(tester);
      expect(journal.selected, earlier);
      expect(pickedDays, 1);

      await tester.tap(find.byKey(const Key('journal-month-next')));
      await settle(tester);
      await tester.tap(find.byKey(const Key('journal-column-today')));
      await settle(tester);
      expect(journal.selected, today);
      expect(journal.month, DateTime(2026, 10));
      expect(pickedDays, 2);
    });

    testWidgets('the days with an entry and an event are marked', (
      tester,
    ) async {
      await pump(tester);
      expect(find.byKey(const Key('journal-dot-10')), findsOne);
      expect(find.byKey(const Key('journal-dot-12')), findsOne);
      expect(find.byKey(const Key('journal-dot-11')), findsNothing);
      expect(find.byKey(const Key('journal-events-dot-12')), findsOne);
    });

    testWidgets('every month is as tall, so Today and the entries stay '
        'put', (tester) async {
      await pump(tester);
      final button = find.byKey(const Key('journal-column-today'));
      final at = tester.getTopLeft(button);
      // August 2026 needs six rows of days, October five.
      journal.showMonth(DateTime(2026, 8));
      await settle(tester);
      expect(tester.getTopLeft(button), at);
      journal.showMonth(DateTime(2026, 2));
      await settle(tester);
      expect(tester.getTopLeft(button), at);
    });

    testWidgets('Today is there before the entries are read; the latest come '
        'under it when they are, and nothing above them moves', (tester) async {
      await pump(tester, resolve: false);
      final button = find.byKey(const Key('journal-column-today'));
      final at = tester.getTopLeft(button);
      expect(button, findsOne);
      expect(find.byKey(const Key('journal-column-recent')), findsNothing);
      final grid = tester.getRect(find.byType(JournalCalendar));

      days.complete([earlier, today]);
      await settle(tester);
      await settle(tester);
      expect(tester.getTopLeft(button), at);
      expect(tester.getRect(find.byType(JournalCalendar)), grid);
      expect(find.byType(JournalColumnRow), findsNWidgets(2));
      expect(
        tester.getTopLeft(find.byType(JournalColumnRow).first).dy,
        greaterThan(at.dy),
      );
    });

    testWidgets('the latest entries are rows: the newest first, the one on '
        'screen tinted, a press opens it, a right click has its menu', (
      tester,
    ) async {
      await pump(tester);
      final rows = find.byType(JournalColumnRow);
      expect(tester.getSize(rows.first).height, 34);
      expect(
        tester.getTopLeft(rows.first).dy,
        lessThan(tester.getTopLeft(rows.last).dy),
      );
      expect(find.text('Mon 12 Oct'), findsOne);
      expect(find.text('Words of 12.'), findsOne);

      Color? tint(DateTime day) => tester
          .widget<Material>(
            find
                .descendant(
                  of: find.byKey(
                    Key(
                      'journal-column-recent-'
                      '${day.year}-${day.month}-${day.day}',
                    ),
                  ),
                  matching: find.byType(Material),
                )
                .first,
          )
          .color;
      expect(tint(today), isNot(Colors.transparent), reason: 'today is on');
      expect(tint(earlier), Colors.transparent);
      journal.select(earlier);
      await settle(tester);
      expect(tint(earlier), isNot(Colors.transparent));
      expect(tint(today), Colors.transparent);

      await tester.tap(rows.first);
      expect(opened, [today]);
      await tester.tap(rows.last, buttons: kSecondaryButton);
      expect(menus.single.$1, earlier);
    });

    testWidgets("a thumb's rows are 48 tall", (tester) async {
      await pump(tester, platform: TargetPlatform.android);
      expect(tester.getSize(find.byType(JournalColumnRow).first).height, 48);
    });
  });

  group('in the shell', () {
    late FakeLibrarySession controller;
    late FakeFilePicker filePicker;

    setUp(() {
      controller = FakeLibrarySession();
      filePicker = useFakeFilePicker();
    });

    tearDown(() async {
      await controller.close();
      await controller.dispose();
    });

    Future<void> pumpWide(WidgetTester tester, {bool newTab = false}) async {
      setSurfaceSize(tester, const Size(1400, 900));
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            librarySessionProvider.overrideWithValue(controller),
            windowControllerProvider.overrideWithValue(
              FakeWindowController(customTitleBar: true),
            ),
          ],
          child: const NimanApp(),
        ),
      );
      await tester.pump();
      await openLibrary(tester, filePicker);
      await controller.setJournal(JournalSettings(calendarNewTab: newTab));
      await controller.createNote(parentPath: '', name: 'alpha');
      await settle(tester);
      await tester.tap(noteRow('alpha.md'));
      await settle(tester);
    }

    String pathOf(DateTime day) => const JournalSettings().entryPath(day);

    Future<void> writeEntry(WidgetTester tester, DateTime day) async {
      final path = pathOf(day);
      final slash = path.lastIndexOf('/');
      final folder = await controller.ensureFolder(path.substring(0, slash));
      await controller.createNote(
        parentPath: folder.path,
        name: path.substring(slash + 1, path.length - '.md'.length),
        content: '# An old day\n\nWords of the day.\n',
      );
      await settle(tester);
    }

    Future<void> go(WidgetTester tester, String place) async {
      await tester.tap(find.byKey(Key('rail-$place')));
      await settle(tester);
    }

    ShellTab place(WidgetTester tester) =>
        tester.widget<ShellRail>(find.byType(ShellRail)).current;

    /// Two days of the month on screen that are not today, the first of
    /// them with an entry now.
    Future<(DateTime, DateTime)> twoDays(WidgetTester tester) async {
      final grid = tester.widget<JournalCalendar>(find.byType(JournalCalendar));
      final days = [
        for (var day = 1; day <= 3; day++)
          DateTime(grid.month.year, grid.month.month, day),
      ]..remove(grid.today);
      await writeEntry(tester, days[0]);
      return (days[0], days[1]);
    }

    final page = find.byKey(const Key('journal-day-page'));
    final treeHeader = find.byKey(const Key('tree-header'));
    final journalHeader = find.byKey(const Key('journal-header'));
    final dock = find.byKey(const Key('right-dock'));

    String title(WidgetTester tester) =>
        tester.widget<Text>(find.byKey(const Key('journal-page-title'))).data!;

    testWidgets('a day chosen in the column is the page at once', (
      tester,
    ) async {
      await pumpWide(tester);
      await go(tester, 'journal');
      expect(journalHeader, findsOne);
      final (there, empty) = await twoDays(tester);

      final before = title(tester);
      await tester.tap(find.byKey(Key('journal-day-${there.day}')));
      await tester.pump();
      expect(title(tester), isNot(before));
      expect(find.byKey(const Key('journal-page-open')), findsOne);

      await tester.tap(find.byKey(Key('journal-day-${empty.day}')));
      await tester.pump();
      expect(find.byKey(const Key('journal-page-write')), findsOne);

      await tester.tap(find.byKey(const Key('journal-column-today')));
      await tester.pump();
      expect(title(tester), before);
    }, variant: desktopDensity);

    testWidgets('an entry opened from the page keeps the Journal: its rail '
        'item, its column, its day', (tester) async {
      await pumpWide(tester);
      await go(tester, 'journal');
      expect(dock, findsNothing, reason: 'the dock is the notes');
      final (there, _) = await twoDays(tester);
      await tester.tap(find.byKey(Key('journal-day-${there.day}')));
      await tester.pump();

      await tester.tap(find.byKey(const Key('journal-page-open')));
      await settle(tester);

      expect(controller.workspace.activePath, pathOf(there));
      expect(place(tester), ShellTab.journal);
      expect(journalHeader, findsOne);
      expect(treeHeader, findsNothing);
      expect(find.byType(NoteView), findsOne);
      expect(page, findsNothing, reason: 'the note has the pane');
      expect(find.byKey(const Key('journal-strip')), findsOne);
      expect(dock, findsOne, reason: "the note's dock is beside it");
    }, variant: desktopDensity);

    testWidgets('an entry opened from the column stays in the Journal too, '
        'in the tab the setting says', (tester) async {
      await pumpWide(tester, newTab: true);
      await go(tester, 'journal');
      final (there, _) = await twoDays(tester);

      await tester.tap(find.byType(JournalColumnRow).first);
      await settle(tester);
      expect(place(tester), ShellTab.journal);
      expect(
        [for (final tab in controller.workspace.tabs) tab.path],
        ['alpha.md', pathOf(there)],
      );
      expect(journalHeader, findsOne);
    }, variant: desktopDensity);

    testWidgets("the column follows the entry on screen, and the strip's "
        'arrows stay in the Journal', (tester) async {
      await pumpWide(tester);
      await go(tester, 'journal');
      final (there, _) = await twoDays(tester);
      final before = DateTime(there.year, there.month, there.day - 1);
      await writeEntry(tester, before);

      await tester.tap(find.byType(JournalColumnRow).last);
      await settle(tester);
      expect(controller.workspace.activePath, pathOf(before));

      await tester.tap(find.byKey(const Key('journal-next')));
      await settle(tester);
      expect(place(tester), ShellTab.journal);
      expect(controller.workspace.activePath, pathOf(there));
      expect(
        tester.widget<JournalCalendar>(find.byType(JournalCalendar)).selected,
        there,
      );
    }, variant: desktopDensity);

    testWidgets("the strip's day, Back and the rail's Journal go back to the "
        "entry's day; pressing it there shows or hides the column", (
      tester,
    ) async {
      await pumpWide(tester);
      await go(tester, 'journal');
      await twoDays(tester);
      Future<void> enter() async {
        await tester.tap(find.byType(JournalColumnRow).first);
        await settle(tester);
        expect(page, findsNothing);
      }

      await enter();
      await tester.tap(find.byKey(const Key('journal-day')));
      await settle(tester);
      expect(page, findsOne);
      expect(place(tester), ShellTab.journal);

      await enter();
      expect(await tester.binding.handlePopRoute(), isTrue);
      await settle(tester);
      expect(page, findsOne);
      expect(place(tester), ShellTab.journal);

      await enter();
      await go(tester, 'journal');
      expect(page, findsOne);
      expect(journalHeader, findsOne);

      await go(tester, 'journal');
      expect(journalHeader, findsNothing, reason: 'the active place toggles');
      await go(tester, 'journal');
      expect(journalHeader, findsOne);
    }, variant: desktopDensity);

    testWidgets('a day picked in the column while an entry is on screen '
        'shows that day', (tester) async {
      await pumpWide(tester);
      await go(tester, 'journal');
      final (there, empty) = await twoDays(tester);
      await tester.tap(find.byType(JournalColumnRow).first);
      await settle(tester);
      expect(page, findsNothing);

      await tester.tap(find.byKey(Key('journal-day-${empty.day}')));
      await settle(tester);
      expect(page, findsOne);
      expect(find.byKey(const Key('journal-page-write')), findsOne);
      expect(there, isNot(empty));
    }, variant: desktopDensity);

    testWidgets('an entry opened from the notes stays in the notes', (
      tester,
    ) async {
      await pumpWide(tester);
      await sendWithModifiers(tester, LogicalKeyboardKey.keyJ, [
        LogicalKeyboardKey.controlLeft,
        LogicalKeyboardKey.shiftLeft,
      ]);
      await settle(tester);
      expect(place(tester), ShellTab.files);
      expect(treeHeader, findsOne);
      expect(journalHeader, findsNothing);
      expect(find.byKey(const Key('journal-strip')), findsOne);
    }, variant: desktopDensity);

    testWidgets("closing an entry's tab shows the Journal its page, and the "
        'history between entries stays in it', (tester) async {
      await pumpWide(tester, newTab: true);
      await go(tester, 'journal');
      final (first, second) = await twoDays(tester);
      await writeEntry(tester, second);
      final rows = find.byType(JournalColumnRow);
      await tester.tap(rows.first);
      await settle(tester);
      await tester.tap(rows.last);
      await settle(tester);
      expect(page, findsNothing);

      await tester.sendKeyDownEvent(LogicalKeyboardKey.alt);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.alt);
      await settle(tester);
      expect(place(tester), ShellTab.journal);
      expect(journalHeader, findsOne);
      expect(page, findsNothing, reason: 'an entry is on screen');
      expect(
        tester.widget<JournalColumnRow>(rows.first).selected,
        isTrue,
        reason: '$second is the later day, and the one before $first was it',
      );

      await tester.sendKeyDownEvent(LogicalKeyboardKey.control);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyW);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.control);
      await settle(tester);
      expect(place(tester), ShellTab.journal);
      expect(page, findsOne);
    }, variant: desktopDensity);

    testWidgets('a tab of another note, or another place, ends it', (
      tester,
    ) async {
      await pumpWide(tester, newTab: true);
      await go(tester, 'journal');
      await twoDays(tester);
      Future<void> enter() async {
        await tester.tap(find.byType(JournalColumnRow).first);
        await settle(tester);
        expect(place(tester), ShellTab.journal);
      }

      await enter();
      await tester.tap(find.byKey(const Key('note-tab-0')));
      await settle(tester);
      expect(place(tester), ShellTab.files);
      expect(treeHeader, findsOne);
      expect(journalHeader, findsNothing);

      // The entry's own tab, picked from Notes, is a note of Notes now.
      await tester.tap(find.byKey(const Key('note-tab-1')));
      await settle(tester);
      expect(place(tester), ShellTab.files);

      await go(tester, 'journal');
      await enter();
      await go(tester, 'todo');
      expect(place(tester), ShellTab.todo);
      expect(journalHeader, findsNothing);
      await go(tester, 'journal');
      expect(page, findsOne, reason: 'the entry stays behind its tab');
    }, variant: desktopDensity);

    testWidgets('going between the page and an entry, and to other places, '
        'builds neither the column, the tree, the editor nor the page again', (
      tester,
    ) async {
      await pumpWide(tester, newTab: true);
      await go(tester, 'journal');
      await twoDays(tester);
      final kept = {
        'the Journal column': find.byType(JournalColumn, skipOffstage: false),
        'the Journal page': find.byType(JournalDayPage, skipOffstage: false),
        'the tree': find.byType(NoteTree, skipOffstage: false),
        'the notes': find.byType(ShellDetailPane, skipOffstage: false),
      };
      final mounted = {
        for (final MapEntry(:key, value: finder) in kept.entries)
          key: tester.element(finder),
      };
      final alpha = tester.state(find.byType(NoteView, skipOffstage: false));

      void sameElements(String when) {
        for (final MapEntry(:key, value: finder) in kept.entries) {
          expect(finder, findsOne, reason: '$when: $key');
          expect(
            tester.element(finder),
            same(mounted[key]),
            reason: '$when: $key',
          );
        }
        expect(
          tester.stateList(find.byType(NoteView, skipOffstage: false)),
          contains(same(alpha)),
          reason: '$when: the editor of the note beside',
        );
      }

      await tester.tap(find.byType(JournalColumnRow).first);
      await settle(tester);
      sameElements('entry opened');

      // A move of the place alone builds nothing: the same widgets.
      final widgets = {
        for (final MapEntry(:key, value: finder) in kept.entries)
          key: tester.widget(finder),
      };
      await go(tester, 'journal');
      sameElements('page shown');
      for (final MapEntry(:key, value: finder) in kept.entries) {
        expect(tester.widget(finder), same(widgets[key]), reason: key);
      }
      for (final name in ['todo', 'journal', 'files', 'journal']) {
        await go(tester, name);
        sameElements(name);
      }
    }, variant: desktopDensity);

    testWidgets('a library without the calendar or the tasks has no events '
        'or tasks on the page', (tester) async {
      await pumpWide(tester);
      controller.features.value = const Features()
          .withSwitch(LibraryFeature.calendar, on: false)
          .withSwitch(LibraryFeature.todo, on: false);
      await settle(tester);
      await go(tester, 'journal');
      expect(find.byKey(const Key('journal-page-entry')), findsOne);
      expect(find.text(AppStrings.journalEvents), findsNothing);
      expect(find.text(AppStrings.journalDayTasks), findsNothing);
    }, variant: desktopDensity);
  });
}

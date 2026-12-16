// Where an entry opened from the calendar goes: in place of the note on
// screen, or in a tab of its own when the library says so — the same from
// the dock, the Journal screen and the Home's tile, for an entry that is
// there and for one just made. The days are the ones the calendar itself
// shows, so no test depends on the date it runs on.
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/app.dart';
import 'package:niman/src/home/home_layout.dart';
import 'package:niman/src/home/home_tile.dart';
import 'package:niman/src/journal/journal_settings.dart';
import 'package:niman/src/library/library_state.dart';
import 'package:niman/src/todo/todo_source.dart';
import 'package:niman/src/ui/journal/journal_calendar.dart';
import 'package:niman/src/ui/journal/journal_flow.dart';
import 'package:niman/src/ui/journal/journal_screen.dart';
import 'package:niman/src/ui/note_view.dart';
import 'package:niman/src/ui/window_controller.dart';

import '../fakes/fake_library_session.dart';
import '../fakes/fake_todo_source.dart';
import '../fakes/fake_window_controller.dart';
import '../fakes/shell_harness.dart';

const _phone = Size(390, 844);
const _desktop = Size(1400, 900);

void main() {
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

  /// The shell at [size] with `alpha.md` open, the calendar opening entries
  /// in a new tab when [newTab].
  Future<void> pumpShell(
    WidgetTester tester, {
    required bool newTab,
    Size size = _desktop,
  }) async {
    setSurfaceSize(tester, size);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          librarySessionProvider.overrideWithValue(controller),
          todoSourceFactoryProvider.overrideWithValue((_) => FakeTodoSource()),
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
    for (final name in ['alpha', 'beta']) {
      await controller.createNote(parentPath: '', name: name);
    }
    await settle(tester);
    await tester.tap(noteRow('alpha.md'));
    await settle(tester);
  }

  List<String> tabs() => [for (final t in controller.workspace.tabs) t.path];

  List<String> pane(int index) => [
    for (final t in controller.workspace.panes[index].tabs) t.path,
  ];

  /// The calendar on screen: its month and its today are what the tests
  /// reckon their days from.
  JournalCalendar calendar(WidgetTester tester) =>
      tester.widget<JournalCalendar>(find.byType(JournalCalendar));

  /// Two days of the month on screen that are not today.
  (DateTime, DateTime) otherDays(WidgetTester tester) {
    final shown = calendar(tester);
    final days = [
      for (var day = 1; day <= 3; day++)
        DateTime(shown.month.year, shown.month.month, day),
    ]..remove(shown.today);
    return (days[0], days[1]);
  }

  String pathOf(DateTime day) => const JournalSettings().entryPath(day);

  /// Writes [day]'s entry, as if it had been there all along.
  Future<void> writeEntry(WidgetTester tester, DateTime day) async {
    final path = pathOf(day);
    final slash = path.lastIndexOf('/');
    final folder = await controller.ensureFolder(path.substring(0, slash));
    await controller.createNote(
      parentPath: folder.path,
      name: path.substring(slash + 1, path.length - '.md'.length),
      content: '# An old day\n',
    );
    await settle(tester);
  }

  Future<void> openDock(WidgetTester tester) async {
    await tester.tap(find.byKey(const Key('dock-pane-journal')));
    await settle(tester);
  }

  Future<void> tapDay(WidgetTester tester, DateTime day) async {
    await tester.tap(find.byKey(Key('journal-day-${day.day}')));
    await settle(tester);
  }

  Future<void> createFromDock(WidgetTester tester, DateTime day) async {
    await tapDay(tester, day);
    await tester.tap(find.byKey(const Key('journal-dock-create-button')));
    await settle(tester);
  }

  group("the dock's calendar", () {
    testWidgets('by default an entry takes the place of the open note', (
      tester,
    ) async {
      expect(const JournalSettings().calendarNewTab, isFalse);
      await pumpShell(tester, newTab: false);
      await openDock(tester);
      final (there, made) = otherDays(tester);
      await writeEntry(tester, there);

      await tapDay(tester, there);
      expect(tabs(), [pathOf(there)]);

      await createFromDock(tester, made);
      expect(tabs(), [pathOf(made)]);
    });

    testWidgets('an entry gets a tab of its own, there already or just made', (
      tester,
    ) async {
      await pumpShell(tester, newTab: true);
      await openDock(tester);
      final (there, made) = otherDays(tester);
      await writeEntry(tester, there);

      await tapDay(tester, there);
      expect(tabs(), ['alpha.md', pathOf(there)]);
      expect(controller.workspace.activePath, pathOf(there));

      await createFromDock(tester, made);
      expect(tabs(), ['alpha.md', pathOf(there), pathOf(made)]);
      expect(controller.workspace.activePath, pathOf(made));
      // The caret is where the template put it, in a new tab as in the old.
      final view = tester.widget<NoteView>(find.byType(NoteView));
      expect(view.path, endsWith(pathOf(made).split('/').last));
      expect(view.initialCaretOffset, '# ${journalDayLabel(made)}\n\n'.length);
    });

    testWidgets('an entry already open is brought forward, never doubled', (
      tester,
    ) async {
      await pumpShell(tester, newTab: true);
      await openDock(tester);
      final (there, _) = otherDays(tester);
      await writeEntry(tester, there);
      await tapDay(tester, there);
      await tester.tap(find.byKey(const Key('note-tab-0')));
      await settle(tester);
      expect(controller.workspace.activePath, 'alpha.md');

      await tapDay(tester, there);
      expect(tabs(), ['alpha.md', pathOf(there)]);
      expect(controller.workspace.activePath, pathOf(there));
    });

    testWidgets('an empty new tab on screen is the one the entry fills', (
      tester,
    ) async {
      await pumpShell(tester, newTab: true);
      await openDock(tester);
      final (there, _) = otherDays(tester);
      await writeEntry(tester, there);
      await tester.tap(find.byKey(const Key('tab-new')));
      await settle(tester);
      expect(controller.workspace.panes.single.tabs, hasLength(2));

      await tapDay(tester, there);
      // The pane's tabs, the empty one among them: none is left behind.
      expect(pane(0), ['alpha.md', pathOf(there)]);
    });

    testWidgets('with the window split, it opens in the focused pane', (
      tester,
    ) async {
      await pumpShell(tester, newTab: true);
      await openDock(tester);
      final (there, _) = otherDays(tester);
      await writeEntry(tester, there);
      await tester.tap(noteRow('beta.md'), buttons: kSecondaryButton);
      await settle(tester);
      await tester.tap(find.byKey(const Key('menu-open-beside')));
      await settle(tester);
      expect(controller.workspace.focused, 1);

      await tapDay(tester, there);
      expect(pane(0), ['alpha.md']);
      expect(pane(1), ['beta.md', pathOf(there)]);
    });
  });

  testWidgets("the ways in that are not the calendar keep the note's tab", (
    tester,
  ) async {
    await pumpShell(tester, newTab: true);
    await sendWithModifiers(tester, LogicalKeyboardKey.keyJ, [
      LogicalKeyboardKey.controlLeft,
      LogicalKeyboardKey.shiftLeft,
    ]);
    await settle(tester);
    expect(tabs(), hasLength(1), reason: "today's entry took alpha's place");

    await openDock(tester);
    final today = calendar(tester).today;
    final before = DateTime(today.year, today.month, today.day - 1);
    await writeEntry(tester, before);
    await tester.tap(find.byKey(const Key('journal-previous')));
    await settle(tester);
    expect(tabs(), [pathOf(before)], reason: 'the strip walks in one tab');
  });

  group("the Home's calendar", () {
    for (final newTab in [false, true]) {
      testWidgets('follows the setting: ${newTab ? 'new' : 'current'} tab', (
        tester,
      ) async {
        controller.libraryHome = const HomeLayout([
          HomeTile(
            id: 'calendar',
            kind: HomeTileKind.journalCalendar,
            cell: (x: 0, y: 0, w: 2, h: 3),
            at: 0,
          ),
        ]);
        await pumpShell(tester, newTab: newTab);
        await tester.tap(find.byKey(const Key('rail-home')));
        await settle(tester);
        final (there, made) = otherDays(tester);
        await writeEntry(tester, there);

        await tapDay(tester, there);
        expect(tabs(), [if (newTab) 'alpha.md', pathOf(there)]);
        expect(find.byType(NoteView), findsOne, reason: 'it is on screen');

        await tester.tap(find.byKey(const Key('rail-home')));
        await settle(tester);
        await tapDay(tester, made);
        await tester.tap(find.byKey(const Key('journal-create-confirm')));
        await settle(tester);
        expect(tabs(), [
          if (newTab) ...['alpha.md', pathOf(there)],
          pathOf(made),
        ]);
      });
    }
  });

  group("the phone's Journal screen", () {
    for (final newTab in [false, true]) {
      testWidgets('joins the open notes with the setting '
          '${newTab ? 'on' : 'off'}', (tester) async {
        await pumpShell(tester, newTab: newTab, size: _phone);
        await tester.tap(find.byType(BackButton));
        await settle(tester);
        await tester.tap(find.byKey(const Key('open-journal')));
        await settle(tester);
        expect(find.byType(JournalScreen), findsOne);
        final (made, _) = otherDays(tester);
        await tapDay(tester, made);
        await tester.tap(find.byKey(const Key('journal-day-open')));
        await settle(tester);

        expect(find.byType(JournalScreen), findsNothing);
        expect(tabs(), ['alpha.md', pathOf(made)]);
        expect(controller.workspace.activePath, pathOf(made));
      });
    }
  });
}

// The wide shell's places each have the column that suits them in the left
// island: the notes' tree, the search, the decks, the task views. Home has
// none, and the island gives up its width. Every page and column opened
// stays mounted, and a move from one place to the next builds none of them
// again.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/app.dart';
import 'package:niman/src/library/library_state.dart';
import 'package:niman/src/todo/todo_source.dart';
import 'package:niman/src/ui/hidden_slot.dart';
import 'package:niman/src/ui/home/home_screen.dart';
import 'package:niman/src/ui/journal/journal_column.dart';
import 'package:niman/src/ui/journal/journal_day_page.dart';
import 'package:niman/src/ui/note_view.dart';
import 'package:niman/src/ui/rail/shell_rail.dart';
import 'package:niman/src/ui/search_screen.dart';
import 'package:niman/src/ui/shell_detail_pane.dart';
import 'package:niman/src/ui/shell_navigation.dart';
import 'package:niman/src/ui/todo_column/todo_column.dart';
import 'package:niman/src/ui/todo_tab.dart';
import 'package:niman/src/ui/tree.dart';
import 'package:niman/src/ui/window_controller.dart';

import '../fakes/fake_library_session.dart';
import '../fakes/fake_todo_source.dart';
import '../fakes/fake_window_controller.dart';
import '../fakes/shell_harness.dart';

void main() {
  late FakeLibrarySession controller;
  late FakeFilePicker filePicker;

  setUp(() {
    controller = FakeLibrarySession();
    filePicker = useFakeFilePicker();
  });

  Future<void> pumpWide(WidgetTester tester) async {
    setSurfaceSize(tester, const Size(1400, 900));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          librarySessionProvider.overrideWithValue(controller),
          todoSourceFactoryProvider.overrideWithValue(
            (_) => FakeTodoSource(todo: ['call the bank +home', 'buy bread']),
          ),
          windowControllerProvider.overrideWithValue(
            FakeWindowController(customTitleBar: true),
          ),
        ],
        child: const NimanApp(),
      ),
    );
    await tester.pump();
    await openLibrary(tester, filePicker);
    for (final name in ['alpha', 'beta']) {
      await controller.createNote(parentPath: '', name: name);
    }
    await settle(tester);
  }

  Future<void> go(WidgetTester tester, String place) async {
    await tester.tap(find.byKey(Key('rail-$place')));
    await settle(tester);
  }

  final toggle = find.byKey(const Key('toggle-sidebar'));
  final treeHeader = find.byKey(const Key('tree-header'));
  final todoHeader = find.byKey(const Key('todo-header'));
  final island = find.byKey(const Key('tree-island'));
  final panes = find.byKey(const Key('panes-island'));

  bool toggleEnabled(WidgetTester tester) =>
      tester.widget<IconButton>(toggle).onPressed != null;

  ShellTab place(WidgetTester tester) =>
      tester.widget<ShellRail>(find.byType(ShellRail)).current;

  testWidgets('each place shows its column', (tester) async {
    await pumpWide(tester);
    expect(treeHeader, findsOne);

    await go(tester, 'todo');
    expect(todoHeader, findsOne);
    expect(treeHeader, findsNothing);
    expect(find.byKey(const Key('todo-column-all')), findsOne);

    await go(tester, 'search');
    expect(find.byType(SearchScreen).hitTestable(), findsOne);
    expect(todoHeader, findsNothing);

    await go(tester, 'journal');
    expect(find.byKey(const Key('journal-header')), findsOne);
    expect(treeHeader, findsNothing);
    expect(find.byType(JournalDayPage), findsOne);

    await go(tester, 'files');
    expect(treeHeader, findsOne);
    expect(todoHeader, findsNothing);
  }, variant: desktopDensity);

  testWidgets('Home has no column: the island gives up its width, the toggle '
      'stays where it is, disabled', (tester) async {
    await pumpWide(tester);
    final toggleAt = tester.getRect(toggle);
    final panesAt = tester.getRect(panes);
    expect(toggleEnabled(tester), isTrue);

    await go(tester, 'home');
    expect(island, findsNothing);
    expect(find.byKey(const Key('tree-divider')), findsNothing);
    expect(tester.getRect(toggle), toggleAt);
    expect(toggleEnabled(tester), isFalse);
    expect(tester.getRect(panes).left, lessThan(panesAt.left));
    expect(
      tester.getRect(panes).right,
      greaterThanOrEqualTo(panesAt.right),
      reason: 'the dock is the notes',
    );

    // F9 has nothing to show or hide there, and the choice is as it was.
    await tester.sendKeyEvent(LogicalKeyboardKey.f9);
    await settle(tester);
    expect(island, findsNothing);
    await go(tester, 'files');
    expect(island, findsOne);
    expect(tester.getRect(panes), panesAt);
    expect(toggleEnabled(tester), isTrue);
  }, variant: desktopDensity);

  testWidgets("the notes' tabs stay where they are around every page", (
    tester,
  ) async {
    await pumpWide(tester);
    await tester.tap(noteRow('alpha.md'));
    await settle(tester);
    final add = find.byKey(const Key('tab-new'));
    final at = tester.getTopLeft(add);
    for (final page in ['home', 'todo', 'journal', 'files']) {
      await go(tester, page);
      expect(tester.getTopLeft(add), at, reason: page);
    }
  }, variant: desktopDensity);

  testWidgets('the choice to hide the column is remembered, and applies '
      'again at the next place with one', (tester) async {
    await pumpWide(tester);
    await tester.tap(toggle);
    await settle(tester);
    expect(island, findsNothing);

    await go(tester, 'home');
    expect(toggleEnabled(tester), isFalse);
    await go(tester, 'todo');
    expect(toggleEnabled(tester), isTrue);
    expect(todoHeader, findsNothing, reason: 'hidden, as it was left');

    await tester.tap(toggle);
    await settle(tester);
    expect(todoHeader, findsOne);
    await go(tester, 'home');
    await go(tester, 'files');
    expect(treeHeader, findsOne, reason: 'shown, as it was left');
  }, variant: desktopDensity);

  testWidgets('pressing the active Todo shows or hides its column, as F9 '
      'does', (tester) async {
    await pumpWide(tester);
    await go(tester, 'todo');
    expect(todoHeader, findsOne);

    await go(tester, 'todo');
    expect(todoHeader, findsNothing);
    expect(place(tester), ShellTab.todo, reason: 'still on Todo');
    await go(tester, 'todo');
    expect(todoHeader, findsOne);

    await tester.sendKeyEvent(LogicalKeyboardKey.f9);
    await settle(tester);
    expect(todoHeader, findsNothing);
    await tester.sendKeyEvent(LogicalKeyboardKey.f9);
    await settle(tester);
    expect(todoHeader, findsOne);
  }, variant: desktopDensity);

  testWidgets('a row of the Todo column filters the page beside it', (
    tester,
  ) async {
    await pumpWide(tester);
    await go(tester, 'todo');
    expect(find.textContaining('buy bread'), findsOne);

    await tester.tap(find.byKey(const Key('todo-column-+home')));
    await settle(tester);
    expect(find.textContaining('buy bread'), findsNothing);
    expect(find.textContaining('call the bank'), findsOne);
  }, variant: desktopDensity);

  group('going round every place', () {
    /// The widgets whose instance and State a move must keep.
    final kept = <String, Finder>{
      'the tree': find.byType(NoteTree, skipOffstage: false),
      'the notes': find.byType(ShellDetailPane, skipOffstage: false),
      'the Todo column': find.byType(TodoColumn, skipOffstage: false),
      'the Todo page': find.byType(TodoTab, skipOffstage: false),
      'Home': find.byType(HomeScreen, skipOffstage: false),
      'the Journal column': find.byType(JournalColumn, skipOffstage: false),
      'the Journal page': find.byType(JournalDayPage, skipOffstage: false),
      'the search': find.byType(SearchScreen, skipOffstage: false),
    };

    Future<void> visitAll(WidgetTester tester) async {
      await tester.tap(noteRow('alpha.md'));
      await settle(tester);
      for (final name in ['search', 'todo', 'home', 'journal', 'files']) {
        await go(tester, name);
      }
    }

    testWidgets('keeps every page and column mounted once, in its State', (
      tester,
    ) async {
      await pumpWide(tester);
      await visitAll(tester);
      for (final MapEntry(:key, value: finder) in kept.entries) {
        expect(finder, findsOne, reason: '$key is mounted, and once');
      }
      final mounted = {
        for (final MapEntry(:key, value: finder) in kept.entries)
          key: tester.element(finder),
      };
      final note = tester.state(find.byType(NoteView, skipOffstage: false));
      final tabs = tester.getRect(find.byKey(const Key('note-tab-0')));

      for (final name in ['todo', 'home', 'journal', 'search', 'files']) {
        await go(tester, name);
        for (final MapEntry(:key, value: finder) in kept.entries) {
          expect(finder, findsOne, reason: '$name: $key');
          expect(
            tester.element(finder),
            same(mounted[key]),
            reason: '$name: $key',
          );
        }
      }
      // The notes' tabs are where they were, the note the one it was.
      expect(tester.state(find.byType(NoteView)), same(note));
      expect(tester.getRect(find.byKey(const Key('note-tab-0'))), tabs);
      expect(controller.workspace.activePath, 'alpha.md');
    }, variant: desktopDensity);

    testWidgets('builds none of them again: their widgets are the instances '
        'they were', (tester) async {
      await pumpWide(tester);
      await visitAll(tester);
      final built = {
        for (final MapEntry(:key, value: finder) in kept.entries)
          key: tester.widget(finder),
      };

      for (final name in ['todo', 'home', 'journal', 'search', 'files']) {
        await go(tester, name);
        for (final MapEntry(:key, value: finder) in kept.entries) {
          expect(
            tester.widget(finder),
            same(built[key]),
            reason: '$name: $key was built again',
          );
        }
      }
    }, variant: desktopDensity);

    testWidgets('shows one page, the others hidden and still', (tester) async {
      await pumpWide(tester);
      await visitAll(tester);
      bool hidden(String name) => tester
          .widget<HiddenSlot>(find.byKey(Key('content-pane-$name')))
          .hidden;

      await go(tester, 'todo');
      expect(hidden('todo'), isFalse);
      expect(hidden('home'), isTrue);
      expect(hidden('journal'), isTrue);
      await go(tester, 'journal');
      expect(hidden('todo'), isTrue);
      expect(hidden('journal'), isFalse);
      await go(tester, 'files');
      expect([
        hidden('todo'),
        hidden('home'),
        hidden('journal'),
      ], everyElement(isTrue));
      // A page out of sight is not on a ticker either.
      expect(
        TickerMode.valuesOf(
          tester.element(find.byType(TodoTab, skipOffstage: false)),
        ).enabled,
        isFalse,
      );
    }, variant: desktopDensity);

    testWidgets('the chip closes its page, and the others stay', (
      tester,
    ) async {
      await pumpWide(tester);
      await visitAll(tester);
      await go(tester, 'todo');
      await tester.tap(find.byKey(const Key('content-tab-close-todo')));
      await settle(tester);
      expect(kept['the Todo page'], findsNothing);
      expect(kept['Home'], findsOne);
      expect(kept['the Journal page'], findsOne);
      expect(place(tester), ShellTab.files);
    }, variant: desktopDensity);
  });
}

// A place opened beside the notes (the rail's menu): its page and its chip
// stand in the second pane whatever the place on screen is, and the left
// column, the rail's mark and the first pane's note stay as they were. The
// page is the same State wherever it moves, and no switch of the notes
// builds it again.
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/app.dart';
import 'package:niman/src/library/library_state.dart';
import 'package:niman/src/todo/todo_source.dart';
import 'package:niman/src/ui/hidden_slot.dart';
import 'package:niman/src/ui/home/home_screen.dart';
import 'package:niman/src/ui/note_view.dart';
import 'package:niman/src/ui/rail/shell_rail.dart';
import 'package:niman/src/ui/shell_navigation.dart';
import 'package:niman/src/ui/todo_tab.dart';
import 'package:niman/src/ui/window_controller.dart';
import 'package:niman/src/workspace/workspace.dart';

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

  Future<void> pumpWide(WidgetTester tester, {Size? size}) async {
    await controller.showEveryPlace();
    setSurfaceSize(tester, size ?? const Size(1400, 900));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          librarySessionProvider.overrideWithValue(controller),
          todoSourceFactoryProvider.overrideWithValue(
            (_) => FakeTodoSource(todo: ['call the bank +home']),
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
    await tester.tap(noteRow('alpha.md'));
    await settle(tester);
  }

  Workspace w() => controller.workspace;

  ShellTab railPlace(WidgetTester tester) =>
      tester.widget<ShellRail>(find.byType(ShellRail)).current;

  Future<void> railMenu(WidgetTester tester, String place) async {
    await tester.tapAt(
      tester.getCenter(find.byKey(Key('rail-$place'))),
      buttons: kSecondaryMouseButton,
    );
    await settle(tester);
  }

  Future<void> openBeside(WidgetTester tester, String place) async {
    await railMenu(tester, place);
    await tester.tap(find.byKey(const Key('rail-menu-beside')));
    await settle(tester);
  }

  final todoPage = find.byType(TodoTab);
  final treeHeader = find.byKey(const Key('tree-header'));
  final secondRow = find.byKey(const Key('pane-tabs-1'));

  Rect panesRect(WidgetTester tester) =>
      tester.getRect(find.byKey(const Key('panes-island')));

  testWidgets('puts the page in a pane split off to the right, and moves '
      'nothing else', (tester) async {
    await pumpWide(tester);
    final note = tester.state(find.byType(NoteView));
    final tabAt = tester.getRect(find.byKey(const Key('note-tab-0')));
    final railAt = railPlace(tester);

    await openBeside(tester, 'todo');

    expect(w().isSplit, isTrue);
    expect(w().focused, 0, reason: 'the notes keep the focus');
    expect(todoPage.hitTestable(), findsOne);
    expect(
      tester.getRect(todoPage).left,
      greaterThan(panesRect(tester).center.dx - 1),
      reason: 'in the right half',
    );
    expect(railPlace(tester), railAt, reason: 'the rail marks what it did');
    expect(treeHeader, findsOne, reason: 'the notes column stays');
    expect(tester.state(find.byType(NoteView)), same(note));
    expect(w().panes[0].tabs.single.path, 'alpha.md');
    expect(w().panes[1].isEmpty, isTrue);
    expect(
      tester.getRect(find.byKey(const Key('content-tab-todo'))).left,
      greaterThan(tester.getRect(secondRow).left - 1),
      reason: 'its chip is in the second pane row',
    );
    // The first pane's tab did not move.
    expect(
      tester.getRect(find.byKey(const Key('note-tab-0'))).left,
      tabAt.left,
    );
  }, variant: desktopDensity);

  testWidgets('the menu of a place offers Open beside only to the places with '
      'a page, and none to Settings and the trash', (tester) async {
    await pumpWide(tester);
    for (final place in ['home', 'todo', 'journal', 'shelf']) {
      await railMenu(tester, place);
      expect(find.byKey(const Key('rail-menu-open')), findsOne, reason: place);
      expect(
        find.byKey(const Key('rail-menu-beside')),
        findsOne,
        reason: place,
      );
      expect(find.byKey(const Key('rail-menu-hide')), findsOne, reason: place);
      await tester.tapAt(const Offset(700, 450));
      await settle(tester);
    }
    for (final place in ['files', 'study', 'search']) {
      await railMenu(tester, place);
      expect(find.byKey(const Key('rail-menu-open')), findsOne, reason: place);
      expect(find.byKey(const Key('rail-menu-beside')), findsNothing);
      expect(find.byKey(const Key('rail-menu-hide')), findsOne, reason: place);
      await tester.tapAt(const Offset(700, 450));
      await settle(tester);
    }
    for (final item in ['settings', 'trash']) {
      await railMenu(tester, item);
      expect(find.byKey(const Key('rail-menu-open')), findsNothing);
    }
  }, variant: desktopDensity);

  testWidgets('a long press opens the same menu', (tester) async {
    await pumpWide(tester);
    await tester.longPress(find.byKey(const Key('rail-todo')));
    await settle(tester);
    expect(find.byKey(const Key('rail-menu-beside')), findsOne);
  }, variant: desktopDensity);

  testWidgets('is the same State while the first pane switches notes, and is '
      'never built again', (tester) async {
    await pumpWide(tester);
    await openBeside(tester, 'todo');
    final state = tester.state(todoPage);
    final widget = tester.widget(todoPage);

    await tester.tap(noteRow('beta.md'));
    await settle(tester);
    expect(w().panes[0].tabs.single.path, 'beta.md');
    await tester.tap(find.byKey(const Key('note-tab-0')));
    await settle(tester);
    await tester.tap(noteRow('alpha.md'));
    await settle(tester);

    expect(tester.state(todoPage), same(state));
    expect(tester.widget(todoPage), same(widget));
  }, variant: desktopDensity);

  testWidgets('the rail item of the place beside makes it the place: the '
      'column shows, the page stays where it is', (tester) async {
    await pumpWide(tester);
    await openBeside(tester, 'todo');
    final state = tester.state(todoPage);
    final at = tester.getRect(todoPage);

    await tester.tap(find.byKey(const Key('rail-todo')));
    await settle(tester);

    expect(railPlace(tester), ShellTab.todo);
    expect(find.byKey(const Key('todo-header')), findsOne);
    expect(todoPage, findsOne, reason: 'not mounted twice');
    expect(tester.state(todoPage), same(state));
    expect(tester.getRect(todoPage), at);
    expect(w().panes[0].tabs.single.path, 'alpha.md');
    expect(w().focused, 0);

    await tester.tap(find.byKey(const Key('rail-files')));
    await settle(tester);
    expect(railPlace(tester), ShellTab.files);
    expect(
      todoPage.hitTestable(),
      findsOne,
      reason: 'beside, whatever the tab',
    );
    expect(tester.state(todoPage), same(state));
  }, variant: desktopDensity);

  testWidgets('another place opened with the first pane focused covers that '
      'pane and leaves the page beside', (tester) async {
    await pumpWide(tester);
    await openBeside(tester, 'todo');

    await tester.tap(find.byKey(const Key('rail-home')));
    await settle(tester);

    expect(find.byType(HomeScreen).hitTestable(), findsOne);
    expect(todoPage.hitTestable(), findsOne);
    expect(
      tester.getRect(find.byType(HomeScreen)).right,
      lessThan(tester.getRect(todoPage).left + 1),
    );
    expect(
      find.byKey(const Key('content-tab-home')),
      findsOne,
      reason: 'each page has its chip',
    );
    expect(find.byKey(const Key('content-tab-todo')), findsOne);
  }, variant: desktopDensity);

  testWidgets('another place opened with the second pane focused takes its '
      'place there', (tester) async {
    await pumpWide(tester);
    await openBeside(tester, 'todo');
    await tester.tapAt(tester.getCenter(todoPage));
    await settle(tester);
    expect(w().focused, 1);

    await tester.tap(find.byKey(const Key('rail-home')));
    await settle(tester);

    expect(find.byType(HomeScreen).hitTestable(), findsOne);
    expect(todoPage.hitTestable(), findsNothing);
    expect(find.byKey(const Key('content-tab-todo')), findsNothing);
    expect(
      tester.getRect(find.byType(HomeScreen)).left,
      greaterThan(panesRect(tester).center.dx - 1),
    );
  }, variant: desktopDensity);

  testWidgets('a place pinned in the second pane gives it up to one opened '
      'beside, and the notes take the rail when it was on screen', (
    tester,
  ) async {
    await pumpWide(tester);
    await tester.tapAt(
      tester.getCenter(noteRow('beta.md')),
      buttons: kSecondaryButton,
    );
    await settle(tester);
    await tester.tap(find.byKey(const Key('menu-open-beside')));
    await settle(tester);
    expect(w().isSplit, isTrue);
    expect(w().focused, 1);
    await tester.tap(find.byKey(const Key('rail-todo')));
    await settle(tester);
    expect(railPlace(tester), ShellTab.todo);

    await openBeside(tester, 'home');

    expect(find.byType(HomeScreen).hitTestable(), findsOne);
    expect(todoPage.hitTestable(), findsNothing);
    expect(find.byKey(const Key('content-tab-todo')), findsNothing);
    expect(railPlace(tester), ShellTab.files);
    expect(
      w().panes[0].active,
      isNotNull,
      reason: 'the first pane keeps a note',
    );
  }, variant: desktopDensity);

  testWidgets('two places beside: the last replaces the former', (
    tester,
  ) async {
    await pumpWide(tester);
    await openBeside(tester, 'todo');
    await openBeside(tester, 'home');
    expect(find.byType(HomeScreen).hitTestable(), findsOne);
    expect(todoPage.hitTestable(), findsNothing);
    expect(find.byKey(const Key('content-tab-todo')), findsNothing);
    expect(find.byKey(const Key('content-tab-home')), findsOne);
  }, variant: desktopDensity);

  testWidgets('a note opened with the second pane focused opens in the first '
      'and the page stays', (tester) async {
    await pumpWide(tester);
    await openBeside(tester, 'todo');
    await tester.tapAt(tester.getCenter(todoPage));
    await settle(tester);
    expect(w().focused, 1);

    await tester.tap(noteRow('beta.md'));
    await settle(tester);

    expect(w().panes[0].tabs.map((t) => t.path), contains('beta.md'));
    expect(w().panes[0].activeTab?.path, 'beta.md');
    expect(w().panes[1].isEmpty, isTrue);
    expect(todoPage.hitTestable(), findsOne);
    expect(w().focused, 0);
  }, variant: desktopDensity);

  testWidgets("the chip's ✕ gives the pane back, and the split closes with "
      'it', (tester) async {
    await pumpWide(tester);
    await openBeside(tester, 'todo');

    await tester.tap(find.byKey(const Key('content-tab-close-todo')));
    await settle(tester);

    expect(todoPage, findsNothing);
    expect(w().isSplit, isFalse);
    expect(w().panes.single.tabs.single.path, 'alpha.md');
    expect(find.byKey(const Key('note-tab-0')), findsOne);
  }, variant: desktopDensity);

  testWidgets('a note moved into the second pane takes it from the page, '
      'whose chip stays and shows it again; closed, it leaves the pane to '
      'the note', (tester) async {
    await pumpWide(tester);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.tap(noteRow('beta.md'));
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await settle(tester);
    await openBeside(tester, 'todo');
    expect(todoPage.hitTestable(), findsOne);

    await tester.tapAt(
      tester.getCenter(find.byKey(const Key('note-tab-1'))),
      buttons: kSecondaryMouseButton,
    );
    await settle(tester);
    await tester.tap(find.byKey(const Key('tab-menu-move')));
    await settle(tester);

    expect(w().panes[1].tabs.map((t) => t.path), ['beta.md']);
    expect(todoPage.hitTestable(), findsNothing, reason: 'the note shows');
    expect(find.byKey(const Key('content-tab-todo')), findsOne);

    await tester.tap(find.byKey(const Key('content-tab-todo')));
    await settle(tester);
    expect(todoPage.hitTestable(), findsOne);

    await tester.tap(find.byKey(const Key('content-tab-close-todo')));
    await settle(tester);
    expect(todoPage, findsNothing);
    expect(w().isSplit, isTrue, reason: 'the pane held a note');
    expect(w().panes[1].activeTab?.path, 'beta.md');
  }, variant: desktopDensity);

  testWidgets('what is saved is what it would be without the page', (
    tester,
  ) async {
    await pumpWide(tester);
    await openBeside(tester, 'todo');
    expect(w().isSplit, isTrue);
    final saved = Workspace.fromJson(w().toJson());
    expect(saved.isSplit, isFalse);
    expect(saved.tabs.map((t) => t.path), ['alpha.md']);
  }, variant: desktopDensity);

  testWidgets('a narrow window and back: nothing lost, nothing twice', (
    tester,
  ) async {
    await pumpWide(tester);
    await openBeside(tester, 'todo');
    setSurfaceSize(tester, const Size(420, 900));
    await tester.pump();
    await settle(tester);
    expect(tester.takeException(), isNull);
    expect(w().tabs.map((t) => t.path), ['alpha.md']);

    setSurfaceSize(tester, const Size(1400, 900));
    await tester.pump();
    await settle(tester);
    expect(tester.takeException(), isNull);
    expect(w().isSplit, isTrue);
    expect(todoPage, findsOne);
    expect(todoPage.hitTestable(), findsOne);
  }, variant: desktopDensity);

  testWidgets('hidden under another place on screen, a page beside does no '
      'work; shown, it is live', (tester) async {
    await pumpWide(tester);
    await openBeside(tester, 'home');
    final slot = find.byKey(const Key('content-pane-home'));
    expect(tester.widget<HiddenSlot>(slot).hidden, isFalse);
    expect(
      TickerMode.valuesOf(tester.element(find.byType(HomeScreen))).enabled,
      isTrue,
    );
  }, variant: desktopDensity);

  testWidgets('Back closes the page when its pane has the focus, and leaves '
      'it alone when the notes have', (tester) async {
    await pumpWide(tester);
    await openBeside(tester, 'todo');
    expect(await tester.binding.handlePopRoute(), isTrue);
    await settle(tester);
    expect(todoPage.hitTestable(), findsOne, reason: 'it closed the note');
    expect(w().panes[0].isEmpty, isTrue);

    await tester.tapAt(tester.getCenter(todoPage));
    await settle(tester);
    expect(await tester.binding.handlePopRoute(), isTrue);
    await settle(tester);
    expect(todoPage, findsNothing);
  }, variant: desktopDensity);

  testWidgets('Ctrl+W closes it from its pane', (tester) async {
    await pumpWide(tester);
    await openBeside(tester, 'todo');
    await tester.tapAt(tester.getCenter(todoPage));
    await settle(tester);
    await sendWithModifiers(tester, LogicalKeyboardKey.keyW, [
      LogicalKeyboardKey.controlLeft,
    ]);
    await settle(tester);
    expect(todoPage, findsNothing);
    expect(w().isSplit, isFalse);
  }, variant: desktopDensity);

  testWidgets('Zen keeps its State for the way back', (tester) async {
    await pumpWide(tester);
    await openBeside(tester, 'todo');
    final state = tester.state(todoPage);
    await tester.sendKeyEvent(LogicalKeyboardKey.f11);
    await settle(tester);
    expect(tester.takeException(), isNull);
    await tester.sendKeyEvent(LogicalKeyboardKey.f11);
    await settle(tester);
    expect(todoPage.hitTestable(), findsOne);
    expect(tester.state(todoPage), same(state));
  }, variant: desktopDensity);
}

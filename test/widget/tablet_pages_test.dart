// #1266: on a tablet Home and Todo are pages that want the width: the left
// island steps aside while one shows. Home has no column, and the sidebar's
// toggle stays, disabled; Todo has its own, which the toggle lays over the
// page. A note opened from the tree takes the pane back, the tree beside it
// again.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/ui/home/home_screen.dart';
import 'package:niman/src/ui/note_view.dart';

import '../fakes/fake_library_session.dart';
import '../fakes/fake_todo_source.dart';
import '../fakes/shell_harness.dart';
import '../fakes/tablet_shell.dart';

void main() {
  late FakeLibrarySession controller;
  late FakeFilePicker filePicker;

  setUp(() {
    controller = FakeLibrarySession();
    filePicker = useFakeFilePicker();
  });

  Finder treeOnScreen() => noteTree().hitTestable();
  final toggle = find.byKey(const Key('tabs-toggle-sidebar'));
  final todoHeader = find.byKey(const Key('todo-header'));
  final scrim = find.byKey(const Key('tree-scrim'));

  Future<void> pump(WidgetTester tester, {Size size = tabletLandscape}) =>
      pumpTabletShell(
        tester,
        controller: controller,
        filePicker: filePicker,
        size: size,
        todo: FakeTodoSource(todo: ['call the bank +home', 'buy bread @shop']),
      );

  testWidgets('home takes the width and has no column to lay over it', (
    tester,
  ) async {
    await pump(tester);
    expect(treeOnScreen(), findsOne, reason: 'landscape: beside');

    await tester.tap(find.byKey(const Key('rail-home')));
    await settle(tester);
    expect(find.byKey(const Key('content-tab-home')), findsOne);
    expect(find.byType(HomeScreen), findsOne);
    expect(treeOnScreen(), findsNothing);

    // The toggle is there and does nothing.
    expect(tester.widget<IconButton>(toggle).onPressed, isNull);
    await tester.tap(toggle, warnIfMissed: false);
    await settle(tester);
    expect(treeOnScreen(), findsNothing);
    expect(scrim, findsNothing);

    await tester.tap(find.byKey(const Key('rail-files')));
    await settle(tester);
    expect(treeOnScreen(), findsOne);
    expect(tester.widget<IconButton>(toggle).onPressed, isNotNull);
  }, variant: tabletPlatform);

  testWidgets('todo takes the width, the toggle lays its column over it', (
    tester,
  ) async {
    await pump(tester);

    await tester.tap(find.byKey(const Key('rail-todo')));
    await settle(tester);
    expect(find.byKey(const Key('content-tab-todo')), findsOne);
    expect(treeOnScreen(), findsNothing);
    expect(todoHeader, findsNothing, reason: 'closed until asked for');

    await tester.tap(toggle);
    await settle(tester);
    expect(todoHeader.hitTestable(), findsOne);
    expect(scrim, findsOne);
    expect(treeOnScreen(), findsNothing, reason: 'the place has its own');
    expect(find.byKey(const Key('todo-column-+home')), findsOne);

    // A row picked sets the list's filter and lets the page be.
    await tester.tap(find.byKey(const Key('todo-column-@shop')));
    await settle(tester);
    expect(todoHeader.hitTestable(), findsNothing);
    expect(scrim, findsNothing);
    expect(find.textContaining('buy bread'), findsOne);
    expect(find.textContaining('call the bank'), findsNothing);

    // The notes' tree is where the notes are, and a note opened from it
    // takes the pane back, the tree beside it again.
    await tester.tap(find.byKey(const Key('rail-files')));
    await settle(tester);
    await tester.tap(noteRow('alpha.md'));
    await settle(tester);
    expect(find.byType(NoteView), findsOne);
    expect(treeOnScreen(), findsOne, reason: 'beside the note again');
    expect(scrim, findsNothing);
    expect(tester.takeException(), isNull);
  }, variant: tabletPlatform);

  testWidgets('held upright, the place has its column over the panes', (
    tester,
  ) async {
    await pump(tester, size: tabletPortrait);
    expect(todoHeader, findsNothing);

    await tester.tap(find.byKey(const Key('rail-todo')));
    await settle(tester);
    // The page is not covered by what it has no use for.
    expect(scrim, findsNothing);

    await tester.tap(toggle);
    await settle(tester);
    expect(todoHeader.hitTestable(), findsOne);
    expect(scrim, findsOne);
    expect(tester.widget<IconButton>(toggle).isSelected, isTrue);

    await tester.tapAt(tester.getRect(scrim).centerRight - const Offset(8, 0));
    await settle(tester);
    expect(todoHeader.hitTestable(), findsNothing);

    // Home has none: the toggle is there, disabled.
    await tester.tap(find.byKey(const Key('rail-home')));
    await settle(tester);
    expect(tester.widget<IconButton>(toggle).onPressed, isNull);
  }, variant: tabletPlatform);
}

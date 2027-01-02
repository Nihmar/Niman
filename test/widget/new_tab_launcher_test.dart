// #1133, #1134: the tab row's `+` opens a new tab with no note in it, and
// the pane's launcher shows there; the note opened next fills it. While the
// library keeps a journal, the launcher opens today's entry too.
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/app.dart';
import 'package:niman/src/core/settings/features.dart';
import 'package:niman/src/core/settings/library_features.dart';
import 'package:niman/src/library/library_state.dart';
import 'package:niman/src/todo/todo_source.dart';
import 'package:niman/src/ui/app_shortcuts.dart';
import 'package:niman/src/ui/key_map.dart';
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

  /// A tablet's shell with alpha and beta open, beta showing.
  Future<void> pumpShell(
    WidgetTester tester, {
    Size size = const Size(1280, 800),
  }) async {
    setSurfaceSize(tester, size);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          librarySessionProvider.overrideWithValue(controller),
          todoSourceFactoryProvider.overrideWithValue((_) => FakeTodoSource()),
          // No title bar of the app's own: a tablet's.
          windowControllerProvider.overrideWithValue(FakeWindowController()),
        ],
        child: const NimanApp(),
      ),
    );
    await tester.pump();
    await openLibrary(tester, filePicker);
    for (final name in ['alpha', 'beta', 'gamma']) {
      await controller.createNote(parentPath: '', name: name);
    }
    await settle(tester);
    await tester.tap(noteRow('alpha.md'));
    await settle(tester);
    await tester.tap(noteRow('beta.md'), buttons: kMiddleMouseButton);
    await settle(tester);
  }

  final launcher = find.byKey(const Key('launcher-new-note'));
  final todayEntry = find.byKey(const Key('launcher-today'));

  Future<void> setJournal({required bool on}) => controller.setFeatures(
    const Features().withSwitch(LibraryFeature.journal, on: on),
  );

  testWidgets('`+` opens a new tab with the launcher; a note fills it', (
    tester,
  ) async {
    await pumpShell(tester);
    expect(launcher, findsNothing);

    await tester.tap(find.byKey(const Key('tab-new')));
    await settle(tester);
    expect(launcher, findsOne);
    expect(find.text('New tab'), findsOne);
    expect(controller.workspace.activePath, isNull);
    expect(controller.workspace.focusedPane.tabs, hasLength(3));
    expect(controller.workspace.tabs, hasLength(2), reason: 'no note in it');

    await tester.tap(noteRow('gamma.md'));
    await settle(tester);
    expect(launcher, findsNothing);
    expect(find.text('New tab'), findsNothing);
    expect(controller.workspace.activePath, 'gamma.md');
    expect(
      [for (final tab in controller.workspace.tabs) tab.path],
      ['alpha.md', 'beta.md', 'gamma.md'],
    );
  });

  testWidgets('`+` again shows the new tab the pane has', (tester) async {
    await pumpShell(tester);
    await tester.tap(find.byKey(const Key('tab-new')));
    await settle(tester);
    // A row this narrow scrolls to the new tab.
    await tester.ensureVisible(find.byKey(const Key('note-tab-0')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('note-tab-0')));
    await settle(tester);
    expect(launcher, findsNothing);

    await tester.tap(find.byKey(const Key('tab-new')));
    await settle(tester);
    expect(launcher, findsOne);
    expect(controller.workspace.focusedPane.tabs, hasLength(3));
  });

  testWidgets('the launcher lists the notes shown last, and opens them', (
    tester,
  ) async {
    await pumpShell(tester);
    await tester.tap(find.byKey(const Key('tab-new')));
    await settle(tester);
    // The latest first: beta, then alpha.
    expect(
      find.descendant(
        of: find.byKey(const Key('launcher-recent-0')),
        matching: find.text('beta'),
      ),
      findsOne,
    );
    await tester.tap(find.byKey(const Key('launcher-recent-1')));
    await settle(tester);
    expect(controller.workspace.activePath, 'alpha.md');
  });

  testWidgets('a new note named from the launcher fills the new tab', (
    tester,
  ) async {
    await pumpShell(tester);
    await tester.tap(find.byKey(const Key('tab-new')));
    await settle(tester);
    await tester.tap(launcher);
    await settle(tester);
    await tester.enterText(find.byType(TextField).last, 'delta');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await settle(tester);
    expect(controller.workspace.activePath, 'delta.md');
    expect(controller.workspace.tabs, hasLength(3));
  });

  testWidgets("a pointer's launcher is a list that names its keys, with the "
      'command palette in it', (tester) async {
    await pumpShell(tester);
    await tester.tap(find.byKey(const Key('tab-new')));
    await settle(tester);
    expect(find.byType(OutlinedButton), findsNothing);
    expect(
      find.descendant(
        of: launcher,
        matching: find.text(
          describeActivator(
            AppKeyMap.current.value.bindingOf(AppCommand.newNote)!,
          ),
        ),
      ),
      findsOne,
    );
    expect(tester.getSize(launcher).height, lessThan(40));
    await tester.tap(find.byKey(const Key('launcher-commands')));
    await settle(tester);
    expect(find.byKey(const Key('command-palette')), findsOne);
  }, variant: desktopDensity);

  testWidgets("today's entry stands between the template and the picker, and "
      'fills the new tab', (tester) async {
    await pumpShell(tester);
    await tester.tap(find.byKey(const Key('tab-new')));
    await settle(tester);
    double top(Finder finder) => tester.getTopLeft(finder).dy;
    expect(
      top(todayEntry),
      greaterThan(top(find.byKey(const Key('launcher-template')))),
    );
    expect(
      top(todayEntry),
      lessThan(top(find.byKey(const Key('launcher-go-to-note')))),
    );

    await tester.tap(todayEntry);
    await settle(tester);
    expect(controller.workspace.activePath, startsWith('Journal/'));
    expect(controller.workspace.focusedPane.tabs, hasLength(3));
    expect(controller.workspace.tabs, hasLength(3));
  });

  testWidgets("the journal's switch takes the button away and brings it back", (
    tester,
  ) async {
    await pumpShell(tester);
    await setJournal(on: false);
    await tester.tap(find.byKey(const Key('tab-new')));
    await settle(tester);
    expect(launcher, findsOne);
    expect(todayEntry, findsNothing);

    // Under the launcher already on screen.
    await setJournal(on: true);
    await settle(tester);
    expect(todayEntry, findsOne);

    await setJournal(on: false);
    await settle(tester);
    expect(todayEntry, findsNothing);
  });

  testWidgets("today's entry opens in the pane whose launcher was asked", (
    tester,
  ) async {
    // Two panes beside the tree and the dock: the strip is narrow.
    await pumpShell(tester, size: const Size(1280, 900));
    // Split right: beta goes to the second pane, which gets a new tab.
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.backslash);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await settle(tester);
    await tester.tap(find.byKey(const Key('tab-new')).last);
    await settle(tester);
    // The focus goes back to the first pane.
    final divider = tester.getRect(find.byKey(const Key('pane-divider')));
    await tester.tapAt(Offset(divider.left - 60, 400));
    await settle(tester);
    expect(controller.workspace.focused, 0);

    await tester.tap(todayEntry);
    await settle(tester);
    expect(controller.workspace.focused, 1);
    expect(controller.workspace.activePath, startsWith('Journal/'));
    expect(
      [for (final tab in controller.workspace.panes[0].tabs) tab.path],
      ['alpha.md'],
    );
  });

  testWidgets("Back closes the new tab, as it does a note's", (tester) async {
    await pumpShell(tester);
    await tester.tap(find.byKey(const Key('tab-new')));
    await settle(tester);

    expect(await tester.binding.handlePopRoute(), isTrue);
    await settle(tester);
    expect(launcher, findsNothing);
    expect(controller.workspace.focusedPane.tabs, hasLength(2));
  });

  testWidgets('the back arrow on the new tab shows the note it left', (
    tester,
  ) async {
    await pumpShell(tester);
    await tester.tap(find.byKey(const Key('tab-new')));
    await settle(tester);

    await tester.tap(find.byKey(const Key('tabs-back')));
    await settle(tester);
    expect(controller.workspace.activePath, 'beta.md');
  });

  testWidgets('a note gone from disk leaves the launcher', (tester) async {
    await pumpShell(tester);
    // alpha's tab stays, flagged; the history lets the note go.
    controller.addRemoval({'alpha.md'});
    await settle(tester);
    await tester.tap(find.byKey(const Key('tab-new')));
    await settle(tester);
    expect(
      find.descendant(
        of: find.byKey(const Key('launcher-recent-0')),
        matching: find.text('beta'),
      ),
      findsOne,
    );
    expect(find.byKey(const Key('launcher-recent-1')), findsNothing);
  });
}

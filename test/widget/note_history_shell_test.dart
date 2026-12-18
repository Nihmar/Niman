// #700: back and forward through the notes shown — Alt+Left and
// Alt+Right, and the mouse's side buttons on a desktop. One history for
// the window; a note closed since opens again in a tab of its own, one
// deleted since is skipped.
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/app.dart';
import 'package:niman/src/library/library_state.dart';
import 'package:niman/src/todo/todo_source.dart';
import 'package:niman/src/ui/note_history_arrows.dart';
import 'package:niman/src/ui/shell_note_history.dart';
import 'package:niman/src/ui/shell_workspace.dart';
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

  Future<void> pumpShell(WidgetTester tester) async {
    setSurfaceSize(tester, const Size(1400, 900));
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
    for (final name in ['alpha', 'beta', 'gamma']) {
      await controller.createNote(parentPath: '', name: name);
    }
    await settle(tester);
  }

  String? shown() => controller.workspace.activePath;
  List<String> tabs() => controller.workspace.tabs.map((t) => t.path).toList();

  Future<void> show(WidgetTester tester, String name) async {
    await tester.tap(noteRow(name));
    await settle(tester);
  }

  Future<void> alt(WidgetTester tester, LogicalKeyboardKey key) async {
    await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
    await tester.sendKeyEvent(key);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
    await settle(tester);
  }

  Future<void> mouse(WidgetTester tester, int button) async {
    final gesture = await tester.createGesture(
      kind: PointerDeviceKind.mouse,
      buttons: button,
    );
    await gesture.down(tester.getCenter(find.byKey(const Key('title-bar'))));
    await gesture.up();
    await settle(tester);
  }

  testWidgets('Alt+Left and Alt+Right go back and forward', (tester) async {
    await pumpShell(tester);
    await show(tester, 'alpha.md');
    await show(tester, 'beta.md');
    await show(tester, 'gamma.md');

    await alt(tester, LogicalKeyboardKey.arrowLeft);
    expect(shown(), 'beta.md');
    await alt(tester, LogicalKeyboardKey.arrowLeft);
    expect(shown(), 'alpha.md');
    await alt(tester, LogicalKeyboardKey.arrowRight);
    expect(shown(), 'beta.md');
  });

  testWidgets("the mouse's side buttons go back and forward", (tester) async {
    await pumpShell(tester);
    await show(tester, 'alpha.md');
    await show(tester, 'beta.md');

    await mouse(tester, kBackMouseButton);
    expect(shown(), 'alpha.md');
    await mouse(tester, kForwardMouseButton);
    expect(shown(), 'beta.md');
  });

  testWidgets('a note closed since opens again in the showing tab (#1076)', (
    tester,
  ) async {
    await pumpShell(tester);
    // A click shows a note in the tab on screen: alpha is closed by it.
    await show(tester, 'alpha.md');
    await show(tester, 'beta.md');
    await show(tester, 'gamma.md');
    expect(tabs(), ['gamma.md']);

    // Back replaces the showing tab, as a page does in a browser: it adds
    // no tabs, however far it goes.
    await alt(tester, LogicalKeyboardKey.arrowLeft);
    expect(shown(), 'beta.md');
    expect(tabs(), ['beta.md']);
    await alt(tester, LogicalKeyboardKey.arrowLeft);
    expect(shown(), 'alpha.md');
    expect(tabs(), ['alpha.md']);

    await alt(tester, LogicalKeyboardKey.arrowRight);
    expect(shown(), 'beta.md');
    expect(tabs(), ['beta.md']);
  });

  testWidgets('a note still open shows its tab', (tester) async {
    await pumpShell(tester);
    await show(tester, 'alpha.md');
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.tap(noteRow('beta.md'));
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await settle(tester);
    expect(tabs(), ['alpha.md', 'beta.md']);

    await alt(tester, LogicalKeyboardKey.arrowLeft);
    expect(shown(), 'alpha.md');
    expect(tabs(), hasLength(2));
  });

  testWidgets("a phone's keyboard goes back too", (tester) async {
    await pumpShell(tester);
    setSurfaceSize(tester, const Size(400, 800));
    await settle(tester);
    await show(tester, 'alpha.md');
    // The system's Back: the note leaves the screen, the tree is back.
    await tester.binding.handlePopRoute();
    await settle(tester);
    await show(tester, 'beta.md');
    expect(shown(), 'beta.md');

    await alt(tester, LogicalKeyboardKey.arrowLeft);
    expect(shown(), 'alpha.md');
  });

  testWidgets('a note deleted since is stepped over', (tester) async {
    await pumpShell(tester);
    await show(tester, 'alpha.md');
    await show(tester, 'beta.md');
    await show(tester, 'gamma.md');
    await controller.delete('beta.md');
    await settle(tester);

    await alt(tester, LogicalKeyboardKey.arrowLeft);
    expect(shown(), 'alpha.md');
  });

  // The arrows of the title bar, beside the sidebar's toggle.
  group('the title bar arrows', () {
    final back = find.byKey(const Key('title-back'));
    final forward = find.byKey(const Key('title-forward'));
    bool enabled(WidgetTester tester, Finder arrow) =>
        tester.widget<IconButton>(arrow).onPressed != null;

    testWidgets('step through the notes and say where there is nowhere to go', (
      tester,
    ) async {
      await pumpShell(tester);
      expect(enabled(tester, back), isFalse);
      expect(enabled(tester, forward), isFalse);

      await show(tester, 'alpha.md');
      await show(tester, 'beta.md');
      expect(enabled(tester, back), isTrue);
      expect(enabled(tester, forward), isFalse);

      await tester.tap(back);
      await settle(tester);
      expect(shown(), 'alpha.md');
      expect(enabled(tester, back), isFalse);
      expect(enabled(tester, forward), isTrue);

      await tester.tap(forward);
      await settle(tester);
      expect(shown(), 'beta.md');
    });

    testWidgets('sit beside the toggle and keep their place as notes open', (
      tester,
    ) async {
      await pumpShell(tester);
      final toggle = tester.getRect(find.byKey(const Key('toggle-sidebar')));
      final before = tester.getRect(back);
      expect(before.left, closeTo(toggle.right, 0.5));
      expect(tester.getRect(forward).left, closeTo(before.right, 0.5));

      await show(tester, 'alpha.md');
      await show(tester, 'beta.md');
      await show(tester, 'gamma.md');
      expect(tester.getRect(back), before);
      expect(tester.getRect(forward).left, closeTo(before.right, 0.5));
    });

    testWidgets('carry the keys they run on in their tooltips', (tester) async {
      await pumpShell(tester);
      expect(tester.widget<IconButton>(back).tooltip, contains('Alt+Left'));
      expect(tester.widget<IconButton>(forward).tooltip, contains('Alt+Right'));
    });

    testWidgets('stay where they are as the history moves, state and all', (
      tester,
    ) async {
      await pumpShell(tester);
      await show(tester, 'alpha.md');
      await show(tester, 'beta.md');
      final arrows = tester.state(find.byType(NoteHistoryArrows));

      await alt(tester, LogicalKeyboardKey.arrowLeft);
      expect(enabled(tester, forward), isTrue);
      expect(enabled(tester, back), isFalse);
      expect(tester.state(find.byType(NoteHistoryArrows)), same(arrows));
    });

    testWidgets('follow the history by themselves: nothing above them is built '
        'again', (tester) async {
      final workspace = ShellWorkspace(FakeLibrarySession());
      addTearDown(workspace.dispose);
      final history = NoteHistoryNavigator(
        workspace: workspace,
        missing: (_) async => const {},
        show: workspace.show,
      );
      var builds = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) {
                builds++;
                return NoteHistoryArrows(
                  workspace: workspace,
                  history: history,
                );
              },
            ),
          ),
        ),
      );
      expect(enabled(tester, back), isFalse);
      expect(builds, 1);

      workspace
        ..show('a.md')
        ..show('b.md');
      await tester.pump();
      expect(enabled(tester, back), isTrue);
      expect(enabled(tester, forward), isFalse);

      await tester.tap(back);
      await tester.pump();
      expect(enabled(tester, forward), isTrue);
      expect(builds, 1, reason: 'only the arrows were built again');
      // The workspace saves after its own debounce, on the fake clock.
      await tester.pump(const Duration(seconds: 1));
    });
  });
}

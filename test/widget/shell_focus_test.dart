// The wide window keeps a key on the app's bindings: a control that lets
// the focus go (the preview's eye, a note closing) left it on the route's
// scope, above the shell, where no key reached a binding — until a click
// put it somewhere again. It takes none from what holds the keyboard when the
// window is left, which has it again when the window is back.
import 'dart:io';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/app.dart';
import 'package:niman/src/library/library_state.dart';
import 'package:niman/src/markdown/render/source_view.dart';
import 'package:niman/src/todo/todo_source.dart';
import 'package:niman/src/ui/shelf/shelf_view.dart';
import 'package:niman/src/ui/shell_focus.dart';
import 'package:niman/src/ui/window_controller.dart';
import 'package:path/path.dart' as p;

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

  Future<void> ctrl(WidgetTester tester, LogicalKeyboardKey key) async {
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(key);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await settle(tester);
  }

  /// The wide shell over a library with a folder, Zulu, and the note alpha;
  /// [onDisk] gives the note a file, which its editor needs.
  Future<void> openShell(WidgetTester tester, {bool onDisk = false}) async {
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
    if (onDisk) {
      final dir = Directory.systemTemp.createTempSync('niman_focus_');
      addTearDown(() => dir.deleteSync(recursive: true));
      File(p.join(dir.path, 'alpha.md')).writeAsStringSync('Some words\n');
      await controller.open(dir.path, create: false);
      await settle(tester);
    } else {
      await openLibrary(tester, filePicker);
    }
    await controller.createFolder(parentPath: '', name: 'Zulu');
    await controller.createNote(parentPath: '', name: 'alpha');
    await settle(tester);
  }

  /// Opens alpha and puts the caret in its text.
  Future<MarkdownSourceViewState> writeInAlpha(WidgetTester tester) async {
    await tester.tap(noteRow('alpha.md'));
    await settle(tester);
    final text = find.byType(MarkdownSourceView);
    final reading = Stopwatch()..start();
    while (text.evaluate().isEmpty) {
      expect(reading.elapsed, lessThan(const Duration(minutes: 1)));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 5)),
      );
      await tester.pump();
    }
    await tester.tap(text, kind: PointerDeviceKind.mouse);
    await settle(tester);
    final editor = tester.state<MarkdownSourceViewState>(text);
    expect(editor.focusNode.hasPrimaryFocus, isTrue);
    return editor;
  }

  /// Another window is gone to, [away] happens, and this one is back.
  Future<void> leaveWindow(
    WidgetTester tester, {
    Future<void> Function()? away,
  }) async {
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await settle(tester);
    await away?.call();
    await settle(tester);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await settle(tester);
  }

  testWidgets('after the preview’s eye, the keys still work', (tester) async {
    await openShell(tester);
    await tester.tap(noteRow('alpha.md'));
    await settle(tester);

    await tester.tap(find.byKey(const Key('editor-preview-toggle')));
    await settle(tester);
    await ctrl(tester, LogicalKeyboardKey.keyB);
    expect(noteTree(), findsNothing);

    // And after a note closes.
    await ctrl(tester, LogicalKeyboardKey.keyB);
    await ctrl(tester, LogicalKeyboardKey.keyW);
    await ctrl(tester, LogicalKeyboardKey.keyB);
    expect(noteTree(), findsNothing);
  }, variant: desktopDensity);

  testWidgets('the window left and back, the caret is in the note still', (
    tester,
  ) async {
    await openShell(tester, onDisk: true);
    final editor = await writeInAlpha(tester);
    await leaveWindow(tester);
    expect(editor.focusNode.hasPrimaryFocus, isTrue);
  }, variant: desktopDensity);

  testWidgets('the window left and back, the arrows go on in the tree', (
    tester,
  ) async {
    await openShell(tester);
    await tester.tap(noteRow('Zulu'));
    await settle(tester);
    await leaveWindow(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await settle(tester);
    expect(controller.workspace.activePath, 'alpha.md');
  }, variant: desktopDensity);

  testWidgets('the window left and back, Esc ends the selection of the Books', (
    tester,
  ) async {
    await openShell(tester);
    await controller.seedFile('a.epub');
    await tester.tap(find.byKey(const Key('rail-shelf')));
    await settle(tester);
    final selection =
        tester.widget<ShelfView>(find.byType(ShelfView)).place.selection
          ..start('a.epub');
    await settle(tester);
    await leaveWindow(tester);
    expect(selection.selecting, isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await settle(tester);
    expect(selection.selecting, isFalse);
  }, variant: desktopDensity);

  testWidgets(
    'what held the keyboard gone while the window was left, the shell '
    'has it when it is back',
    (tester) async {
      late BuildContext context;
      final focus = ShellFocus(
        wide: () => true,
        context: () => context,
        mounted: () => context.mounted,
      )..attach();
      addTearDown(focus.dispose);
      final pane = FocusNode();
      addTearDown(pane.dispose);
      Widget page({required bool withPane}) => MaterialApp(
        home: Builder(
          builder: (inner) {
            context = inner;
            return Focus(
              focusNode: focus.node,
              child: withPane
                  ? Focus(focusNode: pane, child: const SizedBox())
                  : const SizedBox(),
            );
          },
        ),
      );

      await tester.pumpWidget(page(withPane: true));
      pane.requestFocus();
      await tester.pumpAndSettle();
      await leaveWindow(tester);
      expect(pane.hasPrimaryFocus, isTrue);

      await leaveWindow(
        tester,
        away: () => tester.pumpWidget(page(withPane: false)),
      );
      expect(focus.node.hasPrimaryFocus, isTrue);
    },
    variant: desktopDensity,
  );
}

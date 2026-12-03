// #1413: the format panel on a tablet. It stands in the keyboard's place with
// the window's insets gone, and the tree must not take that for the end of
// writing (#1266); and the side dock's resize handle, a thumb wide, must not
// lie over the panel's button at the toolbar's trailing end.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/app.dart';
import 'package:niman/src/library/library_state.dart';
import 'package:niman/src/markdown/render/source_view.dart';
import 'package:niman/src/todo/todo_source.dart';
import 'package:niman/src/ui/note_format_panel.dart';
import 'package:niman/src/ui/window_controller.dart';
import 'package:path/path.dart' as p;

import '../fakes/fake_library_session.dart';
import '../fakes/fake_todo_source.dart';
import '../fakes/fake_window_controller.dart';
import '../fakes/shell_harness.dart';

final _android = TargetPlatformVariant.only(TargetPlatform.android);

void main() {
  late FakeLibrarySession controller;
  late Directory dir;

  setUp(() async {
    controller = FakeLibrarySession();
    dir = await Directory.systemTemp.createTemp('niman_format_tablet_');
  });

  tearDown(() async {
    await controller.close();
    await controller.dispose();
    await dir.delete(recursive: true);
  });

  /// Opens `alpha.md` on a tablet of [size] with the focus in the note.
  Future<void> openNote(WidgetTester tester, Size size) async {
    setSurfaceSize(tester, size);
    await controller.open(dir.path, create: true);
    File(p.join(dir.path, 'alpha.md')).writeAsStringSync('one');
    await controller.createNote(parentPath: '', name: 'alpha', content: 'one');
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          librarySessionProvider.overrideWithValue(controller),
          todoSourceFactoryProvider.overrideWithValue((_) => FakeTodoSource()),
          windowControllerProvider.overrideWithValue(FakeWindowController()),
        ],
        child: const NimanApp(),
      ),
    );
    await tester.pump();
    await settle(tester);
    await tester.tap(noteRow('alpha.md'));
    // The note is read off disk on an isolate: give the event loop its turns.
    for (var i = 0; i < 20; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pump();
      if (find.byType(MarkdownSourceView).evaluate().isNotEmpty && i > 3) break;
    }
    await settle(tester);
    tester
        .state<MarkdownSourceViewState>(find.byType(MarkdownSourceView))
        .focusNode
        .requestFocus();
    await settle(tester);
  }

  void keyboard(WidgetTester tester, double height) {
    tester.view.viewInsets = FakeViewPadding(bottom: height);
    addTearDown(tester.view.resetViewInsets);
  }

  bool panelOpen(WidgetTester tester) =>
      tester.widget<NoteFormatPanel>(find.byType(NoteFormatPanel)).state.isOpen;

  testWidgets("the panel in the keyboard's place keeps the tree aside", (
    tester,
  ) async {
    await openNote(tester, const Size(1194, 834));
    final tree = noteTree().hitTestable();
    expect(tree, findsOne, reason: 'no keyboard yet');

    keyboard(tester, 300);
    await settle(tester);
    expect(tree, findsNothing, reason: 'writing');

    // The panel button puts the keyboard away: the insets drop to nothing.
    await tester.tap(find.byKey(const Key('format-panel-button')));
    await tester.pump();
    expect(panelOpen(tester), isTrue);
    tester.view.resetViewInsets();
    await settle(tester);
    expect(tree, findsNothing, reason: 'still writing, on the panel');

    // And back: the keyboard comes up under the panel.
    await tester.tap(find.byKey(const Key('format-panel-button')));
    await tester.pump();
    keyboard(tester, 300);
    await settle(tester);
    expect(panelOpen(tester), isFalse);
    expect(tree, findsNothing, reason: 'writing, on the keyboard');

    // Open again, then Back closes the panel: nothing stands in for the
    // keyboard, and the tree comes back.
    await tester.tap(find.byKey(const Key('format-panel-button')));
    await tester.pump();
    tester.view.resetViewInsets();
    await settle(tester);
    expect(tree, findsNothing);
    expect(await tester.binding.handlePopRoute(), isTrue);
    await settle(tester);
    expect(panelOpen(tester), isFalse);
    expect(tree, findsOne, reason: 'no panel, no keyboard');
    expect(tester.takeException(), isNull);
  }, variant: _android);

  testWidgets('closing the note with the panel open lets the tree back', (
    tester,
  ) async {
    await openNote(tester, const Size(1194, 834));
    keyboard(tester, 300);
    await settle(tester);
    await tester.tap(find.byKey(const Key('format-panel-button')));
    await tester.pump();
    tester.view.resetViewInsets();
    await settle(tester);
    expect(noteTree().hitTestable(), findsNothing);

    // The note goes: its panel with it, the keyboard no longer stood in for.
    await tester.tap(find.byKey(const Key('note-tab-close-0')));
    await settle(tester);
    expect(find.byType(NoteFormatPanel), findsNothing);
    expect(noteTree().hitTestable(), findsOne);
  }, variant: _android);

  testWidgets("the dock's handle leaves the panel button its hits", (
    tester,
  ) async {
    await openNote(tester, const Size(1024, 768));
    keyboard(tester, 300);
    await settle(tester);
    final button = find.byKey(const Key('format-panel-button'));
    expect(button, findsOne);
    expect(find.byKey(const Key('dock-island')), findsOne, reason: 'dock');
    // Its right edge too: the handle's strip reaches over the panes' edge.
    final rect = tester.getRect(button);
    await tester.tapAt(Offset(rect.right - 3, rect.center.dy));
    await tester.pump();
    expect(panelOpen(tester), isTrue, reason: 'the handle took the tap');
  }, variant: _android);
}

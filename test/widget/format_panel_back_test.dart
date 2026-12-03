// #1413: Back with the format panel open closes the panel and keeps the
// note; the next Back leaves the note as before. The note takes Back first,
// in the phone's shell and in the tablet's wide one.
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
    // A real directory: the open note is read off disk.
    dir = await Directory.systemTemp.createTemp('niman_format_panel_');
  });

  tearDown(() async {
    await controller.close();
    await controller.dispose();
    await dir.delete(recursive: true);
  });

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
    await tester.tap(find.byKey(const Key('format-panel-button')));
    await tester.pump();
  }

  bool panelOpen(WidgetTester tester) =>
      tester.widget<NoteFormatPanel>(find.byType(NoteFormatPanel)).state.isOpen;

  for (final (name, size) in [
    ('phone', const Size(400, 800)),
    ('tablet', const Size(900, 700)),
  ]) {
    testWidgets('$name: Back closes the panel, the next one the note', (
      tester,
    ) async {
      await openNote(tester, size);
      expect(panelOpen(tester), isTrue);

      expect(await tester.binding.handlePopRoute(), isTrue);
      await settle(tester);
      expect(panelOpen(tester), isFalse);
      expect(find.byType(MarkdownSourceView), findsOne, reason: 'the note');

      expect(await tester.binding.handlePopRoute(), isTrue);
      await settle(tester);
      expect(find.byType(MarkdownSourceView), findsNothing);
    }, variant: _android);
  }
}

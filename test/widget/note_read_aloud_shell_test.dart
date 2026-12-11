// #1476: a note read aloud from the shell — its ⋮ menu entry and the palette's
// command, both only where the platform has a voice.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/app.dart';
import 'package:niman/src/library/library_state.dart';
import 'package:niman/src/todo/todo_source.dart';
import 'package:niman/src/ui/app_shortcuts.dart';
import 'package:niman/src/ui/epub_read_aloud_engine.dart';
import 'package:niman/src/ui/palette/command_palette.dart';
import 'package:niman/src/ui/window_controller.dart';
import 'package:path/path.dart' as p;

import '../fakes/fake_library_session.dart';
import '../fakes/fake_read_aloud_engine.dart';
import '../fakes/fake_todo_source.dart';
import '../fakes/fake_window_controller.dart';
import '../fakes/shell_harness.dart';

const String _note = '# Viaggio\n\nPrimo giorno. Siamo partiti.\n';

void main() {
  late FakeLibrarySession controller;
  late Directory dir;
  late FakeReadAloudEngine engine;

  setUp(() async {
    controller = FakeLibrarySession();
    dir = await Directory.systemTemp.createTemp('niman_read_aloud_shell_');
    engine = FakeReadAloudEngine();
    final platform = ReadAloudEngine.platform;
    ReadAloudEngine.platform = engine;
    addTearDown(() => ReadAloudEngine.platform = platform);
  });

  tearDown(() async {
    await controller.close();
    await controller.dispose();
    await dir.delete(recursive: true);
  });

  Future<void> openNote(WidgetTester tester) async {
    setSurfaceSize(tester, const Size(1200, 900));
    await controller.open(dir.path, create: true);
    File(p.join(dir.path, 'Viaggio.md')).writeAsStringSync(_note);
    await controller.createNote(
      parentPath: '',
      name: 'Viaggio',
      content: _note,
    );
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
    await settle(tester);
    await tester.tap(noteRow('Viaggio.md'));
    for (var i = 0; i < 10; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump(const Duration(milliseconds: 50));
    }
    await settle(tester);
  }

  Future<Set<AppCommand>> paletteCommands(WidgetTester tester) async {
    await sendWithModifiers(tester, LogicalKeyboardKey.keyP, [
      LogicalKeyboardKey.controlLeft,
      LogicalKeyboardKey.shiftLeft,
    ]);
    await settle(tester);
    return {
      for (final command
          in tester
              .widget<CommandPalette>(find.byType(CommandPalette))
              .commands)
        command.command,
    };
  }

  testWidgets("the note's ⋮ reads it aloud", (tester) async {
    await openNote(tester);
    await tester.tap(find.byKey(const Key('note-menu')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('note-menu-readAloud')));
    await settle(tester);
    // From the caret: the editor's, at the top of the note.
    expect(engine.spoken.first.text, 'Viaggio');
    expect(find.byKey(const Key('read-aloud-track')), findsOneWidget);
  });

  testWidgets('the palette has Read aloud, and it reads the note', (
    tester,
  ) async {
    await openNote(tester);
    expect(await paletteCommands(tester), contains(AppCommand.readAloud));
    await tester.enterText(
      find.byKey(const Key('palette-field')),
      'note read aloud',
    );
    await settle(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await settle(tester);
    expect(engine.spoken, isNotEmpty);
    expect(find.byKey(const Key('read-aloud-track')), findsOneWidget);
  });

  testWidgets('neither is offered where the platform has no voice', (
    tester,
  ) async {
    ReadAloudEngine.platform = null;
    await openNote(tester);
    expect(
      await paletteCommands(tester),
      isNot(contains(AppCommand.readAloud)),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await settle(tester);
    await tester.tap(find.byKey(const Key('note-menu')));
    await settle(tester);
    expect(find.byKey(const Key('note-menu-readAloud')), findsNothing);
    expect(find.byKey(const Key('note-menu-history')), findsOneWidget);
  });
}

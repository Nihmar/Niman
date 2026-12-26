// A whiteboard in the shell (#1609, #1610): what its tab hands it, the
// commands that are there for it and the ones that are not, a file dropped on
// the window, and a change of the file from outside.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/app.dart';
import 'package:niman/src/core/drop_in.dart';
import 'package:niman/src/library/library_state.dart';
import 'package:niman/src/todo/todo_source.dart';
import 'package:niman/src/ui/search_screen.dart';
import 'package:niman/src/ui/window_controller.dart';
import 'package:path/path.dart' as p;

import '../fakes/fake_library_session.dart';
import '../fakes/fake_todo_source.dart';
import '../fakes/fake_window_controller.dart';
import '../fakes/shell_harness.dart';

const String _whiteboard = '''
{
	"nodes":[
		{"id":"a","type":"text","text":"Boots","x":32,"y":32,"width":256,"height":96},
		{"id":"b","type":"text","text":"Rope","x":32,"y":192,"width":256,"height":96}
	],
	"edges":[]
}
''';

void main() {
  late FakeLibrarySession controller;
  late FakeFilePicker filePicker;
  late Directory sandbox;

  setUp(() {
    controller = FakeLibrarySession();
    filePicker = useFakeFilePicker();
    sandbox = Directory.systemTemp.createTempSync('niman_whiteboard_shell_');
  });
  tearDown(() => sandbox.deleteSync(recursive: true));

  final card = find.byKey(const Key('whiteboard-card-a'));

  /// Lets the reading of a real file, in an isolate, come to an end.
  Future<void> until(WidgetTester tester, bool Function() done) async {
    final waited = Stopwatch()..start();
    while (!done()) {
      if (waited.elapsed > const Duration(seconds: 60)) fail('it never came');
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 5)),
      );
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  /// The shell at [size] with the whiteboard [text] open.
  Future<void> open(
    WidgetTester tester, {
    Size size = const Size(1400, 900),
    String text = _whiteboard,
  }) async {
    final drops = PlatformDropTargetService();
    addTearDown(drops.dispose);
    setSurfaceSize(tester, size);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          librarySessionProvider.overrideWithValue(controller),
          todoSourceFactoryProvider.overrideWithValue((_) => FakeTodoSource()),
          windowControllerProvider.overrideWithValue(
            FakeWindowController(customTitleBar: true),
          ),
          dropTargetServiceProvider.overrideWithValue(drops),
        ],
        child: const NimanApp(),
      ),
    );
    await settle(tester);
    await openLibrary(tester, filePicker, parent: sandbox.path);
    File(p.join(controller.root!, 'Trip.canvas'))
      ..createSync(recursive: true)
      ..writeAsStringSync(text);
    await controller.seedFile('Trip.canvas', content: text);
    await settle(tester);
    await tester.tap(noteRow('Trip.canvas'));
    await until(
      tester,
      () =>
          card.evaluate().isNotEmpty ||
          find
              .byKey(const Key('whiteboard-unreadable-history'))
              .evaluate()
              .isNotEmpty,
    );
    await settle(tester);
  }

  testWidgets('its menu has the file’s entries and none of a text’s', (
    tester,
  ) async {
    await open(tester);
    await tester.tap(find.byKey(const Key('note-menu')).first);
    await tester.pumpAndSettle();
    for (final name in ['history', 'rename', 'move', 'delete']) {
      expect(find.byKey(Key('note-menu-$name')), findsOne, reason: name);
    }
    for (final name in ['typewriter', 'format', 'convert', 'readAloud']) {
      expect(find.byKey(Key('note-menu-$name')), findsNothing, reason: name);
    }
  });

  testWidgets('it opens with the side panel shut, which a note has as it was '
      'left', (tester) async {
    await open(tester);
    final dock = find.byKey(const Key('right-dock'));
    Future<void> press() async {
      await tester.tap(find.byKey(const Key('dock-toggle')).first);
      await settle(tester);
    }

    Future<void> show(String name) async {
      await tester.tap(noteRow(name));
      await until(
        tester,
        () => card.evaluate().isNotEmpty == name.endsWith('.canvas'),
      );
      await settle(tester);
    }

    expect(dock, findsNothing);
    await controller.createNote(parentPath: '', name: 'alpha');
    await settle(tester);
    await show('alpha.md');
    expect(dock, findsOne);
    await show('Trip.canvas');
    expect(dock, findsNothing);
    // Asked for there, it is there, and the note's is another matter.
    await press();
    expect(dock, findsOne);
    await press();
    expect(dock, findsNothing);
    await show('alpha.md');
    expect(dock, findsOne);
    await press();
    await show('Trip.canvas');
    await press();
    expect(dock, findsOne);
    await show('alpha.md');
    expect(dock, findsNothing);
  });

  testWidgets('a file dropped on the window is a card of it', (tester) async {
    final picture = File(p.join(sandbox.path, 'falls.png'))
      ..writeAsBytesSync([1, 2, 3]);
    await open(tester);
    await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
      'niman/drop',
      const StandardMethodCodec().encodeMethodCall(
        MethodCall('drop', [picture.path]),
      ),
      (_) {},
    );
    // The third card is the one selected.
    await until(
      tester,
      () => find
          .byKey(const Key('whiteboard-handle-bottomRight'))
          .evaluate()
          .isNotEmpty,
    );
    final assets = Directory(p.join(controller.root!, 'assets'));
    expect(assets.listSync(), hasLength(1));
  });

  testWidgets('a search opens it on the card it found (#1614)', (tester) async {
    await open(tester);
    final handle = find.byKey(const Key('whiteboard-handle-bottomRight'));
    expect(handle, findsNothing);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyF);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await settle(tester);
    final search = tester.widget<SearchScreen>(find.byType(SearchScreen));
    search.onOpenHit!('Trip.canvas', ['rope'], 'b');
    await until(tester, () => handle.evaluate().isNotEmpty);
    final rope = tester.getRect(find.byKey(const Key('whiteboard-card-b')));
    expect(rope.inflate(12).contains(tester.getCenter(handle)), isTrue);
  });

  testWidgets('a file that cannot be read offers its history', (tester) async {
    await open(tester, text: '{"nodes": [');
    expect(find.byKey(const Key('whiteboard-unreadable-history')), findsOne);
  });

  testWidgets('on a phone it opens under the app bar, with its menu there', (
    tester,
  ) async {
    await open(tester, size: const Size(400, 800));
    expect(find.byKey(const Key('whiteboard-add')), findsOne);
    expect(find.byKey(const Key('note-menu')), findsOne);
    expect(tester.takeException(), isNull);
  });
}

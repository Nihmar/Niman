// #1413: the context menu's Insert › Image is there only where the note can
// import an image, as the toolbar's button is. A file open outside a library
// has nowhere to copy it, and the entry did nothing.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/markdown/render/source_view.dart';
import 'package:niman/src/ui/note_editor_options.dart';
import 'package:niman/src/ui/note_services.dart';
import 'package:niman/src/ui/note_view.dart';

/// The desktop's menu: flutter_test runs as Android unless told.
final TargetPlatformVariant _desktop = TargetPlatformVariant.only(
  TargetPlatform.linux,
);

/// The note's Insert submenu open, in a library or [outside] one.
Future<void> _openInsert(WidgetTester tester, {required bool outside}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: NoteView(
          path: '/n/a.md',
          options: const NoteEditorOptions(
            showLineNumbers: true,
            autofocusEditor: true,
          ),
          toolbarTop: true,
          services: NoteServices(
            libraryRoot: outside ? null : '/n',
            readNote: (_) async => 'hello world',
            writeNote: (_, _) async {},
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  tester
      .state<MarkdownSourceViewState>(find.byType(MarkdownSourceView))
      .showContextMenu();
  await tester.pump();
  await tester.tap(find.byKey(const Key('menu-insert')));
  await tester.pump();
}

void main() {
  testWidgets('in a library Insert offers Image', (tester) async {
    await _openInsert(tester, outside: false);
    expect(find.byKey(const Key('menu-footnote')), findsOne);
    expect(find.byKey(const Key('menu-image')), findsOne);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump(const Duration(seconds: 1));
  }, variant: _desktop);

  testWidgets('outside a library Insert leaves Image out', (tester) async {
    await _openInsert(tester, outside: true);
    expect(find.byKey(const Key('menu-footnote')), findsOne);
    expect(find.byKey(const Key('menu-image')), findsNothing);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump(const Duration(seconds: 1));
  }, variant: _desktop);
}

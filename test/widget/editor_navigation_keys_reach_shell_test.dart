// The keys that go through a note and fold it (#1395, #1396) bound above the
// note, as the shell binds them: the source editor must let them through, and
// the handle the shell calls must do the work in the note. F9, the sidebar's
// key, is one of them; Ctrl+B, the editor's bold, is not.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/markdown/render/source_view.dart';
import 'package:niman/src/ui/app_shortcuts.dart';
import 'package:niman/src/ui/line_command_map.dart';
import 'package:niman/src/ui/note_editor_options.dart';
import 'package:niman/src/ui/note_services.dart';
import 'package:niman/src/ui/note_view.dart';
import 'package:niman/src/ui/note_view_handle.dart';

const String _text = '''
# One
a
b
## Two
c
d
```
code
```
# Three
e''';

void main() {
  late GlobalKey<State<NoteView>> key;
  late List<String> asked;

  Future<MarkdownSourceViewState> pumpNote(WidgetTester tester) async {
    key = GlobalKey<State<NoteView>>();
    asked = [];
    NoteViewHandle note() => key.currentState! as NoteViewHandle;
    final handlers = <AppCommand, VoidCallback>{
      AppCommand.toggleSidebar: () => asked.add('sidebar'),
      AppCommand.nextHeading: () => note().stepHeading(1),
      AppCommand.previousHeading: () => note().stepHeading(-1),
      // The palette's two modes are the shell's: here they say they ran.
      AppCommand.goToLine: () => asked.add('line ${note().caretPlace?.line}'),
      AppCommand.goToHeading: () =>
          asked.add('heading ${note().headings.length}'),
      for (final MapEntry(key: command, value: fold) in foldCommandOf.entries)
        command: () => note().runFoldCommand(fold),
    };
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CallbackShortcuts(
            bindings: appShortcutBindings(handlers),
            child: NoteView(
              key: key,
              path: '/n/a.md',
              options: const NoteEditorOptions(
                showLineNumbers: true,
                autofocusEditor: true,
              ),
              toolbarTop: true,
              services: NoteServices(
                readNote: (_) async => _text,
                writeNote: (_, _) async {},
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return tester.state<MarkdownSourceViewState>(
      find.byType(MarkdownSourceView),
    );
  }

  Future<void> chord(
    WidgetTester tester,
    LogicalKeyboardKey key, {
    bool control = false,
    bool shift = false,
  }) async {
    if (control) await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    if (shift) await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyEvent(key);
    if (shift) await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    if (control) await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pump();
  }

  int caretLine(MarkdownSourceViewState state) =>
      state.editor.buffer.lineOf(state.selection.extent);

  testWidgets('Ctrl+PageDown and Ctrl+PageUp step through the headings', (
    tester,
  ) async {
    final state = await pumpNote(tester);
    await chord(tester, LogicalKeyboardKey.pageDown, control: true);
    expect(caretLine(state), 3);
    await chord(tester, LogicalKeyboardKey.pageDown, control: true);
    expect(caretLine(state), 9);
    await chord(tester, LogicalKeyboardKey.pageDown, control: true);
    expect(caretLine(state), 9, reason: 'no heading after the last');
    await chord(tester, LogicalKeyboardKey.pageUp, control: true);
    expect(caretLine(state), 3);
    expect(state.selection.extent, state.editor.buffer.offsetOfLine(3) + 3);
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('Ctrl+G and Ctrl+Shift+G reach the palette modes', (
    tester,
  ) async {
    await pumpNote(tester);
    await chord(tester, LogicalKeyboardKey.keyG, control: true);
    await chord(tester, LogicalKeyboardKey.keyG, control: true, shift: true);
    expect(asked, ['line 1', 'heading 3']);
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('Ctrl+Shift+[ folds the range at the caret, and again unfolds', (
    tester,
  ) async {
    final state = await pumpNote(tester);
    state.placeCaret(state.editor.buffer.offsetOfLine(7));
    await chord(
      tester,
      LogicalKeyboardKey.bracketLeft,
      control: true,
      shift: true,
    );
    expect(state.isFolded(6), isTrue, reason: 'the fence around the caret');
    expect(caretLine(state), 6);
    await chord(
      tester,
      LogicalKeyboardKey.bracketLeft,
      control: true,
      shift: true,
    );
    expect(state.isFolded(6), isFalse);
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('F9 reaches the sidebar from the editor, Ctrl+B stays bold', (
    tester,
  ) async {
    await pumpNote(tester);
    await chord(tester, LogicalKeyboardKey.f9);
    expect(asked, ['sidebar']);
    await chord(tester, LogicalKeyboardKey.keyB, control: true);
    expect(asked, ['sidebar'], reason: 'the editor took Ctrl+B for bold');
    await tester.pump(const Duration(seconds: 1));
  });
}

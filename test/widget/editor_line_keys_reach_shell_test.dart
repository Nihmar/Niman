// The line commands' shipped keys (#1391, #1392) bound above the note, as the
// shell binds them: the source editor must let them through, and the handle the
// shell calls (`NoteViewHandle.runLineCommand`) must do the work in the note.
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

void main() {
  late GlobalKey<State<NoteView>> key;

  Future<MarkdownSourceViewState> pumpNote(
    WidgetTester tester,
    String text,
  ) async {
    key = GlobalKey<State<NoteView>>();
    final handlers = <AppCommand, VoidCallback>{
      for (final MapEntry(key: command, value: line) in lineCommandOf.entries)
        command: () =>
            (key.currentState! as NoteViewHandle).runLineCommand(line),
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
                readNote: (_) async => text,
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
    bool alt = false,
    bool shift = false,
  }) async {
    if (control) await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    if (alt) await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
    if (shift) await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyEvent(key);
    if (shift) await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    if (alt) await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
    if (control) await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pump();
  }

  testWidgets('Alt+Up and Alt+Down move the line', (tester) async {
    final state = await pumpNote(tester, 'a\nb\nc');
    await chord(tester, LogicalKeyboardKey.arrowDown, alt: true);
    expect(state.editor.buffer.text, 'b\na\nc');
    await chord(tester, LogicalKeyboardKey.arrowUp, alt: true);
    expect(state.editor.buffer.text, 'a\nb\nc');
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('Shift+Alt+Down copies the line down', (tester) async {
    final state = await pumpNote(tester, 'a\nb');
    await chord(tester, LogicalKeyboardKey.arrowDown, alt: true, shift: true);
    expect(state.editor.buffer.text, 'a\na\nb');
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('Ctrl+L selects the line, Ctrl+Shift+K deletes it', (
    tester,
  ) async {
    final state = await pumpNote(tester, 'a\nb\nc');
    await chord(tester, LogicalKeyboardKey.keyL, control: true);
    expect(state.selection.start, 0);
    expect(state.selection.end, 2);
    await chord(tester, LogicalKeyboardKey.keyK, control: true, shift: true);
    expect(state.editor.buffer.text, 'b\nc');
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('Ctrl+Enter and Ctrl+Shift+Enter open a line', (tester) async {
    final state = await pumpNote(tester, '- a\n- b');
    await chord(tester, LogicalKeyboardKey.enter, control: true);
    expect(state.editor.buffer.text, '- a\n- \n- b');
    await chord(tester, LogicalKeyboardKey.enter, control: true, shift: true);
    expect(state.editor.buffer.text, '- a\n- \n- \n- b');
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('Ctrl+J joins and Ctrl+/ comments', (tester) async {
    final state = await pumpNote(tester, 'a\nb\nc');
    await chord(tester, LogicalKeyboardKey.keyJ, control: true);
    expect(state.editor.buffer.text, 'a b\nc');
    await chord(tester, LogicalKeyboardKey.slash, control: true);
    expect(state.editor.buffer.text, '<!-- a b -->\nc');
    await chord(tester, LogicalKeyboardKey.slash, control: true);
    expect(state.editor.buffer.text, 'a b\nc');
    await tester.pump(const Duration(seconds: 1));
  });
}

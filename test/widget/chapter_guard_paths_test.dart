// A chapter's locked blocks cannot be changed by any path of editing
// (#1535): typing, an IME, a paste, a cut, select all and delete, an undo,
// the toolbar's commands and Replace all. The guard is asked inside the
// buffer, before the edit is applied; every test here ends with the locked
// line as it was.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/editor/md_editing.dart';
import 'package:niman/src/epub/edit/chapter_lock.dart';
import 'package:niman/src/epub/editing/locked_lines.dart';
import 'package:niman/src/markdown/edit/selection_model.dart';
import 'package:niman/src/markdown/edit/source_find.dart';
import 'package:niman/src/markdown/render/markdown_theme.dart';
import 'package:niman/src/markdown/render/source_view.dart';
import 'package:niman/src/markdown/source_buffer.dart';
import 'package:niman/src/markdown/surface_controller.dart';

const MarkdownTheme _theme = MarkdownTheme(
  body: TextStyle(fontSize: 14, height: 1.5, fontFamily: 'monospace'),
  heading1: TextStyle(fontSize: 25),
  heading2: TextStyle(fontSize: 21),
  heading3: TextStyle(fontSize: 18),
  heading4: TextStyle(fontSize: 16),
  heading5: TextStyle(fontSize: 14),
  heading6: TextStyle(fontSize: 13),
  code: TextStyle(fontSize: 14, fontFamily: 'monospace'),
  quote: TextStyle(fontSize: 14),
  tableCell: TextStyle(fontSize: 14),
  tableHeader: TextStyle(fontSize: 14),
  link: TextStyle(fontSize: 14),
  wikilink: TextStyle(fontSize: 14),
  tag: TextStyle(fontSize: 14),
  marker: TextStyle(fontSize: 14),
  codeHighlight: <String, TextStyle>{},
  rule: Color(0xFF888888),
  codeBackground: Color(0xFFEEEEEE),
  quoteBar: Color(0xFFCCCCCC),
  tableBorder: Color(0xFFCCCCCC),
  markerDim: Color(0xFF999999),
  blockSpacing: 10,
  listIndentPerLevel: 22,
  quoteIndentPerLevel: 12,
  codePadding: 8,
  quoteBarWidth: 3,
  ruleThickness: 1,
  tableCellPadding: EdgeInsets.all(4),
  lineHeight: 21,
);

const ChapterLock _formula = ChapterLock(ChapterLockReason.mathml);
const String _text = 'Free one.\n\nA formula stays.\n\nFree two.\n';
const int _locked = 2;

void main() {
  late SourceBuffer buffer;
  late MarkdownSurfaceController surface;
  late List<ChapterLock> told;

  Future<MarkdownSourceViewState> pumpIt(
    WidgetTester tester, {
    int caret = 0,
  }) async {
    buffer = SourceBuffer.fromText(_text);
    told = [];
    buffer.guard = LockedLines(
      blocks: [(first: _locked, last: _locked, lock: _formula)],
      isBlank: (line) => buffer.lineAt(line).isEmpty,
      lineCount: buffer.lineCount,
      onRefused: told.add,
    );
    surface = MarkdownSurfaceController(buffer, caret: caret);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MarkdownSourceView(
            buffer: buffer,
            surface: surface,
            look: const SourceLook(theme: _theme, hideMarkers: true),
            behaviour: const SourceBehaviour(paragraphKeys: true),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.tap(find.byType(MarkdownSourceView));
    await tester.pump();
    return tester.state<MarkdownSourceViewState>(
      find.byType(MarkdownSourceView),
    );
  }

  int lockedStart() => buffer.offsetOfLine(_locked);

  void expectLocked() {
    expect(buffer.lineAt(_locked), 'A formula stays.');
    expect(buffer.lineCount, 6);
  }

  testWidgets('typing in a locked line changes nothing and says why', (
    tester,
  ) async {
    final state = await pumpIt(tester);
    state.editor.placeCaret(lockedStart() + 3);
    await tester.pump();
    tester.testTextInput.updateEditingValue(
      TextEditingValue(
        text: _text.replaceFirst('A fo', 'A Xfo'),
        selection: TextSelection.collapsed(offset: lockedStart() + 4),
      ),
    );
    await tester.pump();
    expectLocked();
    expect(buffer.text, _text);
    expect(told, [_formula]);
    // The platform is told what the note says, not what it typed.
    expect(tester.testTextInput.editingState?['text'], _text);
  });

  testWidgets("a soft keyboard's delete at a paragraph's start joins it", (
    tester,
  ) async {
    final state = await pumpIt(tester);
    buffer.guard = null;
    state.editor.placeCaret(lockedStart());
    await tester.pump();
    tester.testTextInput.updateEditingValue(
      TextEditingValue(
        text: _text.replaceFirst('one.\n\n', 'one.\n'),
        selection: TextSelection.collapsed(offset: lockedStart() - 1),
      ),
    );
    await tester.pump();
    expect(buffer.text, 'Free one.A formula stays.\n\nFree two.\n');
    expect(state.editor.selection.extent, 'Free one.'.length);
    expect(tester.testTextInput.editingState?['text'], buffer.text);
  });

  testWidgets('typing in a free line is made', (tester) async {
    final state = await pumpIt(tester);
    state.editor.placeCaret(4);
    await tester.pump();
    tester.testTextInput.updateEditingValue(
      TextEditingValue(
        text: _text.replaceFirst('Free', 'FreeX'),
        selection: const TextSelection.collapsed(offset: 5),
      ),
    );
    await tester.pump();
    expect(buffer.lineAt(0), 'FreeX one.');
    expectLocked();
    expect(told, isEmpty);
  });

  testWidgets('an IME composing inside a locked line changes nothing', (
    tester,
  ) async {
    final state = await pumpIt(tester);
    state.editor.placeCaret(lockedStart() + 2);
    await tester.pump();
    tester.testTextInput.updateEditingValue(
      TextEditingValue(
        text: _text.replaceFirst('A f', 'A \u00e8f'),
        selection: TextSelection.collapsed(offset: lockedStart() + 3),
        composing: TextRange(start: lockedStart() + 2, end: lockedStart() + 3),
      ),
    );
    await tester.pump();
    expect(buffer.text, _text);
  });

  testWidgets('select all and delete leave the locked line, and the rest', (
    tester,
  ) async {
    final state = await pumpIt(tester);
    state.editor
      ..selectAll()
      ..deleteBackward();
    await tester.pump();
    expect(buffer.text, _text);
    expect(told, isNotEmpty);
  });

  testWidgets('a paste and a cut over a locked line change nothing', (
    tester,
  ) async {
    final state = await pumpIt(tester);
    var clipboard = 'ZZZ';
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.getData') {
          return <String, Object?>{'text': clipboard};
        }
        if (call.method == 'Clipboard.setData') {
          clipboard = (call.arguments as Map)['text'] as String;
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    state.editor.selectRange(lockedStart() + 2, lockedStart() + 6);
    await tester.runAsync(() => state.editor.typing.paste());
    expect(buffer.text, _text);
    await tester.runAsync(() => state.editor.typing.cutSelection());
    expect(buffer.text, _text);
    expect(clipboard, 'ZZZ', reason: 'a refused cut takes nothing');
  });

  testWidgets('undo and redo of free edits leave the locked line', (
    tester,
  ) async {
    final state = await pumpIt(tester);
    state.editor.placeCaret(9);
    await tester.pump();
    surface.replaceRange(9, 9, '!!');
    expect(buffer.lineAt(0), 'Free one.!!');
    expect(surface.undo(), isTrue);
    expect(buffer.lineAt(0), 'Free one.');
    expect(surface.redo(), isTrue);
    expect(buffer.lineAt(0), 'Free one.!!');
    expectLocked();
  });

  testWidgets('a command over a locked line is refused', (tester) async {
    final state = await pumpIt(tester);
    state.editor.selectRange(lockedStart(), lockedStart() + 7);
    surface.applyLineCommand(
      (text, selection) => wrapSelection(
        text: text,
        selection: selection,
        left: '**',
        right: '**',
      ),
    );
    await tester.pump();
    expect(buffer.text, _text);
    // A free line takes it.
    state.editor.selectRange(0, 4);
    surface.applyLineCommand(
      (text, selection) => wrapSelection(
        text: text,
        selection: selection,
        left: '**',
        right: '**',
      ),
    );
    expect(buffer.lineAt(0), '**Free** one.');
  });

  testWidgets('Replace all leaves the matches of the locked line', (
    tester,
  ) async {
    await pumpIt(tester);
    final find = SourceFindController(surface: () => surface)..open();
    find.findInput.text = 'e';
    await tester.pump(const Duration(milliseconds: 400));
    find.replaceInput.text = 'E';
    find.replaceAllMatches();
    await tester.pump();
    expect(buffer.lineAt(0), 'FrEE onE.');
    expect(buffer.lineAt(4), 'FrEE two.');
    expectLocked();
    expect(surface.undo(), isTrue);
    expect(buffer.text, _text);
    find.dispose();
  });

  testWidgets('Enter is a new paragraph, Backspace joins it back', (
    tester,
  ) async {
    final state = await pumpIt(tester);
    state.editor.placeCaret(4);
    await tester.pump();
    tester.testTextInput.updateEditingValue(
      TextEditingValue(
        text: _text.replaceFirst('Free', 'Free\n'),
        selection: const TextSelection.collapsed(offset: 5),
      ),
    );
    await tester.pump();
    expect(buffer.text.startsWith('Free\n\n one.\n'), isTrue);
    expect(state.editor.selection, const SelectionModel.at(6));
    state.editor.deleteBackward();
    await tester.pump();
    expect(buffer.text, _text.replaceFirst('Free one', 'Free one'));
  });
}

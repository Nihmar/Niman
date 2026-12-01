// The line commands on the source surface (#1391): each one is a single undo
// step with the selection it started from, a folded section keeps its fold
// where the lines went, and an editor that is not on screen is left alone.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/markdown/edit/line_command.dart';
import 'package:niman/src/markdown/edit/selection_model.dart';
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

/// Lines 0..3 are a section with three lines under its heading, line 4 a
/// heading with a subsection.
const String _note =
    '# Uno\nprima\nseconda\nterza\n# Due\nsotto due\n## Due.a\nsotto due.a\n'
    'altro due.a\n# Tre\nfine';

Future<(MarkdownSourceViewState, SourceBuffer, MarkdownSurfaceController)>
_pump(
  WidgetTester tester, {
  String text = _note,
  bool live = false,
  int caret = 0,
}) async {
  tester.view.physicalSize = const Size(700, 600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final buffer = SourceBuffer.fromText(text);
  final surface = MarkdownSurfaceController(buffer, caret: caret);
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: MarkdownSourceView(
          buffer: buffer,
          surface: surface,
          look: SourceLook(theme: _theme, hideMarkers: live),
        ),
      ),
    ),
  );
  await tester.pump();
  return (
    tester.state<MarkdownSourceViewState>(find.byType(MarkdownSourceView)),
    buffer,
    surface,
  );
}

void main() {
  testWidgets('a line moves down, and one undo puts it back with the caret', (
    tester,
  ) async {
    final (state, buffer, _) = await _pump(tester, text: 'a\nbb\nc', caret: 1);
    state.runLineCommand(LineCommand.moveDown);
    await tester.pump();
    expect(buffer.text, 'bb\na\nc');
    expect(state.selection, const SelectionModel.at(4));
    state.undo();
    await tester.pump();
    expect(buffer.text, 'a\nbb\nc');
    expect(state.selection, const SelectionModel.at(1));
  });

  testWidgets('a copy goes below and takes the selection, in one step', (
    tester,
  ) async {
    final (state, buffer, _) = await _pump(tester, text: 'ab\ncd', caret: 1);
    state.runLineCommand(LineCommand.duplicateDown);
    await tester.pump();
    expect(buffer.text, 'ab\nab\ncd');
    expect(state.selection, const SelectionModel.at(4));
    state.undo();
    await tester.pump();
    expect(buffer.text, 'ab\ncd');
  });

  testWidgets('delete, insert and select', (tester) async {
    final (state, buffer, _) = await _pump(tester, text: '- a\n- b', caret: 1);
    state.runLineCommand(LineCommand.insertBelow);
    await tester.pump();
    expect(buffer.text, '- a\n- \n- b');
    expect(state.selection, const SelectionModel.at(6));
    state.runLineCommand(LineCommand.delete);
    await tester.pump();
    expect(buffer.text, '- a\n- b');
    state.runLineCommand(LineCommand.select);
    await tester.pump();
    expect(state.selection.start, 4);
    expect(state.selection.end, buffer.length);
  });

  testWidgets('a folded heading moves with its section and stays folded', (
    tester,
  ) async {
    final (state, buffer, _) = await _pump(tester);
    state.toggleFold(0);
    await tester.pump();
    expect(state.isFolded(0), isTrue);
    state.runLineCommand(LineCommand.moveDown);
    await tester.pump();
    expect(buffer.lineAt(0), '# Due');
    expect(buffer.lineAt(1), '# Uno');
    expect(buffer.lineAt(4), 'terza');
    expect(state.isFolded(1), isTrue);
    expect(state.isFolded(0), isFalse);
    state.undo();
    await tester.pump();
    expect(buffer.text, _note);
  });

  testWidgets('a line goes up past a folded section whole', (tester) async {
    final (state, buffer, _) = await _pump(tester);
    state.toggleFold(0);
    await tester.pump();
    // The caret is on the heading after the folded section, line 4.
    state.placeCaret(buffer.offsetOfLine(4));
    await tester.pump();
    state.runLineCommand(LineCommand.moveUp);
    await tester.pump();
    expect(buffer.lineAt(0), '# Due');
    expect(buffer.lineAt(1), '# Uno');
    expect(buffer.lineAt(4), 'terza');
    expect(state.isFolded(1), isTrue);
  });

  testWidgets('a copy of a folded heading is folded too', (tester) async {
    final (state, buffer, _) = await _pump(tester);
    state.toggleFold(0);
    await tester.pump();
    state.runLineCommand(LineCommand.duplicateDown);
    await tester.pump();
    expect(buffer.lineAt(4), '# Uno');
    expect(state.isFolded(0), isTrue);
    expect(state.isFolded(4), isTrue);
  });

  testWidgets('a comment is one step, and toggles off from inside', (
    tester,
  ) async {
    final (state, buffer, _) = await _pump(tester, text: 'ab\ncd', caret: 1);
    state.runLineCommand(LineCommand.toggleComment);
    await tester.pump();
    expect(buffer.text, '<!-- ab -->\ncd');
    expect(state.selection, const SelectionModel.at(6));
    state.runLineCommand(LineCommand.toggleComment);
    await tester.pump();
    expect(buffer.text, 'ab\ncd');
    expect(state.selection, const SelectionModel.at(1));
    state.undo();
    await tester.pump();
    expect(buffer.text, '<!-- ab -->\ncd');
    state.undo();
    await tester.pump();
    expect(buffer.text, 'ab\ncd');
  });

  testWidgets('join, case and sort are one step each', (tester) async {
    final (state, buffer, _) = await _pump(
      tester,
      text: 'c\nb\na\n\nhello world',
    );
    state.select(const SelectionModel(anchor: 0, extent: 5));
    await tester.pump();
    state.runLineCommand(LineCommand.sortAscending);
    await tester.pump();
    expect(buffer.text, 'a\nb\nc\n\nhello world');
    state.runLineCommand(LineCommand.join);
    await tester.pump();
    expect(buffer.text, 'a b c\n\nhello world');
    state.undo();
    await tester.pump();
    expect(buffer.text, 'a\nb\nc\n\nhello world');
    state.placeCaret(buffer.offsetOfLine(4) + 2);
    await tester.pump();
    state.runLineCommand(LineCommand.titleCase);
    await tester.pump();
    expect(buffer.lineAt(4), 'Hello world');
    expect(state.selection, SelectionModel.at(buffer.offsetOfLine(4) + 2));
    state.undo();
    await tester.pump();
    expect(buffer.lineAt(4), 'hello world');
  });

  testWidgets('in a table in live, the key that opens a line leaves it', (
    tester,
  ) async {
    final (state, buffer, _) = await _pump(
      tester,
      text: '| a | b |\n| - | - |\n| 1 | 2 |\n\nafter',
      live: true,
      caret: 2,
    );
    state.runLineCommand(LineCommand.insertBelow);
    await tester.pump();
    expect(buffer.text, '| a | b |\n| - | - |\n| 1 | 2 |\n\nafter');
    expect(
      state.selection.extent,
      buffer.offsetOfLine(3),
      reason: 'the caret went out of the table, nothing was inserted',
    );
  });
}

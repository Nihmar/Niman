// The matching bracket on the source surface (#1405): the bracket next to the
// caret and its pair are boxed, one with no pair is told apart, a caret that
// moves among brackets moves the boxes, and *Go to matching bracket* puts the
// caret on the other one.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/markdown/edit/caret_motion.dart';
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

/// The box behind a bracket that has its pair, and behind one that has not.
final Color _paired = const Color(0xFF999999).withValues(alpha: 0.4);
final Color _alone = ThemeData().colorScheme.error.withValues(alpha: 0.4);

Future<MarkdownSourceViewState> _pump(
  WidgetTester tester,
  String text, {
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
          key: UniqueKey(),
          buffer: buffer,
          surface: surface,
          look: SourceLook(theme: _theme, hideMarkers: live),
        ),
      ),
    ),
  );
  await tester.pump();
  return tester.state<MarkdownSourceViewState>(find.byType(MarkdownSourceView));
}

/// The runs painted with [color] behind them.
List<String> _boxed(WidgetTester tester, Color color) => <String>[
  for (final text in tester.widgetList<RichText>(
    find.descendant(
      of: find.byType(MarkdownSourceView),
      matching: find.byType(RichText),
    ),
  ))
    ..._runs(text.text, color),
];

Iterable<String> _runs(InlineSpan span, Color color) sync* {
  if (span is! TextSpan) return;
  if (span.style?.background?.color.toARGB32() == color.toARGB32() &&
      span.text != null) {
    yield span.text!;
  }
  for (final child in span.children ?? const <InlineSpan>[]) {
    yield* _runs(child, color);
  }
}

void main() {
  testWidgets('a bracket next to the caret is boxed with its pair', (
    tester,
  ) async {
    await _pump(tester, 'f(a, b)', caret: 2);
    expect(_boxed(tester, _paired), ['(', ')']);
    expect(_boxed(tester, _alone), isEmpty);
  });

  testWidgets('a bracket that nothing balances is told apart', (tester) async {
    await _pump(tester, 'f(a', caret: 2);
    expect(_boxed(tester, _alone), ['(']);
    expect(_boxed(tester, _paired), isEmpty);
  });

  testWidgets('no bracket next to the caret, no box', (tester) async {
    await _pump(tester, 'f(a, b)', caret: 4);
    expect(_boxed(tester, _paired), isEmpty);
    expect(_boxed(tester, _alone), isEmpty);
  });

  testWidgets('a caret that steps among brackets moves the boxes', (
    tester,
  ) async {
    final state = await _pump(tester, 'x [a] (b)');
    expect(_boxed(tester, _paired), isEmpty);
    for (var i = 0; i < 3; i++) {
      state.moveCaretBy(CaretMotion.characterRight);
    }
    await tester.pump();
    expect(_boxed(tester, _paired), ['[', ']']);
    for (var i = 0; i < 4; i++) {
      state.moveCaretBy(CaretMotion.characterRight);
    }
    await tester.pump();
    expect(_boxed(tester, _paired), ['(', ')']);
    for (var i = 0; i < 6; i++) {
      state.moveCaretBy(CaretMotion.characterLeft);
    }
    await tester.pump();
    expect(_boxed(tester, _paired), isEmpty);
  });

  testWidgets('a selection boxes none', (tester) async {
    final state = await _pump(tester, 'f(a, b)', caret: 2);
    state.select(const SelectionModel(anchor: 2, extent: 4));
    await tester.pump();
    expect(_boxed(tester, _paired), isEmpty);
  });

  testWidgets('an edit that writes a pair boxes it', (tester) async {
    final state = await _pump(tester, 'ab', caret: 2);
    state.replaceText(2, 2, '(x)', caret: const SelectionModel.at(3));
    await tester.pump();
    expect(_boxed(tester, _paired), ['(', ')']);
  });

  testWidgets('a pair across the lines of a block is boxed on both', (
    tester,
  ) async {
    await _pump(tester, 'one (two\nthree)\n\nfour)', caret: 5);
    expect(_boxed(tester, _paired), ['(', ')']);
  });

  testWidgets('the pair stops at the block: another paragraph is no pair', (
    tester,
  ) async {
    await _pump(tester, 'one (two\n\nthree)', caret: 5);
    expect(_boxed(tester, _alone), ['(']);
    expect(_boxed(tester, _paired), isEmpty);
  });

  testWidgets('in prose, the brackets of a code span are not counted', (
    tester,
  ) async {
    final state = await _pump(tester, '(a `)` b)', caret: 1);
    state.runLineCommand(LineCommand.goToMatchingBracket);
    expect(state.selection, const SelectionModel.at(9));
  });

  testWidgets('in a code block everything of the block is counted', (
    tester,
  ) async {
    await _pump(tester, '```\nf(a, (b))\n```', caret: 6);
    expect(_boxed(tester, _paired), ['(', ')']);
  });

  testWidgets('live boxes the pair in code, and none in a table', (
    tester,
  ) async {
    await _pump(tester, '```\nf(a)\n```', live: true, caret: 6);
    expect(_boxed(tester, _paired), ['(', ')']);
    await _pump(tester, '| a(b) |\n| --- |\n| c |', live: true, caret: 4);
    expect(_boxed(tester, _paired), isEmpty);
    expect(_boxed(tester, _alone), isEmpty);
  });

  testWidgets('go to matching bracket goes after a closer, before an opener', (
    tester,
  ) async {
    final state = await _pump(tester, 'f(a, b) g', caret: 2);
    state.runLineCommand(LineCommand.goToMatchingBracket);
    await tester.pump();
    expect(state.selection, const SelectionModel.at(7));
    state.runLineCommand(LineCommand.goToMatchingBracket);
    await tester.pump();
    expect(state.selection, const SelectionModel.at(1));
    expect(_boxed(tester, _paired), ['(', ')']);
  });

  testWidgets('go to matching bracket does nothing without a pair', (
    tester,
  ) async {
    final state = await _pump(tester, 'f(a', caret: 2);
    state.runLineCommand(LineCommand.goToMatchingBracket);
    expect(state.selection, const SelectionModel.at(2));
    final other = await _pump(tester, 'plain', caret: 2);
    other.runLineCommand(LineCommand.goToMatchingBracket);
    expect(other.selection, const SelectionModel.at(2));
  });
}

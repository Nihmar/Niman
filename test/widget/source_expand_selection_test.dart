// Expand selection and Shrink selection in the source view, in `source` and
// in `live` (#1398).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/markdown/edit/selection_model.dart';
import 'package:niman/src/markdown/render/markdown_theme.dart';
import 'package:niman/src/markdown/render/source_view.dart';
import 'package:niman/src/markdown/source_buffer.dart';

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

const String _text =
    '# Title\n\nSome **bold *it* more** and `code`. Next one.\n';

Future<MarkdownSourceViewState> _pump(
  WidgetTester tester, {
  required bool live,
}) async {
  tester.view.physicalSize = const Size(500, 400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: MarkdownSourceView(
          buffer: SourceBuffer.fromText(_text),
          look: SourceLook(
            theme: _theme,
            showLineNumbers: false,
            hideMarkers: live,
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.tap(find.byType(MarkdownSourceView));
  await tester.pump();
  return tester.state<MarkdownSourceViewState>(find.byType(MarkdownSourceView));
}

String _selected(MarkdownSourceViewState state) =>
    _text.substring(state.selection.start, state.selection.end);

void main() {
  for (final live in <bool>[false, true]) {
    testWidgets('Expand climbs and Shrink walks back (live: $live)', (
      tester,
    ) async {
      final state = await _pump(tester, live: live);
      state.placeCaret(_text.indexOf('*it*') + 2);
      await tester.pump();
      final steps = <String>[];
      for (var i = 0; i < 6; i++) {
        expect(state.expandSelection(), isTrue);
        await tester.pump();
        steps.add(_selected(state));
      }
      expect(steps, [
        'it',
        '*it*',
        'bold *it* more',
        '**bold *it* more**',
        'Some **bold *it* more** and `code`.',
        'Some **bold *it* more** and `code`. Next one.',
      ]);
      for (var i = 4; i >= 0; i--) {
        expect(state.shrinkSelection(), isTrue);
        await tester.pump();
        expect(_selected(state), steps[i]);
      }
      expect(state.shrinkSelection(), isTrue);
      await tester.pump();
      expect(state.selection, SelectionModel.at(_text.indexOf('*it*') + 2));
      expect(state.shrinkSelection(), isFalse);
    });
  }

  testWidgets('Expand ends at the note', (tester) async {
    final state = await _pump(tester, live: false);
    state.selectAll();
    await tester.pump();
    expect(state.expandSelection(), isFalse);
  });
}

// Ctrl+Up and Ctrl+Down walk the paragraphs of the source editor on Windows
// and Linux (#1398).
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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

Future<void> _chord(
  WidgetTester tester,
  LogicalKeyboardKey key, {
  bool shift = false,
}) async {
  await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
  if (shift) await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
  await tester.sendKeyEvent(key);
  if (shift) await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
  await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
  await tester.pump();
  await tester.pump();
}

void main() {
  testWidgets(
    'Ctrl+Up and Ctrl+Down move by paragraph',
    variant: TargetPlatformVariant.only(TargetPlatform.windows),
    (tester) async {
      tester.view.physicalSize = const Size(500, 400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      const text = 'one\ntwo\n\nthree\n\nfour';
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MarkdownSourceView(
              buffer: SourceBuffer.fromText(text),
              look: const SourceLook(theme: _theme, showLineNumbers: false),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.tap(find.byType(MarkdownSourceView));
      await tester.pump();
      final state = tester.state<MarkdownSourceViewState>(
        find.byType(MarkdownSourceView),
      )..placeCaret(5);
      await tester.pump();
      await tester.pump();
      final three = text.indexOf('three');
      await _chord(tester, LogicalKeyboardKey.arrowDown);
      expect(state.selection, SelectionModel.at(three));
      await _chord(tester, LogicalKeyboardKey.arrowDown);
      expect(state.selection, SelectionModel.at(text.indexOf('four')));
      await _chord(tester, LogicalKeyboardKey.arrowUp);
      expect(state.selection, SelectionModel.at(three));
      await _chord(tester, LogicalKeyboardKey.arrowUp, shift: true);
      expect(state.selection, SelectionModel(anchor: three, extent: 0));
    },
  );
}

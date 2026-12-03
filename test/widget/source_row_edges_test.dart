// Home and End go to the edge of the wrapped row the caret is drawn on, and
// again at that edge to the line's own (#1390).
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/markdown/edit/caret_motion.dart';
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

Future<MarkdownSourceViewState> _pump(
  WidgetTester tester,
  String text, {
  bool live = false,
}) async {
  tester.view.physicalSize = const Size(300, 600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: MarkdownSourceView(
          buffer: SourceBuffer.fromText(text),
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

Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump();
}

Future<void> _place(
  WidgetTester tester,
  MarkdownSourceViewState state,
  int offset,
) async {
  state.placeCaret(offset);
  await _settle(tester);
}

/// The rows of the first line, as `(start, end, top)`: each character's box
/// asked of the paragraph one by one, the obviously-correct slow way, the top
/// in global coordinates. The rows depend on where the caret stands, `live`
/// drawing the markers of the word it is in.
List<(int, int, double)> _rows(WidgetTester tester, int length) {
  // The first line's own paragraph, not the first one drawn: a list item of
  // two lines has a fold arrow before it, an icon drawn as a paragraph too.
  final paragraph = tester
      .renderObjectList<RenderParagraph>(
        find.descendant(
          of: find.byType(MarkdownSourceView),
          matching: find.byType(RichText),
        ),
      )
      .firstWhere(
        (paragraph) => paragraph.text.toPlainText().length == length,
        orElse: () => throw TestFailure('no paragraph of $length characters'),
      );
  final shift = paragraph.localToGlobal(Offset.zero).dy;
  final rows = <(int, int, double)>[];
  double? bottom;
  for (var i = 0; i < length; i++) {
    final box = paragraph
        .getBoxesForSelection(
          TextSelection(baseOffset: i, extentOffset: i + 1),
          boxHeightStyle: ui.BoxHeightStyle.max,
        )
        .first;
    if (bottom == null || box.toRect().center.dy > bottom) {
      if (rows.isNotEmpty) {
        final (start, _, top) = rows.last;
        rows.last = (start, i, top);
      }
      rows.add((i, length, box.top + shift));
      bottom = box.bottom;
    }
  }
  return rows;
}

/// The row of the first line the caret at [at] is on.
(int, int, double) _rowAt(WidgetTester tester, int length, int at) =>
    _rows(tester, length).lastWhere((row) => row.$1 <= at);

int _firstLine(String text) =>
    !text.contains('\n') ? text.length : text.indexOf('\n');

void _expectFor(
  String name,
  String text, {
  bool live = false,
  bool steady = true,
}) {
  group(name, () {
    testWidgets('Home and End go to the edges of the row', (tester) async {
      final state = await _pump(tester, text, live: live);
      final length = _firstLine(text);
      final rows = _rows(tester, length).length;
      expect(rows, greaterThan(3), reason: 'the line wraps');
      // Every row but the first, a few places in it.
      for (var at = 1; at < length; at += 7) {
        await _place(tester, state, at);
        final (start, end, top) = _rowAt(tester, length, at);
        if (start == 0 || at == start || at == end) continue;
        state.moveCaretBy(CaretMotion.rowTextStart);
        await _settle(tester);
        expect(state.selection.extent, start, reason: 'Home from $at');
        expect(state.caretRect!.top, closeTo(top, 2));
        await _place(tester, state, at);
        state.moveCaretBy(CaretMotion.rowEnd);
        await _settle(tester);
        expect(state.selection.extent, end, reason: 'End from $at');
        // The caret is drawn on the row it went to, not the next one.
        expect(
          state.caretRect!.top,
          closeTo(top, 2),
          reason: 'End from $at is drawn at the end of its row',
        );
      }
    });

    // A caret that moves reveals the markers of its word, and the rows move:
    // these follow it step by step, so they are for a layout that does not.
    if (!steady) return;
    testWidgets("pressed again, they go to the line's ends", (tester) async {
      final state = await _pump(tester, text, live: live);
      final length = _firstLine(text);
      final starts = [for (final row in _rows(tester, length)) row.$1];
      final mid = starts[2] + 3;
      await _place(tester, state, mid);
      state.moveCaretBy(CaretMotion.rowEnd);
      await _settle(tester);
      expect(state.selection.extent, starts[3]);
      state.moveCaretBy(CaretMotion.rowEnd);
      await _settle(tester);
      expect(state.selection.extent, length, reason: 'the second End');
      await _place(tester, state, mid);
      state.moveCaretBy(CaretMotion.rowTextStart);
      await _settle(tester);
      expect(state.selection.extent, starts[2]);
      state.moveCaretBy(CaretMotion.rowTextStart);
      await _settle(tester);
      final textStart = state.selection.extent;
      expect(textStart, lessThan(starts[1]), reason: "the line's own Home");
      state.moveCaretBy(CaretMotion.rowTextStart);
      await _settle(tester);
      expect(state.selection.extent, 0, reason: 'and then column 0, as today');
    });

    testWidgets("on the first row they are the line's, as before", (
      tester,
    ) async {
      final state = await _pump(tester, text, live: live);
      await _place(tester, state, 6);
      state.moveCaretBy(CaretMotion.rowTextStart);
      await _settle(tester);
      final textStart = state.selection.extent;
      expect(textStart, lessThan(6));
      state.moveCaretBy(CaretMotion.rowTextStart);
      await _settle(tester);
      expect(state.selection.extent, 0);
    });

    testWidgets('Shift keeps the anchor', (tester) async {
      final state = await _pump(tester, text, live: live);
      final length = _firstLine(text);
      final starts = [for (final row in _rows(tester, length)) row.$1];
      final mid = starts[2] + 3;
      await _place(tester, state, mid);
      state.moveCaretBy(CaretMotion.rowEnd, extend: true);
      await _settle(tester);
      expect(state.selection, SelectionModel(anchor: mid, extent: starts[3]));
      // The extent is drawn at the end of its row: the next End goes on.
      state.moveCaretBy(CaretMotion.rowEnd, extend: true);
      await _settle(tester);
      expect(state.selection, SelectionModel(anchor: mid, extent: length));
      await _place(tester, state, mid);
      state.moveCaretBy(CaretMotion.rowTextStart, extend: true);
      await _settle(tester);
      expect(state.selection, SelectionModel(anchor: mid, extent: starts[2]));
    });

    testWidgets('the keys', (tester) async {
      final state = await _pump(tester, text, live: live);
      final length = _firstLine(text);
      final starts = [for (final row in _rows(tester, length)) row.$1];
      await _place(tester, state, starts[1] + 2);
      await tester.sendKeyEvent(LogicalKeyboardKey.end);
      await _settle(tester);
      expect(state.selection.extent, starts[2]);
      await tester.sendKeyEvent(LogicalKeyboardKey.home);
      await _settle(tester);
      expect(state.selection.extent, starts[1]);
    });

    testWidgets('Down from the end of a row goes to the next row', (
      tester,
    ) async {
      final state = await _pump(tester, text, live: live);
      final length = _firstLine(text);
      final starts = [for (final row in _rows(tester, length)) row.$1];
      await _place(tester, state, starts[1] + 2);
      state.moveCaretBy(CaretMotion.rowEnd);
      await _settle(tester);
      final top = state.caretRect!.top;
      state.moveCaretVertically(1);
      await _settle(tester);
      expect(state.caretRect!.top, greaterThan(top + 5));
      expect(state.selection.extent, greaterThan(starts[2]));
    });
  });
}

void main() {
  final prose = List.filled(30, 'parola').join(' ');
  _expectFor('a paragraph', '$prose\nnext\n');
  _expectFor('a list item', '- $prose\nnext\n');
  _expectFor('a paragraph in live', '$prose\nnext\n', live: true);
  _expectFor('a list item in live', '- $prose\nnext\n', live: true);
  _expectFor(
    'emphasis in live',
    '${List.filled(14, 'una **parola** e *due* qui').join(' ')}\nnext\n',
    live: true,
    steady: false,
  );

  testWidgets('a short line goes to its own ends', (tester) async {
    final state = await _pump(tester, 'one two\nthree\n');
    await _place(tester, state, 4);
    state.moveCaretBy(CaretMotion.rowEnd);
    await _settle(tester);
    expect(state.selection.extent, 7);
    state.moveCaretBy(CaretMotion.rowTextStart);
    await _settle(tester);
    expect(state.selection.extent, 0);
  });
}

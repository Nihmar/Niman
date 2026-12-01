// The caret in a live table's cell stands on the line its text is drawn on
// (#1409): a row is drawn inside the cell's vertical padding, and the caret
// was painted from the row's top, the padding too high.
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/markdown/edit/selection_model.dart';
import 'package:niman/src/markdown/render/caret_painters.dart';
import 'package:niman/src/markdown/render/markdown_theme.dart';
import 'package:niman/src/markdown/source_buffer.dart';
import 'package:niman/src/markdown/surface.dart';

// A left, a centred and a right-aligned column, and a control line.
const String _note =
    'plain control line\n\n'
    '| Name | Mid | Amount |\n'
    '|:---|:---:|---:|\n'
    '| Righe documento | centred | 649 |\n'
    '| Unita supplementari | mid | 46 |\n';

/// A table too wide for the pane: its cells wrap in fitted columns.
const String _wrapped =
    '| head | second |\n|---|---|\n'
    '| a first cell far too long for the pane, and still going further |'
    ' second |\n';

/// Where the caret is painted, in global coordinates.
Rect _painted(WidgetTester tester) {
  final paints = find.byWidgetPredicate(
    (widget) =>
        widget is CustomPaint && widget.foregroundPainter is CaretPainter,
  );
  expect(paints, findsOneWidget, reason: 'one line holds the caret');
  final painter =
      tester.widget<CustomPaint>(paints).foregroundPainter! as CaretPainter;
  final box = tester.renderObject<RenderBox>(paints);
  final local = painter.rect.value!.shift(
    painter.shift + painter.pieceShift!.value,
  );
  return local.shift(box.localToGlobal(Offset.zero));
}

/// The line box of the text at [offset] of [paragraph], in global
/// coordinates: as tall as the tallest run on the visual line.
Rect _lineBox(RenderParagraph paragraph, int offset) {
  final length = paragraph.text.toPlainText().length;
  final boxes = paragraph.getBoxesForSelection(
    TextSelection(
      baseOffset: (offset - 1).clamp(0, length),
      extentOffset: (offset + 1).clamp(0, length),
    ),
    boxHeightStyle: ui.BoxHeightStyle.max,
  );
  final at = paragraph.getOffsetForCaret(
    TextPosition(offset: offset),
    Rect.zero,
  );
  var nearest = boxes.first.toRect();
  for (final box in boxes) {
    if ((box.top - at.dy).abs() < (nearest.top - at.dy).abs()) {
      nearest = box.toRect();
    }
  }
  return nearest.shift(paragraph.localToGlobal(Offset.zero));
}

Future<void> _pump(
  WidgetTester tester,
  String note,
  int caret, {
  double scale = 1,
  bool wide = true,
}) async {
  // A pane wide enough for the table to fit it, whatever the text size.
  if (wide) {
    tester.view.physicalSize = const Size(1800, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }
  await tester.pumpWidget(
    MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(scale)),
        child: Scaffold(
          body: Builder(
            builder: (context) => MarkdownSurface(
              buffer: SourceBuffer.fromText(note),
              mode: MarkdownSurfaceMode.live,
              theme: markdownThemeOf(context, scaler: TextScaler.linear(scale)),
              selection: SelectionModel.at(caret),
              showLineNumbers: false,
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump();
}

/// Pumps [note] with the caret [after] the first [needle] and checks the
/// painted caret against the line box of the paragraph holding [needle].
Future<void> _check(
  WidgetTester tester,
  String note,
  String needle,
  int after, {
  double scale = 1,
  bool wide = true,
}) async {
  final at = note.indexOf(needle) + after;
  await _pump(tester, note, at, scale: scale, wide: wide);
  final paragraph = tester
      .renderObjectList<RenderParagraph>(find.byType(RichText))
      .firstWhere((p) => p.text.toPlainText().contains(needle));
  final inside = paragraph.text.toPlainText().indexOf(needle) + after;
  final expected = _lineBox(paragraph, inside);
  final caret = _painted(tester);
  expect(caret.top, closeTo(expected.top, 0.5), reason: '$needle +$after top');
  expect(
    caret.bottom,
    closeTo(expected.bottom, 0.5),
    reason: '$needle +$after bottom',
  );
}

void main() {
  for (final scale in <double>[1, 1.6]) {
    group('at a text scale of $scale', () {
      testWidgets('a paragraph line, the control', (tester) async {
        await _check(tester, _note, 'plain', 5, scale: scale);
      });

      testWidgets('the header row', (tester) async {
        await _check(tester, _note, 'Name', 4, scale: scale);
        await _check(tester, _note, 'Amount', 3, scale: scale);
      });

      testWidgets('a left-aligned cell', (tester) async {
        await _check(tester, _note, 'Righe documento', 15, scale: scale);
        await _check(tester, _note, 'Unita', 2, scale: scale);
      });

      testWidgets('a centred cell', (tester) async {
        await _check(tester, _note, 'centred', 7, scale: scale);
        await _check(tester, _note, 'mid', 1, scale: scale);
      });

      testWidgets('a right-aligned cell', (tester) async {
        await _check(tester, _note, '649', 3, scale: scale);
        await _check(tester, _note, '46', 1, scale: scale);
        await _check(tester, _note, '46', 2, scale: scale);
      });

      testWidgets('a cell of a row wrapped in fitted columns', (tester) async {
        tester.view.physicalSize = const Size(320, 400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await _check(tester, _wrapped, 'still', 5, scale: scale, wide: false);
        await _check(tester, _wrapped, 'head', 2, scale: scale, wide: false);
      });
    });
  }
}

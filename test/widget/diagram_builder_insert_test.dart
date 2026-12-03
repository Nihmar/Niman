// The Diagram command with a builder (#1415): a kind that has one opens it,
// Insert writes the fence at the caret as one undo step, in source and in
// live, and any other kind still drops its starter.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/diagrams/diagram_painter.dart';
import 'package:niman/src/editor/diagram_kind.dart';
import 'package:niman/src/markdown/render/markdown_theme.dart';
import 'package:niman/src/markdown/source_buffer.dart';
import 'package:niman/src/markdown/surface.dart';
import 'package:niman/src/markdown/surface_controller.dart';
import 'package:niman/src/preview/math_cache.dart';
import 'package:niman/src/ui/note_diagram_insert.dart';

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

const String _note = 'Intro\n\nOutro\n';

final class _Rig {
  new(this.surface, this.insert, this.focused);

  final MarkdownSurfaceController surface;
  final NoteDiagramInsert insert;
  final List<int> focused;
}

Future<_Rig> _pump(WidgetTester tester, MarkdownSurfaceMode mode) async {
  tester.view.physicalSize = const Size(1200, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final buffer = SourceBuffer.fromText(_note);
  final surface = MarkdownSurfaceController(buffer, caret: 'Intro'.length);
  final focused = <int>[];
  late BuildContext noteContext;
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Column(
          children: [
            Builder(
              builder: (context) {
                noteContext = context;
                return const SizedBox.shrink();
              },
            ),
            Expanded(
              child: MarkdownSurface(
                buffer: buffer,
                mode: mode,
                theme: _theme,
                showLineNumbers: false,
                mathCache: MathCache(),
                surface: surface,
              ),
            ),
          ],
        ),
      ),
    ),
  );
  await tester.pump();
  final insert = NoteDiagramInsert(
    surface: () => surface,
    canInsert: () => true,
    context: () => noteContext,
    mounted: () => true,
    focus: () => focused.add(focused.length),
  );
  return _Rig(surface, insert, focused);
}

Iterable<DiagramPainter> _painters(WidgetTester tester) => tester
    .widgetList<CustomPaint>(find.byType(CustomPaint))
    .map((paint) => paint.painter)
    .whereType<DiagramPainter>();

/// The surface keeps a caret blinking, so the frames are given, not awaited.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 14; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

void main() {
  for (final mode in [MarkdownSurfaceMode.source, MarkdownSurfaceMode.live]) {
    group('in $mode', () {
      testWidgets('Insert writes the fence at the caret, as one undo step', (
        tester,
      ) async {
        final rig = await _pump(tester, mode);
        rig.insert.onKindChosen(DiagramKind.pie);
        await _settle(tester);
        await tester.tap(find.byKey(const Key('slice-label-0')));
        await tester.enterText(find.byKey(const Key('slice-label-0')), 'Birds');
        await tester.pump();
        await tester.tap(find.byKey(const Key('builder-insert')));
        await _settle(tester);

        final text = rig.surface.buffer.text;
        expect(
          text,
          'Intro\n\n```mermaid\npie\n  title Pets\n  "Birds" : 6\n'
          '  "Cats" : 4\n  "Fish" : 2\n```\n\nOutro\n',
        );
        // The caret is on the line after the closing fence, and the editor
        // has the focus again.
        expect(rig.surface.selection.caret, text.indexOf('```\n\nOutro') + 4);
        expect(rig.focused, isNotEmpty);

        expect(rig.surface.undo(), isTrue);
        expect(rig.surface.buffer.text, _note);
        expect(rig.surface.undo(), isFalse);
      });

      testWidgets('leaving the builder writes nothing', (tester) async {
        final rig = await _pump(tester, mode);
        rig.insert.onKindChosen(DiagramKind.flowchart);
        await _settle(tester);
        await tester.tap(find.byKey(const Key('builder-close')));
        await _settle(tester);
        expect(rig.surface.buffer.text, _note);
        expect(rig.focused, isNotEmpty);
      });
    });
  }

  testWidgets('in live the fence is drawn once the caret is after it', (
    tester,
  ) async {
    final rig = await _pump(tester, MarkdownSurfaceMode.live);
    rig.insert.onKindChosen(DiagramKind.sequence);
    await _settle(tester);
    await tester.tap(find.byKey(const Key('builder-insert')));
    await _settle(tester);
    expect(rig.surface.buffer.text, contains('sequenceDiagram'));
    expect(_painters(tester), isNotEmpty);
  });

  testWidgets('a kind without a builder still drops its starter', (
    tester,
  ) async {
    final rig = await _pump(tester, MarkdownSurfaceMode.source);
    rig.insert.onKindChosen(DiagramKind.timeline);
    await _settle(tester);
    expect(find.byKey(const Key('builder-insert')), findsNothing);
    expect(rig.surface.buffer.text, contains('timeline'));
  });

  testWidgets('the picker marks the three builders and opens one', (
    tester,
  ) async {
    final rig = await _pump(tester, MarkdownSurfaceMode.source);
    unawaited(rig.insert.open());
    await _settle(tester);
    expect(find.byKey(const Key('diagram-opens-builder')), findsNWidgets(3));
    await tester.tap(find.byKey(const Key('diagram-kind-pie')));
    await _settle(tester);
    expect(find.text('New pie chart'), findsOne);
  });
}

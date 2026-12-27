// The Diagram command with a builder (#1415): a kind that has one opens it,
// Insert writes the fence at the caret as one undo step, in source and in
// live, and any other kind still drops its starter.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/diagrams/diagram_painter.dart';
import 'package:niman/src/editor/diagram_kind.dart';
import 'package:niman/src/markdown/surface.dart';
import 'package:niman/src/ui/diagram_builder/diagram_builder.dart';

import 'diagram_note_rig.dart';

const String _note = 'Intro\n\nOutro\n';

Iterable<DiagramPainter> _painters(WidgetTester tester) => tester
    .widgetList<CustomPaint>(find.byType(CustomPaint))
    .map((paint) => paint.painter)
    .whereType<DiagramPainter>();

void main() {
  for (final mode in [MarkdownSurfaceMode.source, MarkdownSurfaceMode.live]) {
    group('in $mode', () {
      testWidgets('Insert writes the fence at the caret, as one undo step', (
        tester,
      ) async {
        final rig = await pumpNote(tester, mode);
        rig.insert.onKindChosen(DiagramKind.pie);
        await settleFrames(tester);
        await tester.tap(find.byKey(const Key('slice-label-0')));
        await tester.enterText(find.byKey(const Key('slice-label-0')), 'Birds');
        await tester.pump();
        await tester.tap(find.byKey(const Key('builder-insert')));
        await settleFrames(tester);

        final text = rig.surface.buffer.text;
        expect(
          text,
          'Intro\n\n```mermaid\npie\n  title Pets\n  "Birds" : 6\n'
          '  "Cats" : 4\n  "Fish" : 2\n```\n\nOutro\n',
        );
        // The caret is on the line after the closing fence, and the editor
        // has the focus again.
        expect(rig.surface.selection.caret, text.indexOf('```\n\nOutro') + 4);
        expect(rig.focused, isPositive);

        expect(rig.surface.undo(), isTrue);
        expect(rig.surface.buffer.text, _note);
        expect(rig.surface.undo(), isFalse);
      });

      testWidgets('leaving the builder writes nothing', (tester) async {
        final rig = await pumpNote(tester, mode);
        rig.insert.onKindChosen(DiagramKind.flowchart);
        await settleFrames(tester);
        await tester.tap(find.byKey(const Key('builder-close')));
        await settleFrames(tester);
        expect(rig.surface.buffer.text, _note);
        expect(rig.focused, isPositive);
      });
    });
  }

  testWidgets('in live the fence is drawn once the caret is after it', (
    tester,
  ) async {
    final rig = await pumpNote(tester, MarkdownSurfaceMode.live);
    rig.insert.onKindChosen(DiagramKind.sequence);
    await settleFrames(tester);
    await tester.tap(find.byKey(const Key('builder-insert')));
    await settleFrames(tester);
    expect(rig.surface.buffer.text, contains('sequenceDiagram'));
    expect(_painters(tester), isNotEmpty);
  });

  testWidgets('a kind without a builder still drops its starter', (
    tester,
  ) async {
    final rig = await pumpNote(tester, MarkdownSurfaceMode.source);
    rig.insert.onKindChosen(DiagramKind.journey);
    await settleFrames(tester);
    expect(find.byKey(const Key('builder-insert')), findsNothing);
    expect(rig.surface.buffer.text, contains('journey'));
  });

  testWidgets('the picker marks the kinds with a builder and opens one', (
    tester,
  ) async {
    final rig = await pumpNote(tester, MarkdownSurfaceMode.source);
    unawaited(rig.insert.open());
    await settleFrames(tester);
    expect(
      find.byKey(const Key('diagram-opens-builder')),
      findsNWidgets(DiagramKind.values.where(diagramKindHasBuilder).length),
    );
    await tester.tap(find.byKey(const Key('diagram-kind-pie')));
    await settleFrames(tester);
    expect(find.text('New pie chart'), findsOne);
  });
}

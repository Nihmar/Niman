// The builder's preview (#1415): drawn by the engine from the text written,
// a tap on a box selects its row, a selected step carries its + handles.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/diagrams/builder/draft_read.dart';
import 'package:niman/src/diagrams/builder/draft_reader.dart';
import 'package:niman/src/diagrams/builder/flowchart_draft.dart';
import 'package:niman/src/diagrams/builder/sequence_draft.dart';
import 'package:niman/src/diagrams/diagram_cache.dart';
import 'package:niman/src/diagrams/diagram_drawing.dart';
import 'package:niman/src/diagrams/diagram_painter.dart';
import 'package:niman/src/editor/diagram_kind.dart';
import 'package:niman/src/ui/diagram_builder/flowchart_step_row.dart';

import 'diagram_builder_harness.dart';

Finder _key(String key) => find.byKey(Key(key));

bool _selected(WidgetTester tester, String id) => tester
    .widget<FlowchartStepRow>(
      find.byType(FlowchartStepRow).at('ABCDEFG'.indexOf(id)),
    )
    .selected;

void main() {
  testWidgets('it draws what the text says, through no shared cache', (
    tester,
  ) async {
    final before = diagramCache.length;
    await openBuilder(tester, DiagramKind.flowchart);
    await tester.tap(_key('flowchart-add-step'));
    await tester.pump();
    await settlePreview(tester);
    expect(_key('builder-preview-canvas'), findsOne);
    expect(diagramCache.length, before);
    final paint = tester.widget<CustomPaint>(
      find
          .descendant(
            of: _key('builder-preview-canvas'),
            matching: find.byType(CustomPaint),
          )
          .first,
    );
    expect(paint.size.width, greaterThan(0));
  });

  testWidgets('a draft with nothing to draw says so calmly, then draws', (
    tester,
  ) async {
    await openBuilder(tester, DiagramKind.pie);
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.byTooltip('More actions').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete').last);
      await tester.pumpAndSettle();
    }
    await settlePreview(tester);
    expect(
      find.text('Add a slice with a value above zero to see the pie.'),
      findsOne,
    );
    expect(_key('builder-preview-canvas'), findsNothing);
    await tester.tap(_key('pie-add-slice'));
    await settlePreview(tester);
    expect(_key('builder-preview-canvas'), findsOne);
  });

  testWidgets('the preview waits for the edits to pause', (tester) async {
    await openBuilder(tester, DiagramKind.pie);
    CustomPaint paint() => tester.widget<CustomPaint>(
      find
          .descendant(
            of: _key('builder-preview-canvas'),
            matching: find.byType(CustomPaint),
          )
          .first,
    );
    DiagramDrawing drawing() => (paint().painter! as DiagramPainter).drawing;
    final first = drawing();
    await tester.enterText(_key('slice-label-0'), 'Birds');
    await tester.pump(const Duration(milliseconds: 50));
    expect(identical(drawing(), first), isTrue);
    await settlePreview(tester);
    expect(identical(drawing(), first), isFalse);
  });

  testWidgets('a tap on a box selects its step, and the handles add a step '
      'joined to it', (tester) async {
    await openBuilder(tester, DiagramKind.flowchart);
    expect(_key('builder-add-after'), findsNothing);
    await tester.tapAt(previewPoint(tester, 'C'));
    await tester.pumpAndSettle();
    expect(_selected(tester, 'C'), isTrue);
    expect(_selected(tester, 'A'), isFalse);
    expect(_key('builder-add-after'), findsOne);

    await tester.tap(_key('builder-add-after'));
    await tester.pump();
    await settlePreview(tester);
    final chart =
        (readDraft(mermaidText(tester)) as DraftOk).draft as FlowchartDraft;
    expect(chart.steps.length, 4);
    expect(chart.arrows.last.from, 'C');
    expect(chart.arrows.last.to, 'D');
    expect(_selected(tester, 'D'), isTrue);
  });

  testWidgets('the handle beside adds a sibling, where the step has a '
      'predecessor', (tester) async {
    await openBuilder(tester, DiagramKind.flowchart);
    // A step nothing leads to has no sibling to make.
    await tester.tap(_key('flowchart-add-step'));
    await settlePreview(tester);
    await tester.tapAt(previewPoint(tester, 'D'));
    await tester.pumpAndSettle();
    expect(_key('builder-add-after'), findsOne);
    expect(_key('builder-add-beside'), findsNothing);

    await tester.tapAt(previewPoint(tester, 'C'));
    await tester.pumpAndSettle();
    await tester.tap(_key('builder-add-beside'));
    await tester.pump();
    await settlePreview(tester);
    final chart =
        (readDraft(mermaidText(tester)) as DraftOk).draft as FlowchartDraft;
    expect(chart.arrows.last.from, 'B');
    expect(chart.arrows.last.to, 'E');
  });

  testWidgets('a tap on a participant selects its chip', (tester) async {
    await openBuilder(tester, DiagramKind.sequence);
    await tester.tapAt(previewPoint(tester, 'Bob'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<ChoiceChip>(_key('participant-chip-Bob')).selected,
      isTrue,
    );
    expect(
      tester.widget<ChoiceChip>(_key('participant-chip-Alice')).selected,
      isFalse,
    );
    final draft =
        (readDraft(mermaidText(tester)) as DraftOk).draft as SequenceDraft;
    expect(draft.participants.length, 2);
  });

  testWidgets('Fit puts a zoomed preview back', (tester) async {
    await openBuilder(tester, DiagramKind.flowchart);
    final canvas = _key('builder-preview-canvas');
    final fitted = tester.getRect(canvas);
    await tester.timedDrag(
      find.byKey(const Key('builder-preview-canvas')),
      const Offset(60, 40),
      const Duration(milliseconds: 300),
    );
    await tester.pumpAndSettle();
    expect(tester.getRect(canvas), isNot(fitted));
    await tester.tap(_key('builder-fit'));
    await tester.pumpAndSettle();
    expect(tester.getRect(canvas).topLeft.dx, closeTo(fitted.topLeft.dx, 1));
    expect(tester.getRect(canvas).topLeft.dy, closeTo(fitted.topLeft.dy, 1));
  });
}

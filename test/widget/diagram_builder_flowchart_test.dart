// The flowchart builder (#1415): steps and arrows as two lists, what adds
// to them, the arrow sheet, and what deleting a step takes with it.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/diagrams/builder/arrow_draft.dart';
import 'package:niman/src/diagrams/builder/draft_read.dart';
import 'package:niman/src/diagrams/builder/draft_reader.dart';
import 'package:niman/src/diagrams/builder/flowchart_draft.dart';
import 'package:niman/src/diagrams/builder/step_draft.dart';
import 'package:niman/src/editor/diagram_kind.dart';

import 'diagram_builder_harness.dart';

Finder _key(String key) => find.byKey(Key(key));

/// The flowchart the builder's text reads back as.
FlowchartDraft _written(WidgetTester tester) {
  final read = readDraft(mermaidText(tester));
  return (read as DraftOk).draft as FlowchartDraft;
}

Future<void> _openArrows(WidgetTester tester) async {
  await tester.tap(find.textContaining('Arrows '));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('it starts from the starter: its steps, with their ids', (
    tester,
  ) async {
    await openBuilder(tester, DiagramKind.flowchart);
    expect(find.text('New flowchart'), findsOne);
    expect(find.text('Steps 3'), findsOne);
    expect(find.text('Arrows 3'), findsOne);
    expect(_key('step-label-A'), findsOne);
    expect(_key('step-id-C'), findsOne);
    expect(_written(tester).steps.length, 3);
  });

  testWidgets('a label and a shape are edited, and the id stays', (
    tester,
  ) async {
    await openBuilder(tester, DiagramKind.flowchart);
    await tester.enterText(_key('step-label-A'), 'Begin');
    await tester.tap(_key('step-shape-A'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Circle').last);
    await tester.pumpAndSettle();
    final step = _written(tester).step('A')!;
    expect(step.label, 'Begin');
    expect(step.shape, StepShape.circle);
  });

  testWidgets('the direction control turns the chart', (tester) async {
    await openBuilder(tester, DiagramKind.flowchart);
    await tester.tap(find.byTooltip('Right'));
    await tester.pumpAndSettle();
    expect(_written(tester).direction, FlowchartDirection.right);
  });

  testWidgets('Step and Choice add a row with its label ready', (tester) async {
    await openBuilder(tester, DiagramKind.flowchart);
    await tester.tap(_key('flowchart-add-step'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<TextField>(_key('step-label-D')).focusNode!.hasFocus,
      isTrue,
    );
    await tester.tap(_key('flowchart-add-choice'));
    await tester.pumpAndSettle();
    final chart = _written(tester);
    expect(chart.steps.map((s) => s.id), ['A', 'B', 'C', 'D', 'E']);
    expect(chart.step('E')!.shape, StepShape.choice);
    expect(find.text('Steps 5'), findsOne);
  });

  testWidgets('a step is dragged by its handle to another place', (
    tester,
  ) async {
    await openBuilder(tester, DiagramKind.flowchart);
    await tester.timedDrag(
      find.byType(ReorderableDragStartListener).first,
      const Offset(0, 200),
      const Duration(milliseconds: 500),
    );
    await tester.pumpAndSettle();
    expect(_written(tester).steps.first.id, isNot('A'));
  });

  testWidgets('the arrows are listed, edited in a sheet and deleted', (
    tester,
  ) async {
    await openBuilder(tester, DiagramKind.flowchart);
    await _openArrows(tester);
    expect(find.text('Start → Choice'), findsOne);
    await tester.tap(find.text('Start → Choice'));
    await tester.pumpAndSettle();
    expect(find.text('Edit arrow'), findsOne);
    await tester.enterText(_key('arrow-label'), 'go');
    await tester.tap(find.text('Dotted'));
    await tester.tap(find.text('↔ Both ways'));
    await tester.tap(_key('arrow-done'));
    await tester.pumpAndSettle();
    expect(
      _written(tester).arrows.first,
      const ArrowDraft(
        from: 'A',
        to: 'B',
        label: 'go',
        line: ArrowLine.dotted,
        ends: ArrowEnds.both,
      ),
    );
    await tester.tap(find.byTooltip('More actions').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete').last);
    await tester.pumpAndSettle();
    expect(_written(tester).arrows.length, 2);
    expect(find.text('Arrows 2'), findsOne);
  });

  testWidgets('a new arrow is made in the sheet, from and to swapped', (
    tester,
  ) async {
    await openBuilder(tester, DiagramKind.flowchart);
    await tester.tap(_key('flowchart-add-arrow'));
    await tester.pumpAndSettle();
    expect(find.text('New arrow'), findsOne);
    await tester.tap(_key('arrow-swap'));
    await tester.pump();
    await tester.tap(_key('arrow-done'));
    await tester.pumpAndSettle();
    final chart = _written(tester);
    expect(chart.arrows.length, 4);
    // It left the last step for the first other one, then was swapped.
    expect(chart.arrows.last.from, 'A');
    expect(chart.arrows.last.to, 'C');
    expect(find.text('Arrows 4'), findsOne);
  });

  testWidgets('a hidden arrow offers no ends', (tester) async {
    await openBuilder(tester, DiagramKind.flowchart);
    await tester.tap(_key('flowchart-add-arrow'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hidden'));
    await tester.pump();
    final chip = tester.widget<ChoiceChip>(_key('arrowends-cross'));
    expect(chip.onSelected, isNull);
  });

  testWidgets('deleting a step with arrows warns, and takes them along', (
    tester,
  ) async {
    await openBuilder(tester, DiagramKind.flowchart);
    Future<void> deleteB() async {
      final row = find.ancestor(
        of: _key('step-label-B'),
        matching: find.byType(Row),
      );
      await tester.tap(
        find.descendant(
          of: row.first,
          matching: find.byTooltip('More actions'),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete').last);
      await tester.pumpAndSettle();
    }

    await deleteB();
    expect(find.text('Delete this step?'), findsOne);
    expect(
      find.text('Deleting it also deletes the arrows that touch it: 3.'),
      findsOne,
    );
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Cancel'),
      ),
    );
    await tester.pumpAndSettle();
    expect(_written(tester).steps.length, 3);

    await deleteB();
    await tester.tap(_key('builder-confirm'));
    await tester.pumpAndSettle();
    final chart = _written(tester);
    expect(chart.steps.map((s) => s.id), ['A', 'C']);
    expect(chart.arrows, isEmpty);
  });

  testWidgets('a step without arrows is deleted without asking, and one '
      'is duplicated', (tester) async {
    await openBuilder(tester, DiagramKind.flowchart);
    await tester.tap(_key('flowchart-add-step'));
    await tester.pumpAndSettle();
    final row = find.ancestor(
      of: _key('step-label-D'),
      matching: find.byType(Row),
    );
    await tester.tap(
      find.descendant(of: row.first, matching: find.byTooltip('More actions')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Duplicate'));
    await tester.pumpAndSettle();
    expect(_written(tester).steps.length, 5);
    await tester.tap(
      find.descendant(of: row.first, matching: find.byTooltip('More actions')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete').last);
    await tester.pumpAndSettle();
    expect(find.text('Delete this step?'), findsNothing);
    expect(_written(tester).steps.length, 4);
  });

  testWidgets('on a phone the arrow sheet is a bottom sheet', (tester) async {
    await openBuilder(tester, DiagramKind.flowchart, size: phoneSize);
    await showList(tester);
    await tester.tap(_key('flowchart-add-arrow'));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsOne);
    expect(_key('arrow-dialog'), findsNothing);
    await tester.tap(_key('arrow-cancel'));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsNothing);
  });
}

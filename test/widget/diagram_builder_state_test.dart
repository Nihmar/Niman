// The state diagram's builder (#1585): the flowchart's editor, with a state's
// own shapes, one start and one end, and notes.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/diagrams/builder/draft_part.dart';
import 'package:niman/src/diagrams/builder/draft_read.dart';
import 'package:niman/src/diagrams/builder/draft_reader.dart';
import 'package:niman/src/diagrams/builder/flowchart_draft.dart';
import 'package:niman/src/diagrams/builder/step_draft.dart';
import 'package:niman/src/editor/diagram_kind.dart';
import 'package:niman/src/ui/diagram_builder/builder_preview.dart';

import 'diagram_builder_harness.dart';

/// The **+** after the selected one.
final Finder _after = find.byTooltip(RegExp('^Add a state after this one'));

Finder _key(String key) => find.byKey(Key(key));

FlowchartDraft _written(WidgetTester tester) =>
    (readDraft(mermaidText(tester)) as DraftOk).draft as FlowchartDraft;

/// The draft itself: a start, an end and a note have an id of their own there,
/// which no text has.
FlowchartDraft _draft(WidgetTester tester) =>
    tester
            .widget<DiagramBuilderPreview>(find.byType(DiagramBuilderPreview))
            .controller
            .draft
        as FlowchartDraft;

Future<void> _tap(WidgetTester tester, Finder what) async {
  await tester.ensureVisible(what);
  await tester.tap(what);
  await tester.pumpAndSettle();
}

Future<void> _tapPart(WidgetTester tester, DraftPart part) async {
  await tester.tapAt(previewPartPoint(tester, part));
  await tester.pumpAndSettle();
}

/// Taps the last [text], one in a menu over the page.
Future<void> _choose(WidgetTester tester, String text) async {
  await tester.tap(find.text(text).last);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('it starts from the starter, a start and an end by name', (
    tester,
  ) async {
    await openBuilder(tester, DiagramKind.stateDiagram);
    expect(find.text('New state diagram'), findsOne);
    expect(find.text('States 4'), findsOne);
    expect(find.text('Arrows 4'), findsOne);
    expect(_key('step-label-Idle'), findsOne);
    expect(find.text('Start'), findsOne);
    expect(find.text('End'), findsOne);
    await _tap(tester, find.text('Arrows 4'));
    expect(find.text('Start → Idle'), findsOne);
    expect(find.text('Working → End'), findsOne);
  });

  testWidgets('a state is added, named and made a choice', (tester) async {
    await openBuilder(tester, DiagramKind.stateDiagram);
    await _tap(tester, _key('flowchart-add-step'));
    final id = _written(tester).steps
        .firstWhere(
          (s) =>
              s.shape == StepShape.rounded &&
              !{'Idle', 'Working'}.contains(s.id),
        )
        .id;
    await tester.enterText(_key('step-label-$id'), 'Broken');
    await tester.pumpAndSettle();
    expect(_written(tester).step(id)!.label, 'Broken');
    await _tap(tester, _key('step-shape-$id'));
    // Only what a state can be.
    expect(find.text('Circle'), findsNothing);
    await _choose(tester, 'Choice');
    expect(_written(tester).step(id)!.shape, StepShape.choice);
    expect(_key('step-label-$id'), findsNothing);
  });

  testWidgets('a note is put on a state, written and moved to its left', (
    tester,
  ) async {
    await openBuilder(tester, DiagramKind.stateDiagram);
    await _tapPart(tester, const DraftBox('Idle'));
    await _tap(tester, _key('selection-note'));
    final note = _written(tester).steps.last;
    expect((note.shape, note.noteOn), (StepShape.note, 'Idle'));
    expect(find.text('Note on: Idle'), findsOne);
    final field = find.descendant(
      of: find.ancestor(
        of: find.text('Note on: Idle'),
        matching: find.byType(LayoutBuilder),
      ),
      matching: find.byType(TextField),
    );
    await tester.enterText(field.first, 'waits');
    await tester.pumpAndSettle();
    await _tap(tester, _key('selection-place'));
    await _choose(tester, 'Left of');
    expect(mermaidText(tester), contains('note left of Idle : waits'));
    await _tap(tester, _key('selection-delete'));
    expect(mermaidText(tester), isNot(contains('note')));
  });

  testWidgets('an arrow has no line or ends, and does not leave the end', (
    tester,
  ) async {
    await openBuilder(tester, DiagramKind.stateDiagram);
    await _tap(tester, _key('flowchart-add-arrow'));
    expect(find.text('Dotted'), findsNothing);
    await _tap(tester, find.byKey(const ValueKey('From-Working')));
    expect(find.text('Start'), findsAtLeast(1));
    // Behind the sheet is the row, and no choice of it.
    expect(find.text('End'), findsOne);
    await _choose(tester, 'Idle');
    await tester.enterText(_key('arrow-label'), 'again');
    await _tap(tester, _key('arrow-done'));
    expect(_written(tester).arrows.last.label, 'again');
  });

  testWidgets('start and end are offered where there is none', (tester) async {
    await openBuilder(tester, DiagramKind.stateDiagram);
    await _tap(tester, _key('state-add-more'));
    expect(find.text('Fork or join'), findsOne);
    expect(
      find.widgetWithText(PopupMenuItem<VoidCallback>, 'End'),
      findsNothing,
    );
    await tester.tapAt(const Offset(4, 4));
    await tester.pumpAndSettle();
    await _tapPart(tester, const DraftBox('Working'));
    // Into a group of its own, which has none yet.
    await _tap(tester, _key('selection-group'));
    await _choose(tester, 'New group');
    expect(_written(tester).groups, hasLength(1));
    await _tap(tester, _key('state-add-more'));
    await _choose(tester, 'End');
    final ends = _written(tester).steps.where((s) => s.shape == StepShape.end);
    expect(
      ends.map((s) => s.group),
      contains(_written(tester).groups.single.id),
    );
  });

  testWidgets('on the drawing a state is added after another', (tester) async {
    await openBuilder(tester, DiagramKind.stateDiagram);
    await _tapPart(tester, const DraftBox('Working'));
    await _tap(tester, _after);
    expect(_written(tester).arrows, hasLength(5));
    expect(find.text('States 5'), findsOne);
    // An end has none.
    final end = _draft(tester).steps
        .firstWhere((s) => s.shape == StepShape.end)
        .id;
    await tester.pumpAndSettle();
    await _tapPart(tester, DraftBox(end));
    expect(_after, findsNothing);
    // Nor a text, and it goes with its arrow, asking nothing.
    await _tap(tester, _key('selection-delete'));
    expect(_written(tester).arrows, hasLength(4));
  });

  testWidgets('a state with arrows asks before it goes', (tester) async {
    await openBuilder(tester, DiagramKind.stateDiagram);
    await _tapPart(tester, const DraftBox('Working'));
    await _tap(tester, _key('selection-delete'));
    expect(find.text('Delete this state?'), findsOne);
    await _choose(tester, 'Delete');
    expect(_written(tester).step('Working'), isNull);
  });

  testWidgets('one in a note is opened, and a phone has all of it', (
    tester,
  ) async {
    const body =
        'stateDiagram-v2\n  [*] --> A\n  state "Inside" as G {\n'
        '    B --> C\n  }\n  A --> G';
    await openBuilder(
      tester,
      DiagramKind.stateDiagram,
      size: const Size(390, 780),
      body: body,
    );
    expect(find.text('Edit state diagram'), findsOne);
    await showList(tester);
    await _tap(tester, find.text('Groups 1'));
    expect(find.text('States in it: 2'), findsOne);
    expect(tester.takeException(), isNull);
  });
}

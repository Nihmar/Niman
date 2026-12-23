// The flowchart builder (#1415): steps and arrows as two lists, what adds
// to them, the arrow sheet, and what deleting a step takes with it.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/diagrams/builder/arrow_draft.dart';
import 'package:niman/src/diagrams/builder/draft_colour.dart';
import 'package:niman/src/diagrams/builder/draft_read.dart';
import 'package:niman/src/diagrams/builder/draft_reader.dart';
import 'package:niman/src/diagrams/builder/flowchart_colours.dart';
import 'package:niman/src/diagrams/builder/flowchart_draft.dart';
import 'package:niman/src/diagrams/builder/step_draft.dart';
import 'package:niman/src/editor/diagram_kind.dart';
import 'package:niman/src/ui/diagram_builder/flowchart_arrow_sheet.dart';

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

  testWidgets('a step and an arrow go up and down from their menus', (
    tester,
  ) async {
    await openBuilder(tester, DiagramKind.flowchart);
    Iterable<String> steps() => _written(tester).steps.map((s) => s.id);
    await chooseFromRow(tester, 'step-menu-A', 'Move down');
    expect(steps(), ['B', 'A', 'C']);
    // Nothing is above the first, so there is nowhere to go.
    await chooseFromRow(tester, 'step-menu-B', 'Move up');
    expect(steps(), ['B', 'A', 'C']);
    await tester.tapAt(Offset.zero);
    await tester.pumpAndSettle();
    await chooseFromRow(tester, 'step-menu-C', 'Move up');
    expect(steps(), ['B', 'C', 'A']);

    final arrows = _written(tester).arrows;
    await tester.tap(find.textContaining('Arrows '));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('More actions').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Move down'));
    await tester.pumpAndSettle();
    expect(_written(tester).arrows.take(2), [arrows[1], arrows[0]]);
  });

  testWidgets('on a narrow phone the label has the room of the id', (
    tester,
  ) async {
    await openBuilder(
      tester,
      DiagramKind.flowchart,
      size: const Size(360, 760),
      body:
          'flowchart TD\n  subgraph S["A rather long group"]\n'
          '    warehouse["Pack the order"]\n  end\n  warehouse --> B',
    );
    await showList(tester);
    final label = tester.getRect(_key('step-label-warehouse'));
    final id = tester.getRect(_key('step-id-warehouse'));
    expect(label.width, greaterThan(180));
    expect(id.top, greaterThan(label.bottom));
    expect(tester.takeException(), isNull);
  });

  testWidgets('the row chosen is said to be', (tester) async {
    final semantics = tester.ensureSemantics();
    await openBuilder(tester, DiagramKind.flowchart);
    await tester.tap(_key('step-id-B'));
    await tester.pumpAndSettle();
    bool isSelected(String id) => tester
        .widget<Semantics>(
          find
              .ancestor(
                of: _key('step-label-$id'),
                matching: find.byWidgetPredicate(
                  (w) => w is Semantics && w.properties.selected != null,
                ),
              )
              .first,
        )
        .properties
        .selected!;
    expect(isSelected('B'), isTrue);
    expect(isSelected('A'), isFalse);
    semantics.dispose();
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

  group('groups', () {
    const body =
        'flowchart TD\n  subgraph S["Shop"]\n    A["Pay"]\n  end\n'
        '  B["Bank"]\n  B --> S\n  A --> B';

    testWidgets('are listed with their title, their steps and their menu', (
      tester,
    ) async {
      await openBuilder(tester, DiagramKind.flowchart, body: body);
      expect(find.text('Shop'), findsOne, reason: 'under the id of its step');
      await tester.tap(find.text('Groups 1'));
      await tester.pumpAndSettle();
      expect(find.text('Steps in it: 1'), findsOne);
      await tester.enterText(_key('group-title-S'), 'Store');
      await chooseFromRow(
        tester,
        'group-menu-S',
        'Direction: Same as the chart',
        'Right',
      );
      await chooseFromRow(tester, 'group-menu-S', 'Color: None', 'Green');
      final chart = _written(tester);
      expect(chart.group('S')!.title, 'Store');
      expect(chart.group('S')!.direction, FlowchartDirection.right);
      expect(chart.colourOf('S')!.ready, DraftColour.green);
    });

    testWidgets('Group puts the selected step in a new one, title ready', (
      tester,
    ) async {
      await openBuilder(tester, DiagramKind.flowchart);
      await tester.tap(_key('step-id-B'));
      await tester.pumpAndSettle();
      await tester.tap(_key('flowchart-add-group'));
      await tester.pumpAndSettle();
      expect(_written(tester).step('B')!.group, 'D');
      expect(
        tester.widget<TextField>(_key('group-title-D')).focusNode!.hasFocus,
        isTrue,
      );
      // What is added next is in it too.
      await tester.tap(_key('flowchart-add-step'));
      await tester.pumpAndSettle();
      expect(_written(tester).steps.last.group, 'D');
    });

    testWidgets('a step put in one it has an arrow to asks for that', (
      tester,
    ) async {
      await openBuilder(tester, DiagramKind.flowchart, body: body);
      await chooseFromRow(tester, 'step-menu-B', 'Group: No group', 'Shop');
      expect(
        find.text(
          'An arrow cannot touch an empty group, nor join a group to what is '
          'inside it. Arrows to delete: 1.',
        ),
        findsOne,
      );
      await tester.tap(_key('builder-confirm'));
      await tester.pumpAndSettle();
      final chart = _written(tester);
      expect(chart.step('B')!.group, 'S');
      expect(chart.arrows, [const ArrowDraft(from: 'A', to: 'B')]);
    });

    testWidgets('an arrow of one with everything in it does not reach inside', (
      tester,
    ) async {
      await openBuilder(
        tester,
        DiagramKind.flowchart,
        body: 'flowchart TD\n  subgraph S["Shop"]\n    A["Pay"]\n  end',
      );
      await tester.tap(find.text('Groups 1'));
      await tester.pumpAndSettle();
      await tester.tap(_key('group-title-S'));
      await tester.pumpAndSettle();
      await tester.tap(_key('flowchart-add-arrow'));
      await tester.pumpAndSettle();
      // What is in it is not offered, nor chosen to begin with.
      expect(find.byKey(const ValueKey('To-S')), findsOne);
      await tester.tap(_key('arrow-done'));
      await tester.pumpAndSettle();
      expect(_written(tester).arrows, [const ArrowDraft(from: 'S', to: 'S')]);
    });

    testWidgets('an arrow that could not be made is off, unless it is there', (
      tester,
    ) async {
      final chart =
          (readDraft(
                'flowchart TD\nsubgraph S\nA\nend\nA --> S',
              ) as DraftOk).draft
              as FlowchartDraft;
      Future<void> pump(ArrowDraft initial) => tester.pumpWidget(
        MaterialApp(
          home: Material(
            child: ArrowEditor(
              key: ValueKey(initial),
              chart: chart,
              initial: initial,
              onDone: (_) {},
              onCancel: () {},
            ),
          ),
        ),
      );
      bool isOn() =>
          tester.widget<FilledButton>(_key('arrow-done')).onPressed != null;
      await pump(chart.arrows.single);
      expect(isOn(), isTrue, reason: 'its label may be edited');
      await tester.tap(_key('arrow-swap'));
      await tester.pump();
      expect(isOn(), isFalse);
      await tester.tap(_key('arrow-swap'));
      await tester.pump();
      expect(isOn(), isTrue);
    });

    testWidgets('a step taken out of one it leaves empty asks for its arrows', (
      tester,
    ) async {
      await openBuilder(tester, DiagramKind.flowchart, body: body);
      await chooseFromRow(tester, 'step-menu-A', 'Group: Shop', 'No group');
      expect(find.text('Delete some arrows?'), findsOne);
      await tester.tap(find.text('Cancel').last);
      await tester.pumpAndSettle();
      expect(_written(tester).step('A')!.group, 'S');
      await chooseFromRow(tester, 'step-menu-A', 'Group: Shop', 'No group');
      await tester.tap(_key('builder-confirm'));
      await tester.pumpAndSettle();
      final chart = _written(tester);
      expect(chart.step('A')!.group, isNull);
      expect(chart.arrows.map((a) => a.from), ['A']);
    });

    testWidgets('one removed keeps its steps and says which arrows go', (
      tester,
    ) async {
      await openBuilder(tester, DiagramKind.flowchart, body: body);
      await tester.tap(find.text('Groups 1'));
      await tester.pumpAndSettle();
      await chooseFromRow(tester, 'group-menu-S', 'Delete');
      expect(find.text('Remove this group?'), findsOne);
      await tester.tap(_key('builder-confirm'));
      await tester.pumpAndSettle();
      final chart = _written(tester);
      expect(chart.groups, isEmpty);
      expect(chart.steps, hasLength(2));
      expect(chart.arrows, hasLength(1));
      expect(find.textContaining('No groups yet'), findsOne);
    });

    testWidgets('an arrow reaches one, but not from what is in it', (
      tester,
    ) async {
      await openBuilder(tester, DiagramKind.flowchart, body: body);
      await _openArrows(tester);
      expect(find.text('Bank → Shop'), findsOne);
      await tester.tap(find.text('Bank → Shop'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('From-B')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Pay').last);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('To-B')), findsOne);
      await tester.tap(_key('arrow-done'));
      await tester.pumpAndSettle();
      expect(
        _written(tester).arrows.first,
        const ArrowDraft(from: 'A', to: 'B'),
      );
    });
  });

  group('colours', () {
    testWidgets('a ready one, a class of the chart, and none', (tester) async {
      await openBuilder(
        tester,
        DiagramKind.flowchart,
        body:
            'flowchart TD\n  A["One"] --> B["Two"]\n'
            '  classDef hot fill:#fee2e2\n  style B fill:papayawhip',
      );
      await chooseFromRow(tester, 'step-menu-A', 'Color: None', 'Blue');
      expect(_written(tester).colourOf('A')!.ready, DraftColour.blue);
      await chooseFromRow(tester, 'step-menu-A', 'Color: Blue', 'Class: hot');
      expect(_written(tester).colourOf('A')!.className, 'hot');
      await chooseFromRow(tester, 'step-menu-A', 'Color: Class: hot', 'None');
      expect(_written(tester).colourOf('A'), isNull);
      // One written by hand is said to be, until another is chosen.
      await chooseFromRow(tester, 'step-menu-B', 'Color: Custom', 'Gray');
      expect(_written(tester).colourOf('B')!.ready, DraftColour.grey);
    });

    testWidgets('any other, from the colour dialog', (tester) async {
      await openBuilder(tester, DiagramKind.flowchart);
      await chooseFromRow(tester, 'step-menu-A', 'Color: None', 'Other…');
      final field = find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextField),
      );
      await tester.enterText(field, '#123456');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      await tester.tap(
        find
            .descendant(
              of: find.byType(AlertDialog),
              matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
            )
            .last,
      );
      await tester.pumpAndSettle();
      expect(mermaidText(tester), contains('style A fill:#123456,'));
    });
  });

  testWidgets('lines kept as written are locked rows that can be deleted', (
    tester,
  ) async {
    await openBuilder(
      tester,
      DiagramKind.flowchart,
      body:
          'flowchart TD\n  %% top\n  A["One"]\n  B["Two"]\n'
          '  click A "https://example.org"\n  A --> B\n  %% why',
    );
    expect(find.text('Kept as written'), findsOne);
    expect(find.text('%% top'), findsOne);
    expect(find.text('At the start'), findsOne);
    expect(find.text('After: Two'), findsOne);
    await tester.tap(
      find.descendant(
        of: _key('kept-line-1'),
        matching: find.byIcon(Icons.more_vert),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete').last);
    await tester.pumpAndSettle();
    expect(_written(tester).keptLines, ['%% top', '%% why']);
    await _openArrows(tester);
    expect(find.text('After: One → Two'), findsOne);
  });

  testWidgets('every shape is offered', (tester) async {
    await openBuilder(tester, DiagramKind.flowchart);
    for (final (name, shape) in [
      ('Database', StepShape.database),
      ('Upside-down trapezoid', StepShape.trapezoidAlt),
    ]) {
      await tester.tap(_key('step-shape-A'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text(name));
      await tester.tap(find.text(name));
      await settlePreview(tester);
      expect(_written(tester).step('A')!.shape, shape);
    }
  });

  testWidgets('a duplicate has the look and the group of its step', (
    tester,
  ) async {
    await openBuilder(
      tester,
      DiagramKind.flowchart,
      body:
          'flowchart TD\n  subgraph S\n  A[(x)]:::k\n  end\n'
          '  classDef k fill:red',
    );
    await chooseFromRow(tester, 'step-menu-A', 'Duplicate');
    final copy = _written(tester).steps.last;
    expect((copy.group, copy.className, copy.label), ('S', 'k', 'x'));
  });
}

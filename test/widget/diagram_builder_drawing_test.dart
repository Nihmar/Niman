// Editing on the builder's drawing (#1583): what a tap selects, the bar of
// the selected part, its text typed in place, an arrow dragged from the +,
// and the view that follows the selection.
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/diagrams/builder/arrow_draft.dart';
import 'package:niman/src/diagrams/builder/draft_colour.dart';
import 'package:niman/src/diagrams/builder/draft_part.dart';
import 'package:niman/src/diagrams/builder/draft_targets.dart';
import 'package:niman/src/diagrams/builder/flowchart_colours.dart';
import 'package:niman/src/diagrams/builder/flowchart_draft.dart';
import 'package:niman/src/diagrams/builder/pie_draft.dart';
import 'package:niman/src/diagrams/builder/sequence_draft.dart';
import 'package:niman/src/diagrams/builder/sequence_item_draft.dart';
import 'package:niman/src/diagrams/builder/sequence_participant_draft.dart';
import 'package:niman/src/diagrams/builder/step_draft.dart';
import 'package:niman/src/editor/diagram_kind.dart';
import 'package:niman/src/ui/diagram_builder/builder_controller.dart';
import 'package:niman/src/ui/diagram_builder/builder_preview.dart';
import 'package:niman/src/ui/diagram_builder/flowchart_arrow_row.dart';

import 'diagram_builder_harness.dart';

Finder _key(String key) => find.byKey(Key(key));

DiagramBuilderController _controller(WidgetTester tester) => tester
    .widget<DiagramBuilderPreview>(find.byType(DiagramBuilderPreview))
    .controller;

FlowchartDraft _chart(WidgetTester tester) =>
    _controller(tester).draft as FlowchartDraft;

SequenceDraft _sequence(WidgetTester tester) =>
    _controller(tester).draft as SequenceDraft;

Future<void> _tapPart(WidgetTester tester, DraftPart part) async {
  await tester.tapAt(previewPartPoint(tester, part));
  await tester.pumpAndSettle();
}

/// Chooses [choice] from the bar's menu [name].
Future<void> _choose(WidgetTester tester, String name, String choice) async {
  await tester.tap(_key('selection-$name'));
  await tester.pumpAndSettle();
  await tester.tap(find.text(choice).last);
  await settlePreview(tester);
}

/// Drags the + of the selected part to [to], in a few moves.
Future<TestGesture> _dragPlus(WidgetTester tester, Offset to) async {
  final from = tester.getCenter(_key('builder-add-after'));
  final gesture = await tester.startGesture(from);
  for (var i = 1; i <= 5; i++) {
    await gesture.moveTo(Offset.lerp(from, to, i / 5)!);
    await tester.pump();
  }
  return gesture;
}

Future<void> _letGo(WidgetTester tester, TestGesture gesture) async {
  await gesture.up();
  await settlePreview(tester);
}

Rect _canvas(WidgetTester tester) =>
    tester.getRect(_key('builder-preview-canvas'));

void main() {
  group('selecting', () {
    testWidgets('a tap on an arrow selects it and shows its row', (
      tester,
    ) async {
      await openBuilder(tester, DiagramKind.flowchart);
      await _tapPart(tester, const DraftRow(1));
      expect(_controller(tester).part, const DraftRow(1));
      final rows = tester.widgetList<FlowchartArrowRow>(
        find.byType(FlowchartArrowRow),
      );
      expect(rows.map((row) => row.selected), [false, true, false]);
      expect(_key('builder-add-after'), findsNothing);
    });

    testWidgets('a finger takes an arrow from further than a pointer', (
      tester,
    ) async {
      await openBuilder(tester, DiagramKind.flowchart);
      final line = draftTargetOf(
        previewTargets(tester),
        const DraftRow(0),
      )!.line;
      // Beside the first arrow, on the side with nothing else.
      final beside =
          tester
              .renderObject<RenderBox>(_key('builder-preview-canvas'))
              .localToGlobal(line[line.length ~/ 2]) +
          const Offset(16, 0);
      await tester.tapAt(beside, kind: PointerDeviceKind.mouse);
      await tester.pumpAndSettle();
      expect(_controller(tester).part, isNull);
      await tester.tapAt(beside);
      await tester.pumpAndSettle();
      expect(_controller(tester).part, const DraftRow(0));
    });

    testWidgets('a tap on nothing lets the selection go', (tester) async {
      await openBuilder(tester, DiagramKind.flowchart);
      await _tapPart(tester, const DraftBox('A'));
      expect(_key('selection-bar'), findsOne);
      final preview = tester.getRect(find.byType(DiagramBuilderPreview));
      await tester.tapAt(preview.topLeft + const Offset(8, 8));
      await tester.pumpAndSettle();
      expect(_controller(tester).part, isNull);
      expect(_key('selection-bar'), findsNothing);
    });

    testWidgets('an arrow chosen in the form is the one on the drawing', (
      tester,
    ) async {
      await openBuilder(tester, DiagramKind.flowchart);
      await tester.tap(find.textContaining('Arrows '));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Start → Choice'));
      await tester.pumpAndSettle();
      await tester.tap(_key('arrow-cancel'));
      await tester.pumpAndSettle();
      expect(_controller(tester).part, const DraftRow(0));
      expect(_key('selection-ends'), findsOne);
    });
  });

  group('the bar', () {
    testWidgets(
      "a step's has its text, its shape, its colour, its group and delete",
      (tester) async {
        await openBuilder(tester, DiagramKind.flowchart);
        await _tapPart(tester, const DraftBox('A'));
        final bar = _key('selection-bar');
        final words = tester
            .widgetList<Text>(find.descendant(of: bar, matching: _anyText))
            .map((text) => text.data);
        expect(words, ['Text', 'Shape', 'Color', 'Group', 'Delete']);
        await _choose(tester, 'shape', 'Circle');
        expect(_chart(tester).step('A')!.shape, StepShape.circle);
        await _choose(tester, 'colour', 'Teal');
        expect(_chart(tester).colourOf('A')!.ready, DraftColour.teal);
        await _choose(tester, 'group', 'New group');
        expect(_chart(tester).step('A')!.group, 'D');
        _controller(tester)
          ..undo()
          ..undo();
        await settlePreview(tester);
        expect(_chart(tester).colourOf('A'), isNull);
        // It stands clear of the step it is of.
        final step = previewPoint(tester, 'A');
        expect(tester.getRect(bar).contains(step), isFalse);
      },
    );

    testWidgets("an arrow's changes its line and its ends, and a hidden one "
        'has none', (tester) async {
      await openBuilder(tester, DiagramKind.flowchart);
      await _tapPart(tester, const DraftRow(0));
      await _choose(tester, 'ends', '↔ Both ways');
      await _choose(tester, 'line', 'Dotted');
      final arrow = _chart(tester).arrows.first;
      expect((arrow.line, arrow.ends), (ArrowLine.dotted, ArrowEnds.both));
      await _choose(tester, 'line', 'Hidden');
      await tester.tap(_key('selection-ends'));
      await tester.pumpAndSettle();
      expect(find.text('↔ Both ways'), findsNothing);
      expect(_controller(tester).part, const DraftRow(0));
    });

    testWidgets('Delete takes the arrow, and undo brings it back selected', (
      tester,
    ) async {
      await openBuilder(tester, DiagramKind.flowchart);
      await _tapPart(tester, const DraftRow(1));
      await tester.tap(_key('selection-delete'));
      await settlePreview(tester);
      expect(_chart(tester).arrows, hasLength(2));
      expect(_controller(tester).part, isNull);
      await tester.tap(_key('builder-undo'));
      await settlePreview(tester);
      expect(_chart(tester).arrows, hasLength(3));
      expect(_controller(tester).part, const DraftRow(1));
    });

    testWidgets('the Delete key takes a step, asking for its arrows', (
      tester,
    ) async {
      await openBuilder(tester, DiagramKind.flowchart);
      await _tapPart(tester, const DraftBox('B'));
      await tester.sendKeyEvent(LogicalKeyboardKey.delete);
      await tester.pumpAndSettle();
      expect(find.text('Delete this step?'), findsOne);
      await tester.tap(_key('builder-confirm'));
      await settlePreview(tester);
      expect(_chart(tester).step('B'), isNull);
    });

    testWidgets('a message, a note and a participant have their own', (
      tester,
    ) async {
      await openBuilder(tester, DiagramKind.sequence);
      await tester.tap(_key('sequence-add-note'));
      await settlePreview(tester);
      // Its bar stands over the message above it.
      _controller(tester).select(null);
      await tester.pumpAndSettle();
      await _tapPart(tester, const DraftRow(0));
      await _choose(tester, 'line', 'Dashed line');
      expect(
        (_sequence(tester).items[0] as MessageDraft).kind,
        MessageKind.dashedLine,
      );
      _controller(tester).select(null);
      await tester.pumpAndSettle();
      await _tapPart(tester, const DraftRow(2));
      await _choose(tester, 'place', 'Right of');
      expect(
        (_sequence(tester).items[2] as NoteDraft).placement,
        NotePlacement.rightOf,
      );
      _controller(tester).select(null);
      await tester.pumpAndSettle();
      await _tapPart(tester, const DraftBox('Bob'));
      await _choose(tester, 'shape', 'Actor');
      expect(_sequence(tester).participant('Bob')!.kind, ParticipantKind.actor);
    });
  });

  group('a frame', () {
    const chart =
        'flowchart TD\n  subgraph S["Shop"]\n    A["Pay"] --> B["Ship"]\n'
        '  end\n  C["Bank"] --> A';
    const sequence =
        'sequenceDiagram\n  box Aqua Us\n  participant A\n  end\n'
        '  A->>B: one\n  alt ok\n  B->>A: two\n  else no\n  B->>A: three\n'
        '  end';

    /// Taps [part] just inside its corner, where nothing is in it.
    Future<void> tapCorner(WidgetTester tester, DraftPart part) async {
      final target = draftTargetOf(previewTargets(tester), part)!;
      await tester.tapAt(
        tester
            .renderObject<RenderBox>(_key('builder-preview-canvas'))
            .localToGlobal(target.rect.topLeft + const Offset(4, 4)),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('of a flowchart is named, coloured and taken away', (
      tester,
    ) async {
      await openBuilder(tester, DiagramKind.flowchart, body: chart);
      await tapCorner(tester, const DraftBox('S'));
      expect(_controller(tester).part, const DraftBox('S'));
      expect(_key('group-title-S'), findsOne, reason: 'the form shows it');
      await _choose(tester, 'colour', 'Yellow');
      expect(_chart(tester).colourOf('S')!.ready, DraftColour.yellow);
      await tapCorner(tester, const DraftBox('S'));
      await tester.enterText(_key('drawing-text'), 'Store');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await settlePreview(tester);
      expect(_chart(tester).group('S')!.title, 'Store');
      await tester.tap(_key('selection-delete'));
      await settlePreview(tester);
      expect(_chart(tester).groups, isEmpty);
      expect(_chart(tester).steps, hasLength(3));
    });

    testWidgets('of a flowchart is joined by the + of what is outside', (
      tester,
    ) async {
      await openBuilder(tester, DiagramKind.flowchart, body: chart);
      final target = draftTargetOf(
        previewTargets(tester),
        const DraftBox('S'),
      )!;
      final corner = tester
          .renderObject<RenderBox>(_key('builder-preview-canvas'))
          .localToGlobal(target.rect.topLeft + const Offset(4, 4));
      await _tapPart(tester, const DraftBox('C'));
      await _letGo(tester, await _dragPlus(tester, corner));
      expect(_chart(tester).arrows.last, const ArrowDraft(from: 'C', to: 'S'));
      // From a step in it there is nothing there to reach: a step is added.
      await _tapPart(tester, const DraftBox('B'));
      final again = tester
          .renderObject<RenderBox>(_key('builder-preview-canvas'))
          .localToGlobal(target.rect.topLeft + const Offset(4, 4));
      await _letGo(tester, await _dragPlus(tester, again));
      expect(_chart(tester).steps, hasLength(4));
      expect(_chart(tester).steps.last.group, 'S');
    });

    testWidgets('of a sequence is a block, its section, or a box', (
      tester,
    ) async {
      await openBuilder(tester, DiagramKind.sequence, body: sequence);
      await tapCorner(tester, const DraftRow(1));
      expect(_controller(tester).part, const DraftRow(1));
      await _choose(tester, 'kind', 'Critical (critical)');
      expect(
        (_sequence(tester).items[1] as BlockDraft).kind,
        BlockKind.critical,
      );
      await tester.tap(_key('selection-section'));
      await settlePreview(tester);
      expect(_sequence(tester).items[5], const SectionDraft());
      expect(_controller(tester).part, const DraftRow(5));
      _controller(tester).select(null);
      await tester.pumpAndSettle();
      await tapCorner(tester, DraftBox(_sequence(tester).boxes.single.id));
      expect(_key('builder-add-after'), findsNothing);
      await _choose(tester, 'colour', 'Red');
      expect(_sequence(tester).boxes.single.colour, 'rgb(254, 226, 226)');
    });
  });

  group('text in place', () {
    testWidgets('a second tap opens it over the step; what is typed is one '
        'step to undo', (tester) async {
      await openBuilder(tester, DiagramKind.flowchart);
      final before = _controller(tester).draft;
      await _tapPart(tester, const DraftBox('A'));
      expect(_key('drawing-text'), findsNothing);
      await _tapPart(tester, const DraftBox('A'));
      final field = tester.widget<TextField>(_key('drawing-text'));
      expect(field.controller!.text, 'Start');
      expect(field.focusNode!.hasFocus, isTrue);
      expect(
        tester
            .getRect(_key('drawing-text'))
            .contains(previewPoint(tester, 'A')),
        isTrue,
      );
      await tester.enterText(_key('drawing-text'), 'Be');
      await settlePreview(tester);
      await tester.enterText(_key('drawing-text'), 'Begin here');
      await settlePreview(tester);
      expect(
        tester.widget<TextField>(_key('step-label-A')).controller!.text,
        'Begin here',
      );
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await settlePreview(tester);
      expect(_key('drawing-text'), findsNothing);
      expect(_chart(tester).step('A')!.label, 'Begin here');
      await tester.tap(_key('builder-undo'));
      await settlePreview(tester);
      expect(_controller(tester).draft, before);
    });

    testWidgets('a double click opens it on what was not selected', (
      tester,
    ) async {
      await openBuilder(tester, DiagramKind.flowchart);
      final at = previewPoint(tester, 'C');
      await tester.tapAt(at, kind: PointerDeviceKind.mouse);
      await tester.pump(const Duration(milliseconds: 50));
      await tester.tapAt(at, kind: PointerDeviceKind.mouse);
      await tester.pumpAndSettle();
      expect(_controller(tester).part, const DraftBox('C'));
      expect(_key('drawing-text'), findsOne);
    });

    testWidgets('a double click on an arrow lands on it twice, its bar out of '
        'the way', (tester) async {
      await openBuilder(tester, DiagramKind.flowchart);
      final line = draftTargetOf(
        previewTargets(tester),
        const DraftRow(0),
      )!.line;
      final canvas = tester.renderObject<RenderBox>(
        _key('builder-preview-canvas'),
      );
      for (final share in [0.2, 0.5, 0.8]) {
        final at = canvas.localToGlobal(line[(line.length * share).round()]);
        await tester.tapAt(at, kind: PointerDeviceKind.mouse);
        await tester.pump(const Duration(milliseconds: 50));
        await tester.tapAt(at, kind: PointerDeviceKind.mouse);
        await tester.pumpAndSettle();
        expect(_key('drawing-text'), findsOne, reason: 'at $share');
        await tester.testTextInput.receiveAction(TextInputAction.done);
        _controller(tester).select(null);
        await tester.pumpAndSettle();
      }
    });

    testWidgets('Esc puts the text back, and the builder stays open', (
      tester,
    ) async {
      final answers = await openBuilder(tester, DiagramKind.flowchart);
      await _tapPart(tester, const DraftRow(0));
      await tester.tap(_key('selection-text'));
      await tester.pumpAndSettle();
      await tester.enterText(_key('drawing-text'), 'go');
      await settlePreview(tester);
      expect(_chart(tester).arrows.first.label, 'go');
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await settlePreview(tester);
      expect(_key('drawing-text'), findsNothing);
      expect(_chart(tester).arrows.first.effectiveLabel, isNull);
      expect(_controller(tester).canUndo, isFalse);
      expect(find.text('Discard this diagram?'), findsNothing);
      expect(answers, isEmpty);
    });

    testWidgets('Insert takes what is typed with the field still open', (
      tester,
    ) async {
      final answers = await openBuilder(tester, DiagramKind.sequence);
      await _tapPart(tester, const DraftRow(0));
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      await tester.enterText(_key('drawing-text'), 'Good morning');
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pumpAndSettle();
      expect(answers.single, contains('Good morning'));
    });

    testWidgets('a tap elsewhere closes it and keeps the text', (tester) async {
      await openBuilder(tester, DiagramKind.flowchart);
      await _tapPart(tester, const DraftBox('A'));
      await _tapPart(tester, const DraftBox('A'));
      await tester.enterText(_key('drawing-text'), 'Go');
      await tester.pump();
      await tester.tap(_key('step-label-C'));
      await settlePreview(tester);
      expect(_key('drawing-text'), findsNothing);
      expect(_chart(tester).step('A')!.label, 'Go');
      expect(
        tester.widget<TextField>(_key('step-label-C')).focusNode!.hasFocus,
        isTrue,
      );
    });

    testWidgets('a pie has its labels and its title, and no bar', (
      tester,
    ) async {
      await openBuilder(tester, DiagramKind.pie);
      await tester.enterText(_key('pie-title'), 'Zoo');
      await settlePreview(tester);
      await _tapPart(tester, const DraftRow(1));
      expect(_controller(tester).part, const DraftRow(1));
      expect(_key('selection-bar'), findsNothing);
      expect(_key('builder-add-after'), findsNothing);
      await _tapPart(tester, const DraftRow(1));
      await tester.enterText(_key('drawing-text'), 'Newts');
      await settlePreview(tester);
      await _tapPart(tester, const DraftTitle());
      await _tapPart(tester, const DraftTitle());
      await tester.enterText(_key('drawing-text'), 'Pond');
      await settlePreview(tester);
      final pie = _controller(tester).draft as PieDraft;
      expect(pie.slices[1].label, 'Newts');
      expect(pie.title, 'Pond');
    });
  });

  testWidgets("a pie's title emptied to be typed anew keeps its field", (
    tester,
  ) async {
    await openBuilder(tester, DiagramKind.pie);
    await tester.enterText(_key('pie-title'), 'Zoo');
    await settlePreview(tester);
    await _tapPart(tester, const DraftTitle());
    await _tapPart(tester, const DraftTitle());
    await tester.enterText(_key('drawing-text'), '');
    await settlePreview(tester);
    final field = tester.widget<TextField>(_key('drawing-text'));
    expect(field.focusNode!.hasFocus, isTrue);
    await tester.enterText(_key('drawing-text'), 'Pond');
    await settlePreview(tester);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await settlePreview(tester);
    expect((_controller(tester).draft as PieDraft).title, 'Pond');
    expect(_key('drawing-text'), findsNothing);
  });

  testWidgets('Enter opens no text on a part the drawing has no place for', (
    tester,
  ) async {
    await openBuilder(tester, DiagramKind.pie);
    await _tapPart(tester, const DraftRow(0));
    final pie = _controller(tester).draft as PieDraft;
    _controller(tester).update(pie.withTitle(null), select: const DraftTitle());
    await settlePreview(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(_controller(tester).isEditingText, isFalse);
  });

  testWidgets(
    'a look at another window leaves the text open, the focus in it, and '
    'one step to undo',
    (tester) async {
      await openBuilder(tester, DiagramKind.flowchart);
      final before = _controller(tester).draft;
      await _tapPart(tester, const DraftBox('A'));
      await _tapPart(tester, const DraftBox('A'));
      await tester.enterText(_key('drawing-text'), 'Be');
      await settlePreview(tester);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await tester.pumpAndSettle();
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      final field = tester.widget<TextField>(_key('drawing-text'));
      expect(field.focusNode!.hasFocus, isTrue);
      await tester.enterText(_key('drawing-text'), 'Begin');
      await settlePreview(tester);
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await settlePreview(tester);
      expect(_chart(tester).step('A')!.label, 'Begin');
      _controller(tester).undo();
      await settlePreview(tester);
      expect(_controller(tester).draft, before);
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.windows,
      TargetPlatform.linux,
      TargetPlatform.macOS,
    }),
  );

  group('connecting', () {
    testWidgets('the + dragged to a step joins them, the arrow selected', (
      tester,
    ) async {
      await openBuilder(tester, DiagramKind.flowchart);
      await _tapPart(tester, const DraftBox('C'));
      final seen = _canvas(tester);
      final gesture = await _dragPlus(tester, previewPoint(tester, 'A'));
      expect(_key('builder-connecting'), findsOne);
      expect(_key('selection-bar'), findsNothing);
      expect(_canvas(tester), seen, reason: 'the drawing is not panned');
      await _letGo(tester, gesture);
      expect(_key('builder-connecting'), findsNothing);
      expect(_chart(tester).steps, hasLength(3));
      expect(_chart(tester).arrows.last, const ArrowDraft(from: 'C', to: 'A'));
      expect(_controller(tester).part, const DraftRow(3));
    });

    testWidgets('let go on empty space it adds a step there is an arrow to, '
        'as a tap does', (tester) async {
      await openBuilder(tester, DiagramKind.flowchart);
      await _tapPart(tester, const DraftBox('C'));
      final preview = tester.getRect(find.byType(DiagramBuilderPreview));
      final gesture = await _dragPlus(
        tester,
        preview.topLeft + const Offset(12, 40),
      );
      await _letGo(tester, gesture);
      expect(_chart(tester).arrows.last, const ArrowDraft(from: 'C', to: 'D'));
      expect(_controller(tester).part, const DraftBox('D'));
    });

    testWidgets('back on its step, or out of the drawing, it changes nothing', (
      tester,
    ) async {
      await openBuilder(tester, DiagramKind.flowchart);
      await _tapPart(tester, const DraftBox('C'));
      final preview = tester.getRect(find.byType(DiagramBuilderPreview));
      for (final to in [
        previewPoint(tester, 'C'),
        preview.centerLeft - const Offset(40, 0),
      ]) {
        final gesture = await _dragPlus(tester, to);
        await _letGo(tester, gesture);
        expect(_controller(tester).isDirty, isFalse, reason: '$to');
        expect(_key('builder-connecting'), findsNothing);
      }
    });

    testWidgets('a drag from anywhere else pans, the step itself too', (
      tester,
    ) async {
      await openBuilder(tester, DiagramKind.flowchart);
      await _tapPart(tester, const DraftBox('B'));
      final seen = _canvas(tester);
      await tester.dragFrom(previewPoint(tester, 'B'), const Offset(60, 30));
      await tester.pumpAndSettle();
      expect(_canvas(tester).topLeft, isNot(seen.topLeft));
      expect(_controller(tester).isDirty, isFalse);
    });

    testWidgets("a participant's + adds a message to the one it is dragged "
        'to, wherever on its lifeline', (tester) async {
      await openBuilder(tester, DiagramKind.sequence);
      await _tapPart(tester, const DraftBox('Bob'));
      final gesture = await _dragPlus(
        tester,
        previewPoint(tester, 'Alice') + const Offset(0, 60),
      );
      await _letGo(tester, gesture);
      expect(
        _sequence(tester).items.last,
        const MessageDraft(from: 'Bob', to: 'Alice'),
      );
      expect(_controller(tester).part, const DraftRow(2));
      await _tapPart(tester, const DraftBox('Alice'));
      await tester.tap(_key('builder-add-after'));
      await settlePreview(tester);
      final sequence = _sequence(tester);
      final added = sequence.participants[1].id;
      expect(
        [for (final p in sequence.participants) p.id],
        ['Alice', added, 'Bob'],
      );
      expect(sequence.items.last, MessageDraft(from: 'Alice', to: added));
    });
  });

  group('the view', () {
    /// Zooms in on the drawing with the wheel, over [at].
    Future<void> zoom(WidgetTester tester, Offset at) async {
      final pointer = TestPointer(1, PointerDeviceKind.mouse)..hover(at);
      for (var i = 0; i < 3; i++) {
        await tester.sendEventToBinding(pointer.scroll(const Offset(0, -120)));
      }
      await tester.pumpAndSettle();
    }

    testWidgets('a zoomed drawing keeps the selection where it was seen as '
        'the layout moves it', (tester) async {
      await openBuilder(tester, DiagramKind.flowchart);
      await _tapPart(tester, const DraftBox('B'));
      await zoom(tester, previewPoint(tester, 'B'));
      // Edits elsewhere: the chart turns round, and another step grows.
      final before = previewPoint(tester, 'B');
      await tester.tap(find.byTooltip('Right'));
      await settlePreview(tester);
      expect((previewPoint(tester, 'B') - before).distance, lessThan(1));
    });

    testWidgets('a step selected in the form is brought into view', (
      tester,
    ) async {
      await openBuilder(tester, DiagramKind.flowchart);
      await zoom(tester, previewPoint(tester, 'A'));
      await tester.dragFrom(
        previewPoint(tester, 'A') + const Offset(80, 0),
        const Offset(0, 260),
      );
      await tester.pumpAndSettle();
      final preview = tester.getRect(find.byType(DiagramBuilderPreview));
      expect(preview.contains(previewPoint(tester, 'C')), isFalse);
      await tester.showKeyboard(_key('step-label-C'));
      await tester.pumpAndSettle();
      expect(preview.contains(previewPoint(tester, 'C')), isTrue);
    });
  });

  group('on a phone', () {
    testWidgets('the bar is at the bottom and keeps its place, off with '
        'nothing selected', (tester) async {
      await openBuilder(tester, DiagramKind.flowchart, size: phoneSize);
      final place = tester.getRect(_key('selection-bar'));
      expect(place.bottom, phoneSize.height);
      expect(tester.widget<InkWell>(_key('selection-delete')).onTap, isNull);
      await _tapPart(tester, const DraftBox('A'));
      expect(tester.getRect(_key('selection-bar')), place);
      expect(_key('selection-bar'), findsOne);
      await _choose(tester, 'shape', 'Pill');
      expect(_chart(tester).step('A')!.shape, StepShape.pill);
      _controller(tester).select(null);
      await tester.pumpAndSettle();
      await _tapPart(tester, const DraftRow(0));
      expect(tester.getRect(_key('selection-bar')), place);
      expect(_key('selection-ends'), findsOne);
    });

    testWidgets('the forms are under List, with the whole page', (
      tester,
    ) async {
      await openBuilder(tester, DiagramKind.flowchart, size: phoneSize);
      expect(_key('step-label-A'), findsNothing);
      await _tapPart(tester, const DraftBox('B'));
      await showList(tester);
      expect(_key('step-label-B'), findsOne);
      expect(_key('selection-bar'), findsNothing);
      expect(_key('builder-preview-canvas'), findsNothing);
      await tester.tap(find.text('Drawing'));
      await tester.pumpAndSettle();
      expect(_controller(tester).part, const DraftBox('B'));
      expect(_key('selection-bar'), findsOne);
    });

    testWidgets("the page ends above the system's bar, on both sides of the "
        'switch', (tester) async {
      tester.view
        ..padding = const FakeViewPadding(bottom: 48)
        ..viewPadding = const FakeViewPadding(bottom: 48);
      await openBuilder(tester, DiagramKind.flowchart, size: phoneSize);
      final free = phoneSize.height - 48;
      expect(
        tester.getRect(_key('selection-delete')).bottom,
        lessThanOrEqualTo(free),
      );
      await showList(tester);
      final views = tester.getRect(_key('builder-views'));
      expect(views.bottom, lessThanOrEqualTo(free));
      // Nor is the room given twice, over the switch.
      final add = tester.getRect(_key('flowchart-add-arrow'));
      expect(views.top - add.bottom, lessThan(48));
    });

    testWidgets('a group with no step is not drawn, nor typed over', (
      tester,
    ) async {
      await openBuilder(tester, DiagramKind.flowchart, size: phoneSize);
      await showList(tester);
      await tester.tap(_key('flowchart-add-group'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Drawing'));
      await settlePreview(tester);
      final group = _chart(tester).groups.single;
      expect(_controller(tester).part, DraftBox(group.id));
      expect(tester.widget<InkWell>(_key('selection-text')).onTap, isNull);
      expect(tester.widget<InkWell>(_key('selection-delete')).onTap, isNotNull);
    });

    testWidgets('a colour typed in the dialog holds, with the keyboard over '
        'the bar', (tester) async {
      await openBuilder(tester, DiagramKind.flowchart, size: phoneSize);
      await _tapPart(tester, const DraftBox('A'));
      await _choose(tester, 'colour', 'Other…');
      tester.view.viewInsets = FakeViewPadding(bottom: phoneSize.height * 0.5);
      await tester.pumpAndSettle();
      expect(_key('selection-bar'), findsNothing);
      await tester.enterText(_key('color-picker-hex'), '#123456');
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
      expect(_chart(tester).colourOf('A')!.shown, const Color(0xFF123456));
    });

    for (final size in [phoneSize, const Size(740, 340)]) {
      testWidgets('with the keyboard up the field is in sight: $size', (
        tester,
      ) async {
        await openBuilder(tester, DiagramKind.flowchart, size: size);
        await _tapPart(tester, const DraftBox('C'));
        await tester.tap(_key('selection-text'));
        final keyboard = size.height * 0.5;
        tester.view.viewInsets = FakeViewPadding(bottom: keyboard);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        final field = tester.getRect(_key('drawing-text'));
        expect(field.bottom, lessThan(size.height - keyboard));
        expect(field.top, greaterThan(kToolbarHeight));
        expect(_key('builder-fit'), findsOne);
      });
    }
  });

  for (final size in [const Size(320, 640), desktopSize]) {
    testWidgets('with text at 200% every bar fits: $size', (tester) async {
      await openBuilder(
        tester,
        DiagramKind.flowchart,
        size: size,
        textScale: 2,
      );
      for (final part in const [DraftBox('A'), DraftRow(0)]) {
        _controller(tester).select(part);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        final bar = tester.getRect(_key('selection-bar'));
        expect((Offset.zero & size).contains(bar.topLeft), isTrue);
        expect(bar.right, lessThanOrEqualTo(size.width));
      }
    });
  }

  testWidgets('a screen reader has the bar and the handle by name', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await openBuilder(tester, DiagramKind.flowchart);
    await _tapPart(tester, const DraftBox('A'));
    for (final name in ['Text', 'Delete', 'Add a step after this one']) {
      expect(
        tester.getSemantics(find.bySemanticsLabel(name).last),
        isSemantics(isButton: true, hasTapAction: true),
        reason: name,
      );
    }
    expect(find.bySemanticsLabel(RegExp('Shape')), findsWidgets);
    handle.dispose();
  });
}

final Finder _anyText = find.byType(Text);

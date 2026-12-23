// The diagram builder's history (#1583): undo and redo over the draft, what
// is one step, and the selection that goes with it.
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/diagrams/builder/arrow_draft.dart';
import 'package:niman/src/diagrams/builder/draft_part.dart';
import 'package:niman/src/diagrams/builder/flowchart_draft.dart';
import 'package:niman/src/diagrams/builder/pie_draft.dart';
import 'package:niman/src/diagrams/builder/step_draft.dart';
import 'package:niman/src/ui/diagram_builder/builder_controller.dart';

const FlowchartDraft _chart = FlowchartDraft(
  steps: [
    StepDraft(id: 'A', label: 'One'),
    StepDraft(id: 'B', label: 'Two'),
    StepDraft(id: 'C', label: 'Three'),
  ],
  arrows: [
    ArrowDraft(from: 'A', to: 'B'),
    ArrowDraft(from: 'B', to: 'C'),
    ArrowDraft(from: 'A', to: 'C'),
  ],
);

FlowchartDraft _now(DiagramBuilderController controller) =>
    controller.draft as FlowchartDraft;

/// Types [text] into the label of step [id], a letter at a time.
void _type(DiagramBuilderController controller, String id, String text) {
  for (var i = 1; i <= text.length; i++) {
    controller.update(
      _now(controller).updateStep(id, label: text.substring(0, i)),
      typing: DraftBox(id),
    );
  }
}

void main() {
  late DiagramBuilderController controller;
  setUp(() => controller = DiagramBuilderController(_chart));
  tearDown(() => controller.dispose());

  test('each edit is a step, undone and put back in turn', () {
    expect(controller.canUndo, isFalse);
    controller
      ..undo()
      ..update(_chart.withDirection(FlowchartDirection.right))
      ..update(_now(controller).addStep());
    expect(controller.canUndo, isTrue);
    expect(controller.canRedo, isFalse);
    controller.undo();
    expect(_now(controller).steps, hasLength(3));
    expect(_now(controller).direction, FlowchartDirection.right);
    controller.undo();
    expect(controller.draft, _chart);
    expect(controller.isDirty, isFalse);
    expect(controller.canUndo, isFalse);
    controller
      ..redo()
      ..redo();
    expect(_now(controller).steps, hasLength(4));
    expect(controller.canRedo, isFalse);
  });

  test('typing in one field is one step', () {
    _type(controller, 'A', 'Start');
    _type(controller, 'B', 'End');
    controller.undo();
    expect(_now(controller).step('B')!.label, 'Two');
    expect(_now(controller).step('A')!.label, 'Start');
    controller.undo();
    expect(controller.draft, _chart);
  });

  test('a field left and come back to is another step', () {
    _type(controller, 'A', 'Start');
    controller.seal();
    _type(controller, 'A', 'Begin');
    controller.undo();
    expect(_now(controller).step('A')!.label, 'Start');
  });

  test('what is typed after an undo is a step of its own', () {
    _type(controller, 'A', 'Start');
    controller
      ..update(_now(controller).addStep())
      ..undo();
    _type(controller, 'A', 'Go');
    controller.undo();
    expect(_now(controller).step('A')!.label, 'Start');
  });

  test('typing back to where the field began leaves nothing to undo', () {
    _type(controller, 'A', 'Start');
    controller.update(
      _now(controller).updateStep('A', label: 'One'),
      typing: const DraftBox('A'),
    );
    expect(controller.canUndo, isFalse);
    expect(controller.isDirty, isFalse);
  });

  test('a new edit drops what was undone', () {
    controller
      ..update(_chart.addStep())
      ..undo()
      ..update(_chart.removeArrow(0));
    expect(controller.canRedo, isFalse);
  });

  test('an edit that changes nothing is no step', () {
    controller.update(_chart.moveStep(1, 1));
    expect(controller.canUndo, isFalse);
  });

  test('undo and redo bring the selection of their draft', () {
    controller
      ..select(const DraftBox('B'))
      ..update(_chart.addStepAfter('B'), select: const DraftBox('D'))
      ..undo();
    expect(controller.part, const DraftBox('B'));
    controller.redo();
    expect(controller.part, const DraftBox('D'));
  });

  group('the selection follows its part', () {
    test('a deleted step is not selected any more', () {
      controller
        ..select(const DraftBox('B'))
        ..update(_chart.removeStep('B'));
      expect(controller.part, isNull);
      controller.undo();
      expect(controller.part, const DraftBox('B'));
    });

    test('an arrow keeps the selection as others move or go', () {
      controller
        ..select(const DraftRow(2))
        ..update(_chart.removeArrow(0));
      expect(controller.part, const DraftRow(1));
      controller.update(_now(controller).moveArrow(1, 0));
      expect(controller.part, const DraftRow(0));
      controller.update(
        _now(controller)
            .updateArrow(0, const ArrowDraft(from: 'A', to: 'C', label: 'x')),
      );
      expect(controller.part, const DraftRow(0));
      controller.update(_now(controller).removeArrow(0));
      expect(controller.part, isNull);
    });

    test('a pie has a title to select, a flowchart none', () {
      expect(draftHasPart(const PieDraft(), const DraftTitle()), isTrue);
      expect(draftHasPart(_chart, const DraftTitle()), isFalse);
      expect(draftHasPart(_chart, const DraftRow(3)), isFalse);
      expect(draftHasPart(_chart, const DraftBox('Z')), isFalse);
    });
  });
}

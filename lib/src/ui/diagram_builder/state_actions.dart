/// What is offered on the parts of a state diagram alone (#1585): a start and
/// an end, and the notes on its states.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/diagrams/builder/draft_part.dart';
import 'package:niman/src/diagrams/builder/flowchart_draft.dart';
import 'package:niman/src/diagrams/builder/flowchart_groups.dart';
import 'package:niman/src/diagrams/builder/step_draft.dart';
import 'package:niman/src/ui/diagram_builder/builder_controller.dart';
import 'package:niman/src/ui/diagram_builder/group_action.dart';
import 'package:niman/src/ui/diagram_builder/selection_action.dart';
import 'package:niman/src/ui/diagram_builder/step_shape_glyph.dart';
import 'package:niman/src/ui/strings.dart';

FlowchartDraft _chart(DiagramBuilderController controller) =>
    controller.draft as FlowchartDraft;

/// Puts a note on the state or the group [id], off where none is selected.
SelectionAction addNoteAction(
  DiagramBuilderController controller,
  String? id,
) => SelectionAction(
  name: 'note',
  label: AppStrings.diagramBuilderAddNote,
  icon: const Icon(Icons.sticky_note_2_outlined),
  onPressed: id == null
      ? null
      : () {
          final fresh = _chart(controller).freshId;
          controller.update(
            _chart(controller).addNote(id),
            select: DraftBox(fresh),
            reveal: true,
          );
        },
);

/// Adds the start or the end of what [id] is in, off where it has one.
SelectionAction terminalAction(
  DiagramBuilderController controller,
  String? id, {
  required bool isEnd,
}) {
  final at = _chart(controller).terminalFor(id, isEnd: isEnd);
  final shape = isEnd ? StepShape.end : StepShape.start;
  return SelectionAction(
    name: shape.name,
    label: stepShapeLabel(shape),
    icon: Icon(isEnd ? Icons.stop_circle_outlined : Icons.play_circle_outline),
    onPressed: at == null
        ? null
        : () {
            final fresh = _chart(controller).freshId;
            controller.update(
              _chart(controller).addTerminal(at, isEnd: isEnd),
              select: DraftBox(fresh),
              reveal: true,
            );
          },
  );
}

/// Which side of its state the note [note] is on.
SelectionAction _noteSide(DiagramBuilderController controller, StepDraft note) {
  String label({required bool isLeft}) => isLeft
      ? AppStrings.diagramBuilderNoteLeft
      : AppStrings.diagramBuilderNoteRight;
  return SelectionAction.menu(
    name: 'place',
    label: AppStrings.diagramBuilderNotePlacement,
    icon: const Icon(Icons.sticky_note_2_outlined),
    value: label(isLeft: note.isLeft),
    choices: [
      for (final isLeft in const [true, false])
        SelectionChoice(
          label: label(isLeft: isLeft),
          onChosen: () => controller.update(
            _chart(controller).withNoteSide(note.id, isLeft: isLeft),
          ),
        ),
    ],
  );
}

/// What is offered on [id] of a state diagram besides its text, its shape
/// and deleting it: a note its side, a start and an end nothing.
List<SelectionAction> stateActions(
  BuildContext context,
  DiagramBuilderController controller,
  String? id,
) {
  final step = id == null ? null : _chart(controller).step(id);
  if (step != null && step.shape == StepShape.note) {
    return [_noteSide(controller, step)];
  }
  if (step != null && !_chart(controller).isStep(step)) return const [];
  return [addNoteAction(controller, id), groupAction(context, controller, id)];
}

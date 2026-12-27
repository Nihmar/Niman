/// What the bar over the drawing offers for the selected part of each kind
/// of draft (#1583).
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/diagrams/builder/arrow_draft.dart';
import 'package:niman/src/diagrams/builder/diagram_draft.dart';
import 'package:niman/src/diagrams/builder/draft_part.dart';
import 'package:niman/src/diagrams/builder/draft_part_text.dart';
import 'package:niman/src/diagrams/builder/flowchart_draft.dart';
import 'package:niman/src/diagrams/builder/flowchart_groups.dart';
import 'package:niman/src/diagrams/builder/gantt_draft.dart';
import 'package:niman/src/diagrams/builder/mindmap_draft.dart';
import 'package:niman/src/diagrams/builder/rows_draft.dart';
import 'package:niman/src/diagrams/builder/sectioned_draft.dart';
import 'package:niman/src/diagrams/builder/sequence_draft.dart';
import 'package:niman/src/diagrams/builder/sequence_item_draft.dart';
import 'package:niman/src/diagrams/builder/sequence_participant_draft.dart';
import 'package:niman/src/diagrams/builder/step_draft.dart';
import 'package:niman/src/ui/diagram_builder/builder_controller.dart';
import 'package:niman/src/ui/diagram_builder/builder_deletes.dart';
import 'package:niman/src/ui/diagram_builder/colour_actions.dart';
import 'package:niman/src/ui/diagram_builder/flowchart_arrow_sheet.dart';
import 'package:niman/src/ui/diagram_builder/gantt_actions.dart';
import 'package:niman/src/ui/diagram_builder/group_action.dart';
import 'package:niman/src/ui/diagram_builder/message_kind_glyph.dart';
import 'package:niman/src/ui/diagram_builder/mindmap_actions.dart';
import 'package:niman/src/ui/diagram_builder/selection_action.dart';
import 'package:niman/src/ui/diagram_builder/sequence_actions.dart';
import 'package:niman/src/ui/diagram_builder/sequence_note_row.dart';
import 'package:niman/src/ui/diagram_builder/state_actions.dart';
import 'package:niman/src/ui/diagram_builder/step_shape_glyph.dart';
import 'package:niman/src/ui/strings.dart';

/// The actions on [controller]'s selected part. With nothing selected they
/// are a step's or a participant's, all off, for a bar that keeps its
/// place; a pie has none.
List<SelectionAction> selectionActions(
  BuildContext context,
  DiagramBuilderController controller,
) {
  final draft = controller.draft;
  final part = controller.part;
  final color = Theme.of(context).colorScheme.onSurface;
  final rows = draftRows(draft);
  final at = part is DraftRow ? part.index : -1;
  final row = at >= 0 && at < rows.length ? rows[at] : null;
  final own = switch ((draft, row)) {
    // A transition is one line with one arrowhead.
    (FlowchartDraft(isState: true), ArrowDraft()) => const <SelectionAction>[],
    (final FlowchartDraft chart, final ArrowDraft arrow) => _arrow(
      arrow,
      (next) => controller.update(chart.updateArrow(at, next)),
    ),
    (final SequenceDraft sequence, final MessageDraft message) => [
      _messageKind(
        message,
        color,
        (next) => controller.update(sequence.updateItem(at, next)),
      ),
      activityAction(controller, at),
      wrapAction(controller, at),
    ],
    (final SequenceDraft sequence, final NoteDraft note) => [
      _placement(
        note,
        (next) => controller.update(sequence.updateItem(at, next)),
      ),
      wrapAction(controller, at),
    ],
    (SequenceDraft(), BlockDraft(:final kind)) => [
      if (kind == BlockKind.rect)
        sequenceColourAction(context, controller, part!)
      else
        blockKindAction(controller, at),
      ?addSectionAction(controller, at),
      wrapAction(controller, at),
    ],
    (SequenceDraft(), SectionDraft()) => [?addSectionAction(controller, at)],
    (SequenceDraft(), SequenceItemDraft()) => const <SelectionAction>[],
    (final FlowchartDraft chart, _) when chart.isState => [
      if (_stepOf(chart, controller.selected) case final step
          when step == null
              ? chart.group(controller.selected ?? '') == null
              : chart.isStep(step))
        _stepShape(
          step,
          color,
          (id, shape) => controller.update(chart.updateStep(id, shape: shape)),
          isState: true,
        ),
      ...stateActions(context, controller, controller.selected),
    ],
    (final FlowchartDraft chart, _)
        when chart.group(controller.selected ?? '') != null =>
      [
        flowColourAction(context, controller, controller.selected),
        groupAction(context, controller, controller.selected),
      ],
    (final SequenceDraft sequence, _)
        when sequence.box(controller.selected ?? '') != null =>
      [sequenceColourAction(context, controller, part!)],
    (final FlowchartDraft chart, _) => [
      _stepShape(
        _stepOf(chart, controller.selected),
        color,
        (id, shape) => controller.update(chart.updateStep(id, shape: shape)),
      ),
      flowColourAction(context, controller, controller.selected),
      groupAction(context, controller, controller.selected),
    ],
    (final SequenceDraft sequence, _) => [
      _participantKind(
        controller.selected == null
            ? null
            : sequence.participant(controller.selected!),
        (id, kind) =>
            controller.update(sequence.updateParticipant(id, kind: kind)),
      ),
      boxAction(controller, controller.selected),
    ],
    (MindMapDraft(), _) => [
      mindShapeAction(controller, controller.selected, color),
      ...mindLevelActions(controller, controller.selected),
    ],
    (GanttDraft(), _) => ganttTaskActions(controller, controller.selected),
    (SectionedDraft(), _) => const <SelectionAction>[],
    _ => null,
  };
  if (own == null) return const [];
  return [
    SelectionAction(
      name: 'text',
      label: partTextName(draft, part),
      icon: const Icon(Icons.edit_outlined),
      onPressed:
          part == null ||
              draftPartText(draft, part) == null ||
              _isUndrawn(draft, part)
          ? null
          : controller.editText,
    ),
    ...own,
    SelectionAction(
      name: 'delete',
      label: AppStrings.actionDelete,
      icon: const Icon(Icons.delete_outline),
      onPressed: part == null || _stays(draft, part)
          ? null
          : () => unawaited(deletePart(context, controller, part)),
    ),
  ];
}

/// Whether [part] cannot be deleted: a mind map's root.
bool _stays(DiagramDraft draft, DraftPart part) {
  final row = draft is RowsDraft ? draft.rowOf(part) : null;
  return row != null && identical((draft as RowsDraft).removeRow(row), draft);
}

/// Whether [part] is a group with no step in it, which is not drawn: its
/// title can be typed over only in its row.
bool _isUndrawn(DiagramDraft draft, DraftPart part) =>
    draft is FlowchartDraft &&
    !draft.isState &&
    part is DraftBox &&
    draft.group(part.id) != null &&
    draft.stepsIn(part.id) == 0;

/// What the text of [part] of [draft] is called, as its field in the form
/// is.
String partTextName(DiagramDraft draft, DraftPart? part) => switch (part) {
  DraftTitle() => AppStrings.diagramBuilderTitle,
  DraftRow() when draft is! SequenceDraft => AppStrings.diagramBuilderLabel,
  DraftBox(:final id) when draft is SequenceDraft =>
    draft.box(id) == null
        ? AppStrings.diagramBuilderName
        : AppStrings.diagramBuilderTitle,
  DraftBox(:final id) when draft is FlowchartDraft && draft.group(id) != null =>
    AppStrings.diagramBuilderTitle,
  _ => AppStrings.diagramBuilderText,
};

StepDraft? _stepOf(FlowchartDraft chart, String? id) =>
    id == null ? null : chart.step(id);

SelectionAction _stepShape(
  StepDraft? step,
  Color color,
  void Function(String id, StepShape shape) onShape, {
  bool isState = false,
}) => SelectionAction.menu(
  name: 'shape',
  label: AppStrings.diagramBuilderShape,
  icon: StepShapeGlyph(
    shape: step?.shape ?? (isState ? StepShape.rounded : StepShape.box),
    color: color,
  ),
  value: step == null
      ? null
      : isState
      ? stateShapeLabel(step.shape)
      : stepShapeLabel(step.shape),
  choices: [
    for (final shape in isState ? StepShape.ofState : StepShape.ofFlowchart)
      SelectionChoice(
        label: isState ? stateShapeLabel(shape) : stepShapeLabel(shape),
        icon: StepShapeGlyph(shape: shape, color: color),
        onChosen: () => onShape(step!.id, shape),
      ),
  ],
);

List<SelectionAction> _arrow(
  ArrowDraft arrow,
  ValueChanged<ArrowDraft> onChanged,
) => [
  SelectionAction.menu(
    name: 'line',
    label: AppStrings.diagramBuilderLine,
    icon: const Icon(Icons.line_style),
    value: arrowLineLabel(arrow.line),
    choices: [
      for (final line in ArrowLine.values)
        SelectionChoice(
          label: arrowLineLabel(line),
          onChosen: () => onChanged(arrow.copyWith(line: line)),
        ),
    ],
  ),
  SelectionAction.menu(
    name: 'ends',
    label: AppStrings.diagramBuilderEnds,
    icon: const Icon(Icons.arrow_right_alt),
    // A hidden arrow has no ends to choose.
    value: arrow.line == ArrowLine.invisible
        ? null
        : arrowEndsLabel(arrow.ends),
    choices: [
      for (final ends in ArrowEnds.values)
        SelectionChoice(
          label: arrowEndsLabel(ends),
          onChosen: () => onChanged(arrow.copyWith(ends: ends)),
        ),
    ],
  ),
];

SelectionAction _participantKind(
  SequenceParticipantDraft? participant,
  void Function(String id, ParticipantKind kind) onKind,
) {
  Icon icon(ParticipantKind kind) => Icon(
    kind == ParticipantKind.actor ? Icons.person_outline : Icons.crop_16_9,
    size: 20,
  );
  String label(ParticipantKind kind) => kind == ParticipantKind.actor
      ? AppStrings.diagramBuilderActor
      : AppStrings.diagramBuilderParticipant;
  return SelectionAction.menu(
    name: 'shape',
    label: AppStrings.diagramBuilderShape,
    icon: icon(participant?.kind ?? ParticipantKind.participant),
    value: participant == null ? null : label(participant.kind),
    choices: [
      for (final kind in ParticipantKind.values)
        SelectionChoice(
          label: label(kind),
          icon: icon(kind),
          onChosen: () => onKind(participant!.id, kind),
        ),
    ],
  );
}

SelectionAction _messageKind(
  MessageDraft message,
  Color color,
  ValueChanged<MessageDraft> onChanged,
) => SelectionAction.menu(
  name: 'line',
  label: AppStrings.diagramBuilderMessageKind,
  icon: MessageKindGlyph(kind: message.kind, color: color),
  value: messageKindLabel(message.kind),
  choices: [
    for (final kind in MessageKind.values)
      SelectionChoice(
        label: messageKindLabel(kind),
        icon: MessageKindGlyph(kind: kind, color: color),
        onChosen: () => onChanged(message.copyWith(kind: kind)),
      ),
  ],
);

SelectionAction _placement(NoteDraft note, ValueChanged<NoteDraft> onChanged) =>
    SelectionAction.menu(
      name: 'place',
      label: AppStrings.diagramBuilderNotePlacement,
      icon: const Icon(Icons.sticky_note_2_outlined),
      value: notePlacementLabel(note.placement),
      choices: [
        for (final placement in NotePlacement.values)
          SelectionChoice(
            label: notePlacementLabel(placement),
            onChosen: () => onChanged(note.placed(placement)),
          ),
      ],
    );

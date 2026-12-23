import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/diagrams/builder/draft_part.dart';
import 'package:niman/src/diagrams/builder/kept_lines.dart';
import 'package:niman/src/diagrams/builder/sequence_box_draft.dart';
import 'package:niman/src/diagrams/builder/sequence_boxes.dart';
import 'package:niman/src/diagrams/builder/sequence_draft.dart';
import 'package:niman/src/diagrams/builder/sequence_participant_draft.dart';
import 'package:niman/src/ui/diagram_builder/builder_controller.dart';
import 'package:niman/src/ui/diagram_builder/builder_deletes.dart';
import 'package:niman/src/ui/diagram_builder/builder_heading.dart';
import 'package:niman/src/ui/diagram_builder/colour_actions.dart';
import 'package:niman/src/ui/diagram_builder/draft_text_field.dart';
import 'package:niman/src/ui/diagram_builder/kept_lines_section.dart';
import 'package:niman/src/ui/diagram_builder/row_frame.dart';
import 'package:niman/src/ui/diagram_builder/selection_menu.dart';
import 'package:niman/src/ui/diagram_builder/sequence_actions.dart';
import 'package:niman/src/ui/strings.dart';

/// Who takes part in a sequence (#1415): a chip for each participant, and,
/// for the one selected, its name, whether it is a box or a person, where
/// it stands, which box is round it and a way to remove it; the boxes are
/// chips too, with their title and colour.
final class SequenceParticipants extends StatelessWidget {
  /// The section over [controller]'s sequence.
  const new({required this.controller, super.key});

  /// What is being built.
  final DiagramBuilderController controller;

  SequenceDraft get _sequence => controller.draft as SequenceDraft;

  void _add() {
    final next = _sequence.addParticipant();
    controller.update(
      next,
      select: DraftBox(next.participants.last.id),
      reveal: true,
    );
  }

  void _move(String id, int by) {
    final sequence = _sequence;
    final from = sequence.participants.indexWhere((p) => p.id == id);
    final to = from + by;
    if (from < 0 || to < 0 || to >= sequence.participants.length) return;
    controller.update(sequence.moveParticipant(from, to));
  }

  @override
  Widget build(BuildContext context) {
    final sequence = _sequence;
    final selected = controller.selected;
    final participant = selected == null
        ? null
        : sequence.participant(selected);
    final box = selected == null ? null : sequence.box(selected);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BuilderHeading(text: AppStrings.diagramBuilderParticipants),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final p in sequence.participants)
                ChoiceChip(
                  key: Key('participant-chip-${p.id}'),
                  avatar: p.kind == ParticipantKind.actor
                      ? const Icon(Icons.person_outline, size: 18)
                      : null,
                  label: Text(p.shownLabel),
                  selected: p.id == selected,
                  onSelected: (_) => controller.select(DraftBox(p.id)),
                ),
              for (final box in sequence.boxes)
                ChoiceChip(
                  key: Key('box-chip-${box.id}'),
                  avatar: const Icon(Icons.select_all, size: 18),
                  label: Text(boxName(sequence, box.id)),
                  selected: box.id == selected,
                  onSelected: (_) => controller.select(DraftBox(box.id)),
                ),
              ActionChip(
                key: const Key('participant-add'),
                avatar: const Icon(Icons.add, size: 18),
                label: Text(AppStrings.diagramBuilderParticipant),
                onPressed: _add,
              ),
            ],
          ),
        ),
        if (participant != null) _card(context, sequence, participant),
        if (box != null) _boxCard(context, box),
        KeptLinesSection(
          lines: keptByParticipant(sequence),
          controller: controller,
        ),
      ],
    );
  }

  Widget _boxCard(BuildContext context, SequenceBoxDraft box) => RowFrame(
    selected: true,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(8, 4, 4, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DraftTextField(
            key: ValueKey('box-title-${box.id}'),
            fieldKey: const Key('box-title'),
            value: box.title,
            label: AppStrings.diagramBuilderTitle,
            onChanged: (title) => controller.update(
              _sequence.renameBox(box.id, title),
              typing: DraftBox(box.id),
            ),
          ),
          Row(
            children: [
              Flexible(
                child: SelectionMenuButton(
                  key: const Key('box-colour'),
                  action: sequenceColourAction(
                    context,
                    controller,
                    DraftBox(box.id),
                  ),
                ),
              ),
              IconButton(
                key: const Key('box-remove'),
                tooltip: AppStrings.diagramBuilderRemove,
                icon: const Icon(Icons.delete_outline),
                onPressed: () => unawaited(
                  deletePart(context, controller, DraftBox(box.id)),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );

  Widget _card(
    BuildContext context,
    SequenceDraft sequence,
    SequenceParticipantDraft participant,
  ) {
    final index = sequence.participants.indexOf(participant);
    return RowFrame(
      selected: true,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 4, 4, 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DraftTextField(
              key: ValueKey('participant-name-${participant.id}'),
              fieldKey: const Key('participant-name'),
              value: participant.label,
              label: AppStrings.diagramBuilderName,
              hint: participant.id,
              onChanged: (label) => controller.update(
                _sequence.updateParticipant(participant.id, label: label),
                typing: DraftBox(participant.id),
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              children: [
                SegmentedButton<ParticipantKind>(
                  key: const Key('participant-kind'),
                  showSelectedIcon: false,
                  segments: [
                    ButtonSegment(
                      value: ParticipantKind.participant,
                      label: Text(AppStrings.diagramBuilderParticipant),
                    ),
                    ButtonSegment(
                      value: ParticipantKind.actor,
                      label: Text(AppStrings.diagramBuilderActor),
                    ),
                  ],
                  selected: {participant.kind},
                  onSelectionChanged: (set) => controller.update(
                    _sequence.updateParticipant(
                      participant.id,
                      kind: set.first,
                    ),
                  ),
                ),
                SelectionMenuButton(
                  key: const Key('participant-box'),
                  action: boxAction(controller, participant.id),
                ),
                IconButton(
                  key: const Key('participant-left'),
                  tooltip: AppStrings.diagramBuilderMoveLeft,
                  icon: const Icon(Icons.arrow_back),
                  onPressed: index > 0 ? () => _move(participant.id, -1) : null,
                ),
                IconButton(
                  key: const Key('participant-right'),
                  tooltip: AppStrings.diagramBuilderMoveRight,
                  icon: const Icon(Icons.arrow_forward),
                  onPressed: index < sequence.participants.length - 1
                      ? () => _move(participant.id, 1)
                      : null,
                ),
                IconButton(
                  key: const Key('participant-remove'),
                  tooltip: AppStrings.diagramBuilderRemove,
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => unawaited(
                    deletePart(context, controller, DraftBox(participant.id)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

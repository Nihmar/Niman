import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/diagrams/builder/sequence_draft.dart';
import 'package:niman/src/diagrams/builder/sequence_participant_draft.dart';
import 'package:niman/src/ui/diagram_builder/builder_controller.dart';
import 'package:niman/src/ui/diagram_builder/builder_heading.dart';
import 'package:niman/src/ui/diagram_builder/confirm_builder_dialog.dart';
import 'package:niman/src/ui/diagram_builder/draft_text_field.dart';
import 'package:niman/src/ui/diagram_builder/row_frame.dart';
import 'package:niman/src/ui/strings.dart';

/// Who takes part in a sequence (#1415): a chip for each participant, and,
/// for the one selected, its name, whether it is a box or a person, where
/// it stands and a way to remove it.
final class SequenceParticipants extends StatelessWidget {
  /// The section over [controller]'s sequence; [onRemoved] hears that a
  /// participant went, and with it some of the items.
  const new({required this.controller, required this.onRemoved, super.key});

  /// What is being built.
  final DiagramBuilderController controller;

  /// Called when a participant was removed from the draft.
  final VoidCallback onRemoved;

  SequenceDraft get _sequence => controller.draft as SequenceDraft;

  void _add() {
    final next = _sequence.addParticipant();
    controller.update(next, select: next.participants.last.id, reveal: true);
  }

  Future<void> _remove(BuildContext context, String id) async {
    final sequence = _sequence;
    final touching = sequence.items
        .where((item) => item.participantIds.contains(id))
        .length;
    if (touching > 0) {
      final go = await confirmBuilderDialog(
        context,
        title: AppStrings.diagramBuilderRemoveParticipantTitle,
        body: AppStrings.diagramBuilderRemoveParticipantBody(touching),
        confirm: AppStrings.diagramBuilderRemove,
      );
      if (!go || !context.mounted) return;
    }
    controller.update(_sequence.removeParticipant(id));
    controller.select(null);
    onRemoved();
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
                  onSelected: (_) => controller.select(p.id),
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
      ],
    );
  }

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
                  onPressed: () => unawaited(_remove(context, participant.id)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:niman/src/diagrams/builder/sequence_item_draft.dart';
import 'package:niman/src/diagrams/builder/sequence_participant_draft.dart';
import 'package:niman/src/ui/diagram_builder/draft_text_field.dart';
import 'package:niman/src/ui/diagram_builder/row_action.dart';
import 'package:niman/src/ui/diagram_builder/row_drag_handle.dart';
import 'package:niman/src/ui/diagram_builder/row_frame.dart';
import 'package:niman/src/ui/diagram_builder/row_menu.dart';
import 'package:niman/src/ui/diagram_builder/sequence_message_row.dart';
import 'package:niman/src/ui/strings.dart';

String _placementLabel(NotePlacement placement) => switch (placement) {
  NotePlacement.leftOf => AppStrings.diagramBuilderNoteLeft,
  NotePlacement.rightOf => AppStrings.diagramBuilderNoteRight,
  NotePlacement.over => AppStrings.diagramBuilderNoteOver,
};

/// One note of a sequence (#1415): where it sits, by whom and what it says.
final class SequenceNoteRow extends StatelessWidget {
  /// The row for [note] at [index] of the items.
  const new({
    required this.index,
    required this.note,
    required this.participants,
    required this.onChanged,
    required this.onDelete,
    this.autofocus = false,
    super.key,
  });

  /// Where the item stands in the list.
  final int index;

  /// The note.
  final NoteDraft note;

  /// The participants to choose from.
  final List<SequenceParticipantDraft> participants;

  /// Called with the note after an edit.
  final ValueChanged<NoteDraft> onChanged;

  /// Called to delete it.
  final VoidCallback onDelete;

  /// Whether the text takes the focus when the row shows.
  final bool autofocus;

  void _placement(NotePlacement placement) {
    final first = note.participants.first;
    onChanged(
      note.copyWith(
        placement: placement,
        participants: placement == NotePlacement.over
            ? note.participants
            : [first],
      ),
    );
  }

  void _across(String? second) {
    final first = note.participants.first;
    onChanged(
      note.copyWith(
        participants: second == null || second == first
            ? [first]
            : [first, second],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final over = note.placement == NotePlacement.over;
    final second = note.participants.length > 1 ? note.participants.last : null;
    return RowFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              RowDragHandle(index: index),
              Icon(Icons.sticky_note_2_outlined, color: scheme.primary),
              const SizedBox(width: 8),
              Expanded(
                child: DropdownButtonFormField<NotePlacement>(
                  key: ValueKey('note-placement-$index-${note.placement}'),
                  initialValue: note.placement,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: AppStrings.diagramBuilderNotePlacement,
                    isDense: true,
                    border: const OutlineInputBorder(),
                  ),
                  items: [
                    for (final placement in NotePlacement.values)
                      DropdownMenuItem(
                        value: placement,
                        child: Text(_placementLabel(placement)),
                      ),
                  ],
                  onChanged: (placement) {
                    if (placement != null) _placement(placement);
                  },
                ),
              ),
              RowMenu(
                actions: const [RowAction.delete],
                onAction: (_) => onDelete(),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(40, 6, 8, 0),
            child: Row(
              children: [
                Expanded(
                  child: ParticipantPicker(
                    fieldKey: ValueKey(
                      'note-first-$index-${note.participants.first}',
                    ),
                    label: AppStrings.diagramBuilderParticipant,
                    participants: participants,
                    value: note.participants.first,
                    onChanged: (id) {
                      if (id == null) return;
                      onChanged(
                        note.copyWith(
                          participants: [id, ...note.participants.skip(1)],
                        ),
                      );
                    },
                  ),
                ),
                if (over) ...[
                  const SizedBox(width: 8),
                  Expanded(
                    child: ParticipantPicker(
                      fieldKey: ValueKey('note-second-$index-$second'),
                      label: AppStrings.diagramBuilderNoteAcross,
                      participants: participants,
                      value: second,
                      none: AppStrings.diagramBuilderNoteAcrossNone,
                      onChanged: _across,
                    ),
                  ),
                ],
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(40, 6, 8, 4),
            child: DraftTextField(
              fieldKey: Key('note-text-$index'),
              value: note.text,
              label: AppStrings.diagramBuilderText,
              autofocus: autofocus,
              onChanged: (text) => onChanged(note.copyWith(text: text)),
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:niman/src/diagrams/builder/sequence_item_draft.dart';
import 'package:niman/src/diagrams/builder/sequence_participant_draft.dart';
import 'package:niman/src/ui/diagram_builder/draft_text_field.dart';
import 'package:niman/src/ui/diagram_builder/message_kind_glyph.dart';
import 'package:niman/src/ui/diagram_builder/row_action.dart';
import 'package:niman/src/ui/diagram_builder/row_drag_handle.dart';
import 'package:niman/src/ui/diagram_builder/row_frame.dart';
import 'package:niman/src/ui/diagram_builder/row_menu.dart';
import 'package:niman/src/ui/strings.dart';

/// A dropdown of the sequence's participants, by their text, choosing one
/// by id; [none] adds an entry for no participant.
final class ParticipantPicker extends StatelessWidget {
  /// A picker named [label] showing [value].
  const new({
    required this.label,
    required this.participants,
    required this.value,
    required this.onChanged,
    this.none,
    this.fieldKey,
    super.key,
  });

  /// The picker's name.
  final String label;

  /// What it offers.
  final List<SequenceParticipantDraft> participants;

  /// The id chosen, or null for none.
  final String? value;

  /// Called with the id chosen, or null for none.
  final ValueChanged<String?> onChanged;

  /// The text of the entry for no participant, or null for no such entry.
  final String? none;

  /// A key for the field, for a test.
  final Key? fieldKey;

  @override
  Widget build(BuildContext context) {
    final known = participants.any((p) => p.id == value);
    return DropdownButtonFormField<String?>(
      key: fieldKey ?? ValueKey('$label-$value'),
      initialValue: known ? value : null,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: label,
        isDense: true,
        border: const OutlineInputBorder(),
      ),
      items: [
        if (none != null) DropdownMenuItem<String?>(child: Text(none!)),
        for (final p in participants)
          DropdownMenuItem<String?>(
            value: p.id,
            child: Text(p.shownLabel, overflow: TextOverflow.ellipsis),
          ),
      ],
      onChanged: onChanged,
    );
  }
}

/// One message of a sequence (#1415): who sends it to whom, how its arrow
/// looks and what it says.
final class SequenceMessageRow extends StatelessWidget {
  /// The row for [message] at [index] of the items.
  const new({
    required this.index,
    required this.message,
    required this.participants,
    required this.onChanged,
    required this.onDelete,
    this.autofocus = false,
    super.key,
  });

  /// Where the item stands in the list.
  final int index;

  /// The message.
  final MessageDraft message;

  /// The participants to choose from.
  final List<SequenceParticipantDraft> participants;

  /// Called with the message after an edit.
  final ValueChanged<MessageDraft> onChanged;

  /// Called to delete it.
  final VoidCallback onDelete;

  /// Whether the text takes the focus when the row shows.
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return RowFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              RowDragHandle(index: index),
              Expanded(
                child: ParticipantPicker(
                  fieldKey: ValueKey('msg-from-$index-${message.from}'),
                  label: AppStrings.diagramBuilderFrom,
                  participants: participants,
                  value: message.from,
                  onChanged: (id) {
                    if (id != null) onChanged(message.copyWith(from: id));
                  },
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 4),
                child: Text('→'),
              ),
              Expanded(
                child: ParticipantPicker(
                  fieldKey: ValueKey('msg-to-$index-${message.to}'),
                  label: AppStrings.diagramBuilderTo,
                  participants: participants,
                  value: message.to,
                  onChanged: (id) {
                    if (id != null) onChanged(message.copyWith(to: id));
                  },
                ),
              ),
              PopupMenuButton<MessageKind>(
                key: Key('msg-kind-$index'),
                tooltip:
                    '${AppStrings.diagramBuilderMessageKind}: '
                    '${messageKindLabel(message.kind)}',
                onSelected: (kind) => onChanged(message.copyWith(kind: kind)),
                itemBuilder: (context) => [
                  for (final kind in MessageKind.values)
                    PopupMenuItem<MessageKind>(
                      value: kind,
                      child: Row(
                        children: [
                          MessageKindGlyph(kind: kind, color: scheme.onSurface),
                          const SizedBox(width: 12),
                          Flexible(child: Text(messageKindLabel(kind))),
                        ],
                      ),
                    ),
                ],
                child: SizedBox(
                  width: 48,
                  height: 48,
                  child: Center(
                    child: MessageKindGlyph(
                      kind: message.kind,
                      color: scheme.primary,
                    ),
                  ),
                ),
              ),
              RowMenu(
                actions: const [RowAction.delete],
                onAction: (_) => onDelete(),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(40, 4, 8, 4),
            child: DraftTextField(
              fieldKey: Key('msg-text-$index'),
              value: message.text,
              label: AppStrings.diagramBuilderText,
              autofocus: autofocus,
              onChanged: (text) => onChanged(message.copyWith(text: text)),
            ),
          ),
        ],
      ),
    );
  }
}

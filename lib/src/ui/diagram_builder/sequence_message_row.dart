import 'package:flutter/material.dart';
import 'package:niman/src/diagrams/builder/sequence_item_draft.dart';
import 'package:niman/src/diagrams/builder/sequence_participant_draft.dart';
import 'package:niman/src/ui/diagram_builder/draft_text_field.dart';
import 'package:niman/src/ui/diagram_builder/message_kind_glyph.dart';
import 'package:niman/src/ui/diagram_builder/paired_fields.dart';
import 'package:niman/src/ui/diagram_builder/participant_picker.dart';
import 'package:niman/src/ui/diagram_builder/row_action.dart';
import 'package:niman/src/ui/diagram_builder/row_drag_handle.dart';
import 'package:niman/src/ui/diagram_builder/row_frame.dart';
import 'package:niman/src/ui/diagram_builder/row_menu.dart';
import 'package:niman/src/ui/diagram_builder/row_moves.dart';
import 'package:niman/src/ui/diagram_builder/selection_action.dart';
import 'package:niman/src/ui/pointer_menu.dart';
import 'package:niman/src/ui/strings.dart';

/// One message of a sequence (#1415): who sends it to whom, how its arrow
/// looks and what it says.
final class SequenceMessageRow extends StatelessWidget {
  /// The row for [message] at [index] of the items.
  const new({
    required this.index,
    required this.message,
    required this.participants,
    required this.onSelect,
    required this.onChanged,
    required this.onText,
    required this.onDelete,
    required this.moves,
    this.more = const [],
    this.selected = false,
    this.autofocus = false,
    super.key,
  });

  /// Where the item stands in the list.
  final int index;

  /// The message.
  final MessageDraft message;

  /// The participants to choose from.
  final List<SequenceParticipantDraft> participants;

  /// What else its menu offers.
  final List<SelectionAction> more;

  /// Whether it is the selected one.
  final bool selected;

  /// Called when the row is chosen.
  final VoidCallback onSelect;

  /// Called with the message after a choice.
  final ValueChanged<MessageDraft> onChanged;

  /// Called with the message after each edit of its text.
  final ValueChanged<MessageDraft> onText;

  /// What moves it from its menu.
  final RowMoves Function() moves;

  /// Called to delete it.
  final VoidCallback onDelete;

  /// Whether the text takes the focus when the row shows.
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return RowFrame(
      selected: selected,
      onTap: onSelect,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              RowDragHandle(index: index),
              Expanded(
                child: PairedFields(
                  between: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 4),
                    child: Text('→'),
                  ),
                  first: ParticipantPicker(
                    fieldKey: ValueKey('msg-from-$index-${message.from}'),
                    label: AppStrings.diagramBuilderFrom,
                    participants: participants,
                    value: message.from,
                    onChanged: (id) {
                      if (id != null) onChanged(message.copyWith(from: id));
                    },
                  ),
                  second: ParticipantPicker(
                    fieldKey: ValueKey('msg-to-$index-${message.to}'),
                    label: AppStrings.diagramBuilderTo,
                    participants: participants,
                    value: message.to,
                    onChanged: (id) {
                      if (id != null) onChanged(message.copyWith(to: id));
                    },
                  ),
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
                    menuItem<MessageKind>(
                      context,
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
                more: more,
                moves: moves,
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
              onFocus: onSelect,
              onChanged: (text) => onText(message.copyWith(text: text)),
            ),
          ),
        ],
      ),
    );
  }
}

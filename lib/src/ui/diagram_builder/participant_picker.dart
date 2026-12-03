import 'package:flutter/material.dart';
import 'package:niman/src/diagrams/builder/sequence_participant_draft.dart';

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

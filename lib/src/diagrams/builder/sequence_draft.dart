/// The sequence diagram the builder edits (#1415): participants, then the
/// messages and notes between them in order.
library;

import 'package:flutter/foundation.dart';
import 'package:niman/src/diagrams/builder/diagram_draft.dart';
import 'package:niman/src/diagrams/builder/draft_ids.dart';
import 'package:niman/src/diagrams/builder/draft_lists.dart';
import 'package:niman/src/diagrams/builder/sequence_item_draft.dart';
import 'package:niman/src/diagrams/builder/sequence_participant_draft.dart';

/// A sequence diagram.
///
/// Messages and notes name participants by id, so renaming a label changes
/// none of them; removing a participant removes every message and note that
/// names it.
@immutable
final class SequenceDraft implements DiagramDraft {
  /// Creates a sequence diagram.
  const new({this.participants = const [], this.items = const []});

  /// The participants, left to right.
  final List<SequenceParticipantDraft> participants;

  /// The messages and notes, top to bottom.
  final List<SequenceItemDraft> items;

  @override
  bool get isComplete => participants.isNotEmpty;

  /// The participant with [id], or null.
  SequenceParticipantDraft? participant(String id) {
    for (final participant in participants) {
      if (participant.id == id) return participant;
    }
    return null;
  }

  /// This sequence with a participant added at the end, given the next free
  /// id.
  SequenceDraft addParticipant({
    String label = '',
    ParticipantKind kind = ParticipantKind.participant,
  }) {
    final id = nextDraftId(participants.map((p) => p.id));
    return _with(
      participants: [
        ...participants,
        SequenceParticipantDraft(id: id, label: label, kind: kind),
      ],
    );
  }

  /// This sequence with a new participant to the right of [from] and a
  /// message from [from] to it: the `+` of a participant.
  SequenceDraft addParticipantAfter(String from) {
    final id = nextDraftId(participants.map((p) => p.id));
    return _with(
      participants: [
        for (final p in participants) ...[
          p,
          if (p.id == from) SequenceParticipantDraft(id: id),
        ],
      ],
      items: [
        ...items,
        MessageDraft(from: from, to: id),
      ],
    );
  }

  /// This sequence with participant [id] given [label] and [kind] where
  /// they are not null; its id and its messages stay.
  SequenceDraft updateParticipant(
    String id, {
    String? label,
    ParticipantKind? kind,
  }) => _with(
    participants: [
      for (final p in participants)
        if (p.id == id) p.copyWith(label: label, kind: kind) else p,
    ],
  );

  /// This sequence without participant [id] and the messages and notes that
  /// name it.
  SequenceDraft removeParticipant(String id) => _with(
    participants: [
      for (final p in participants)
        if (p.id != id) p,
    ],
    items: [
      for (final item in items)
        if (!item.participantIds.contains(id)) item,
    ],
  );

  /// This sequence with the participant at [from] moved to index [to] of
  /// the list it ends up in.
  SequenceDraft moveParticipant(int from, int to) =>
      _with(participants: moveInList(participants, from, to));

  /// This sequence with [item] added at the end.
  SequenceDraft addItem(SequenceItemDraft item) =>
      _with(items: [...items, item]);

  /// This sequence with [item] inserted at [index].
  SequenceDraft insertItem(int index, SequenceItemDraft item) =>
      _with(items: [...items]..insert(index, item));

  /// This sequence with the item at [index] replaced by [item].
  SequenceDraft updateItem(int index, SequenceItemDraft item) =>
      _with(items: [...items]..[index] = item);

  /// This sequence without the item at [index].
  SequenceDraft removeItem(int index) =>
      _with(items: [...items]..removeAt(index));

  /// This sequence with the item at [from] moved to index [to] of the list
  /// it ends up in.
  SequenceDraft moveItem(int from, int to) =>
      _with(items: moveInList(items, from, to));

  SequenceDraft _with({
    List<SequenceParticipantDraft>? participants,
    List<SequenceItemDraft>? items,
  }) => SequenceDraft(
    participants: List.unmodifiable(participants ?? this.participants),
    items: List.unmodifiable(items ?? this.items),
  );

  @override
  bool operator ==(Object other) =>
      other is SequenceDraft &&
      listEquals(other.participants, participants) &&
      listEquals(other.items, items);

  @override
  int get hashCode =>
      Object.hash(Object.hashAll(participants), Object.hashAll(items));
}

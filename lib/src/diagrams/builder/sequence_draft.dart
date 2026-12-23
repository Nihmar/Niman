/// The sequence diagram the builder edits (#1415): participants, then the
/// messages, notes and blocks between them in order.
library;

import 'package:flutter/foundation.dart';
import 'package:niman/src/diagrams/builder/diagram_draft.dart';
import 'package:niman/src/diagrams/builder/draft_ids.dart';
import 'package:niman/src/diagrams/builder/sequence_box_draft.dart';
import 'package:niman/src/diagrams/builder/sequence_item_draft.dart';
import 'package:niman/src/diagrams/builder/sequence_participant_draft.dart';

/// A sequence diagram.
///
/// Messages and notes name participants by id, so renaming a label changes
/// none of them; removing a participant removes every message and note that
/// names it. What the rows and the participants are edited with is in
/// `sequence_rows.dart` and `sequence_boxes.dart`.
@immutable
final class SequenceDraft implements DiagramDraft {
  /// Creates a sequence diagram.
  const new({
    this.participants = const [],
    this.items = const [],
    this.boxes = const [],
    this.preamble = const [],
    this.kept = const [],
  });

  /// The participants, left to right.
  final List<SequenceParticipantDraft> participants;

  /// What happens, top to bottom.
  final List<SequenceItemDraft> items;

  /// The boxes round participants, in no order: each is where its
  /// participants are.
  final List<SequenceBoxDraft> boxes;

  /// The lines kept as written before the header.
  final List<String> preamble;

  /// The lines kept as written after the header.
  final List<String> kept;

  @override
  bool get isComplete => participants.isNotEmpty;

  /// The participant with [id], or null.
  SequenceParticipantDraft? participant(String id) {
    for (final participant in participants) {
      if (participant.id == id) return participant;
    }
    return null;
  }

  /// The box with [id], or null.
  SequenceBoxDraft? box(String id) {
    for (final box in boxes) {
      if (box.id == id) return box;
    }
    return null;
  }

  /// Every line kept as it was written.
  Iterable<String> get keptLines => [
    ...preamble,
    ...kept,
    for (final p in participants) ...p.kept,
    for (final box in boxes) ...[...box.kept, ...box.keptAtEnd],
    for (final item in items)
      if (item is KeptLineDraft) item.text,
  ];

  /// An id no participant has and no kept line names.
  String get freshId => nextDraftId({
    for (final p in participants) p.id,
    for (final line in keptLines) ...wordsOf(line),
  });

  /// This sequence with participant [id] given [label] and [kind] where
  /// they are not null; its id and its messages stay.
  SequenceDraft updateParticipant(
    String id, {
    String? label,
    ParticipantKind? kind,
  }) => copyWith(
    participants: [
      for (final p in participants)
        if (p.id == id) p.copyWith(label: label, kind: kind) else p,
    ],
  );

  /// This sequence with [item] added at the end.
  SequenceDraft addItem(SequenceItemDraft item) =>
      copyWith(items: [...items, item]);

  /// This sequence with [item] inserted at [index].
  SequenceDraft insertItem(int index, SequenceItemDraft item) =>
      copyWith(items: [...items]..insert(index, item));

  /// This sequence with the item at [index] replaced by [item].
  SequenceDraft updateItem(int index, SequenceItemDraft item) =>
      copyWith(items: [...items]..[index] = item);

  /// This sequence with what is given changed.
  SequenceDraft copyWith({
    List<SequenceParticipantDraft>? participants,
    List<SequenceItemDraft>? items,
    List<SequenceBoxDraft>? boxes,
    List<String>? preamble,
    List<String>? kept,
  }) => SequenceDraft(
    participants: List.unmodifiable(participants ?? this.participants),
    items: List.unmodifiable(items ?? this.items),
    boxes: List.unmodifiable(boxes ?? this.boxes),
    preamble: List.unmodifiable(preamble ?? this.preamble),
    kept: List.unmodifiable(kept ?? this.kept),
  );

  @override
  bool operator ==(Object other) =>
      other is SequenceDraft &&
      listEquals(other.participants, participants) &&
      listEquals(other.items, items) &&
      setEquals(other.boxes.toSet(), boxes.toSet()) &&
      listEquals(other.preamble, preamble) &&
      listEquals(other.kept, kept);

  @override
  int get hashCode => Object.hash(
    Object.hashAll(participants),
    Object.hashAll(items),
    Object.hashAllUnordered(boxes),
    Object.hashAll(preamble),
    Object.hashAll(kept),
  );
}

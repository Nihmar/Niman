/// A participant of the sequence the builder edits (#1415).
library;

import 'package:flutter/foundation.dart';

/// How a participant is drawn: as a box, or as a person.
enum ParticipantKind {
  /// A box, `participant`.
  participant,

  /// A person, `actor`.
  actor,
}

/// One participant: an [id] messages name, and the [label] in its box.
@immutable
final class SequenceParticipantDraft {
  /// Creates a participant.
  const new({
    required this.id,
    this.label = '',
    this.kind = ParticipantKind.participant,
    this.box,
    this.kept = const [],
  });

  /// The id messages and notes name; never shown.
  final String id;

  /// The text in its box. Empty is drawn as the id.
  final String label;

  /// A box or a person.
  final ParticipantKind kind;

  /// The id of the box it is in, or null.
  final String? box;

  /// The lines kept as written after it.
  final List<String> kept;

  /// The text its box is drawn with: the label, or the id when it is empty.
  String get shownLabel => label.isEmpty ? id : label;

  /// This participant with what is given changed; the id and the box stay.
  SequenceParticipantDraft copyWith({
    String? label,
    ParticipantKind? kind,
    List<String>? kept,
  }) => SequenceParticipantDraft(
    id: id,
    label: label ?? this.label,
    kind: kind ?? this.kind,
    box: box,
    kept: kept ?? this.kept,
  );

  /// This participant in the box [id], or in none.
  SequenceParticipantDraft inBox(String? id) => SequenceParticipantDraft(
    id: this.id,
    label: label,
    kind: kind,
    box: id,
    kept: kept,
  );

  @override
  bool operator ==(Object other) =>
      other is SequenceParticipantDraft &&
      other.id == id &&
      other.shownLabel == shownLabel &&
      other.kind == kind &&
      other.box == box &&
      listEquals(other.kept, kept);

  @override
  int get hashCode =>
      Object.hash(id, shownLabel, kind, box, Object.hashAll(kept));

  @override
  String toString() => 'SequenceParticipantDraft($id, $kind, $label, in $box)';
}

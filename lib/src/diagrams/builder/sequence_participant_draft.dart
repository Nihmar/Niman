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
  });

  /// The id messages and notes name; never shown.
  final String id;

  /// The text in its box. Empty is drawn as the id.
  final String label;

  /// A box or a person.
  final ParticipantKind kind;

  /// The text its box is drawn with: the label, or the id when it is empty.
  String get shownLabel => label.isEmpty ? id : label;

  /// This participant with [label] and [kind] changed where they are not
  /// null; the id stays.
  SequenceParticipantDraft copyWith({String? label, ParticipantKind? kind}) =>
      SequenceParticipantDraft(
        id: id,
        label: label ?? this.label,
        kind: kind ?? this.kind,
      );

  @override
  bool operator ==(Object other) =>
      other is SequenceParticipantDraft &&
      other.id == id &&
      other.shownLabel == shownLabel &&
      other.kind == kind;

  @override
  int get hashCode => Object.hash(id, shownLabel, kind);

  @override
  String toString() => 'SequenceParticipantDraft($id, $kind, $label)';
}

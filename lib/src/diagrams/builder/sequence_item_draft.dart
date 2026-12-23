/// The messages and notes of the sequence the builder edits (#1415).
library;

import 'package:flutter/foundation.dart';

/// What a message's arrow looks like, with the spelling Mermaid gives it.
enum MessageKind {
  /// A request: a solid line, a filled head, `->>`.
  request('->>'),

  /// A reply: a dashed line, a filled head, `-->>`.
  reply('-->>'),

  /// A solid line with no head, `->`.
  line('->'),

  /// A dashed line with no head, `-->`.
  dashedLine('-->'),

  /// A solid line ending in a cross, `-x`.
  cross('-x'),

  /// A dashed line ending in a cross, `--x`.
  dashedCross('--x'),

  /// A solid line with an open head, an asynchronous call, `-)`.
  async('-)'),

  /// A dashed line with an open head, `--)`.
  dashedAsync('--)');

  new(this.arrow);

  /// What is written between the two ids.
  final String arrow;
}

/// Something in a sequence, in the order it happens: a [MessageDraft] or a
/// [NoteDraft].
sealed class SequenceItemDraft {
  const new();

  /// The ids of the participants this item names.
  List<String> get participantIds;
}

/// A message from one participant to another (or to itself).
@immutable
final class MessageDraft extends SequenceItemDraft {
  /// Creates a message.
  const new({
    required this.from,
    required this.to,
    this.text = '',
    this.kind = MessageKind.request,
  });

  /// The id of the sender.
  final String from;

  /// The id of the receiver.
  final String to;

  /// What is written on the arrow; may be empty.
  final String text;

  /// How the arrow looks.
  final MessageKind kind;

  @override
  List<String> get participantIds => [from, to];

  /// This message with its ends, text or kind changed where not null.
  MessageDraft copyWith({
    String? from,
    String? to,
    String? text,
    MessageKind? kind,
  }) => MessageDraft(
    from: from ?? this.from,
    to: to ?? this.to,
    text: text ?? this.text,
    kind: kind ?? this.kind,
  );

  @override
  bool operator ==(Object other) =>
      other is MessageDraft &&
      other.from == from &&
      other.to == to &&
      other.text == text &&
      other.kind == kind;

  @override
  int get hashCode => Object.hash(from, to, text, kind);

  @override
  String toString() => 'MessageDraft($from ${kind.arrow} $to: $text)';
}

/// Where a note sits.
enum NotePlacement {
  /// To the left of one participant.
  leftOf('left of'),

  /// To the right of one participant.
  rightOf('right of'),

  /// Over one participant, or across two.
  over('over');

  new(this.keyword);

  /// The words Mermaid writes it with.
  final String keyword;
}

/// A note beside or across participants.
@immutable
final class NoteDraft extends SequenceItemDraft {
  /// Creates a note on [participants]: one for left of and right of, one or
  /// two for over.
  const new({
    required this.placement,
    required this.participants,
    this.text = '',
  });

  /// Where it sits.
  final NotePlacement placement;

  /// The ids of the participants it sits by.
  final List<String> participants;

  /// What it says; may be empty.
  final String text;

  @override
  List<String> get participantIds => participants;

  /// This note with its placement, participants or text changed where not
  /// null.
  NoteDraft copyWith({
    NotePlacement? placement,
    List<String>? participants,
    String? text,
  }) => NoteDraft(
    placement: placement ?? this.placement,
    participants: participants ?? this.participants,
    text: text ?? this.text,
  );

  /// This note at [placement]: beside one participant it keeps only the
  /// first, as Mermaid does.
  NoteDraft placed(NotePlacement placement) => copyWith(
    placement: placement,
    participants: placement == NotePlacement.over
        ? participants
        : [participants.first],
  );

  @override
  bool operator ==(Object other) =>
      other is NoteDraft &&
      other.placement == placement &&
      listEquals(other.participants, participants) &&
      other.text == text;

  @override
  int get hashCode =>
      Object.hash(placement, Object.hashAll(participants), text);

  @override
  String toString() => 'NoteDraft(${placement.keyword} $participants: $text)';
}

/// What happens in the sequence the builder edits, a row each (#1415,
/// #1584).
library;

import 'package:flutter/foundation.dart';
import 'package:niman/src/diagrams/builder/sequence_words.dart';

export 'package:niman/src/diagrams/builder/sequence_words.dart';

/// A row of a sequence, in the order it is written.
///
/// A block is not one row but several, as in Mermaid: a [BlockDraft] opens
/// it, a [SectionDraft] starts another of its sections, a [BlockEndDraft]
/// closes it, and what stands between is in it.
@immutable
sealed class SequenceItemDraft {
  const new();

  /// The ids of the participants this item names.
  List<String> get participantIds => const [];
}

/// A message from one participant to another (or to itself).
final class MessageDraft extends SequenceItemDraft {
  /// Creates a message.
  const new({
    required this.from,
    required this.to,
    this.text = '',
    this.kind = MessageKind.request,
    this.activates = false,
    this.deactivates = false,
  }) : assert(!activates || !deactivates, 'a message has one mark');

  /// The id of the sender.
  final String from;

  /// The id of the receiver.
  final String to;

  /// What is written on the arrow; may be empty.
  final String text;

  /// How the arrow looks.
  final MessageKind kind;

  /// Whether the receiver is active from here, `->>+`.
  final bool activates;

  /// Whether the sender is active no more from here, `->>-`.
  final bool deactivates;

  @override
  List<String> get participantIds => [from, to];

  /// This message with its ends, text or kind changed where not null; its
  /// mark stays.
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
    activates: activates,
    deactivates: deactivates,
  );

  /// This message marked `+`, `-`, or with no mark.
  MessageDraft marked({bool activates = false, bool deactivates = false}) =>
      MessageDraft(
        from: from,
        to: to,
        text: text,
        kind: kind,
        activates: activates,
        deactivates: deactivates,
      );

  @override
  bool operator ==(Object other) =>
      other is MessageDraft &&
      other.from == from &&
      other.to == to &&
      other.text == text &&
      other.kind == kind &&
      other.activates == activates &&
      other.deactivates == deactivates;

  @override
  int get hashCode => Object.hash(from, to, text, kind, activates, deactivates);

  @override
  String toString() => 'MessageDraft($from ${kind.arrow} $to: $text)';
}

/// A note beside or across participants.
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

/// What opens a block.
final class BlockDraft extends SequenceItemDraft {
  /// Opens a block of [kind] with its first section's [label].
  const new({required this.kind, this.label = ''});

  /// What the block says of what it holds.
  final BlockKind kind;

  /// What is written by its name; the colour, as written, of a
  /// [BlockKind.rect].
  final String label;

  /// This block with its kind or its label changed.
  BlockDraft copyWith({BlockKind? kind, String? label}) =>
      BlockDraft(kind: kind ?? this.kind, label: label ?? this.label);

  @override
  bool operator ==(Object other) =>
      other is BlockDraft && other.kind == kind && other.label == label;

  @override
  int get hashCode => Object.hash(kind, label);

  @override
  String toString() => 'BlockDraft(${kind.keyword} $label)';
}

/// What starts another section of the block around it: `else`, `and`,
/// `option`, by the block's kind.
final class SectionDraft extends SequenceItemDraft {
  /// A section with its [label].
  const new([this.label = '']);

  /// What is written at its head; may be empty.
  final String label;

  @override
  bool operator ==(Object other) =>
      other is SectionDraft && other.label == label;

  @override
  int get hashCode => Object.hash(SectionDraft, label);

  @override
  String toString() => 'SectionDraft($label)';
}

/// The `end` of a block.
final class BlockEndDraft extends SequenceItemDraft {
  /// Closes the block opened last.
  const new();

  @override
  bool operator ==(Object other) => other is BlockEndDraft;

  @override
  int get hashCode => (BlockEndDraft).hashCode;

  @override
  String toString() => 'BlockEndDraft()';
}

/// `activate A`, or `deactivate A`.
final class ActivationDraft extends SequenceItemDraft {
  /// Makes [participant] active, or active no more.
  const new(this.participant, {required this.active});

  /// The participant's id.
  final String participant;

  /// Whether it starts or ends.
  final bool active;

  @override
  List<String> get participantIds => [participant];

  @override
  bool operator ==(Object other) =>
      other is ActivationDraft &&
      other.participant == participant &&
      other.active == active;

  @override
  int get hashCode => Object.hash(participant, active);

  @override
  String toString() => 'ActivationDraft($participant, $active)';
}

/// `autonumber`: the messages after it carry a number, or no more.
final class AutonumberDraft extends SequenceItemDraft {
  /// Numbers from [start] by [step], or as before where they are null.
  const new({this.start, this.step, this.visible = true})
    : assert(start != null || step == null, 'a step comes after a start');

  /// The next message's number, or null for the one that is its turn.
  final int? start;

  /// How much each adds, or null for one.
  final int? step;

  /// Whether they are shown; `autonumber off` hides them.
  final bool visible;

  @override
  bool operator ==(Object other) =>
      other is AutonumberDraft &&
      other.start == start &&
      other.step == step &&
      other.visible == visible;

  @override
  int get hashCode => Object.hash(start, step, visible);

  @override
  String toString() => 'AutonumberDraft($start, $step, $visible)';
}

/// A line kept as it was written: a comment, a link, a title.
final class KeptLineDraft extends SequenceItemDraft {
  /// Keeps the line [text].
  const new(this.text);

  /// The line.
  final String text;

  @override
  bool operator ==(Object other) =>
      other is KeptLineDraft && other.text == text;

  @override
  int get hashCode => Object.hash(KeptLineDraft, text);

  @override
  String toString() => 'KeptLineDraft($text)';
}

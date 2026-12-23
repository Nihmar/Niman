/// The sequence-diagram model (#530): participants and the boxes round
/// them, the messages between them and their numbers, notes, activations,
/// and the frames and shades drawn round a run of them.
///
/// Like the flowchart model it carries no geometry; the layout places it and
/// the two drawings (canvas and SVG) share it.
library;

import 'package:flutter/painting.dart';

/// What a message's head is capped with.
enum SequenceArrow {
  /// A filled arrowhead (`->>`, `-->>`).
  filled,

  /// An open arrowhead (`-)`, `--)`).
  open,

  /// A cross (`-x`, `--x`).
  cross,

  /// No head (`->`, `-->`).
  none,
}

/// One participant in the exchange.
final class SequenceParticipant {
  /// Creates a participant.
  const new({
    required this.id,
    required this.label,
    this.isActor = false,
    this.box,
  });

  /// The name messages refer to it by.
  final String id;

  /// The text in its box, its alias when one was declared.
  final String label;

  /// Whether it is drawn as a person rather than a box (`actor`).
  final bool isActor;

  /// Which of [SequenceDiagram.boxes] it was declared in, or null.
  final int? box;
}

/// A `box … end` round some of the participants.
final class SequenceBox {
  /// Creates a box.
  const new({required this.title, this.colorText, this.color});

  /// What is written over it, or empty.
  final String title;

  /// Its colour as it was written, or null when none was.
  final String? colorText;

  /// Its colour, or null for the theme's.
  final Color? color;
}

/// One thing that happens down the diagram.
sealed class SequenceItem {
  /// Const for subclasses.
  const new();
}

/// A message from one participant to another.
final class SequenceMessage extends SequenceItem {
  /// Creates a message.
  const new({
    required this.from,
    required this.to,
    required this.text,
    this.dashed = false,
    this.twoWay = false,
    this.arrow = SequenceArrow.filled,
    this.activates = false,
    this.deactivates = false,
  });

  /// The sender's id.
  final String from;

  /// The receiver's id.
  final String to;

  /// The text on the arrow.
  final String text;

  /// Whether the line is dotted.
  final bool dashed;

  /// The head the arrow ends with.
  final SequenceArrow arrow;

  /// Whether its tail carries the same head (`<<->>`, `<<-->>`).
  final bool twoWay;

  /// Whether the receiver starts being active with it (`->>+`).
  final bool activates;

  /// Whether the sender stops being active with it (`->>-`).
  final bool deactivates;
}

/// An `activate` or a `deactivate`: from here on a participant is at work,
/// or no longer is.
final class SequenceActivation extends SequenceItem {
  /// Creates an activation of [participant].
  const new({required this.participant, required this.active});

  /// The participant's id.
  final String participant;

  /// Whether it starts rather than stops.
  final bool active;
}

/// An `autonumber`: from here on the messages carry their numbers.
final class SequenceNumbering extends SequenceItem {
  /// Creates one.
  const new({this.start, this.step, this.visible = true});

  /// The next message's number, or null to go on counting.
  final int? start;

  /// How much each message adds, or null to keep it as it is.
  final int? step;

  /// Whether the numbers show; `autonumber off` hides them.
  final bool visible;
}

/// A `rect … end`: a coloured shade behind a run of items.
final class SequenceShade extends SequenceItem {
  /// Creates a shade.
  const new({required this.colorText, required this.items, this.color});

  /// Its colour as it was written, or empty.
  final String colorText;

  /// Its colour, or null for the theme's.
  final Color? color;

  /// What it lies behind.
  final List<SequenceItem> items;
}

/// Where a note sits.
enum SequenceNotePlacement {
  /// Over the participant, or spanning two.
  over,

  /// To the left of the participant.
  leftOf,

  /// To the right of the participant.
  rightOf,
}

/// A note beside or over the lifelines.
final class SequenceNote extends SequenceItem {
  /// Creates a note.
  const new({
    required this.placement,
    required this.participants,
    required this.text,
  });

  /// Where it sits.
  final SequenceNotePlacement placement;

  /// The ids it is placed relative to.
  final List<String> participants;

  /// Its text.
  final String text;
}

/// The kind of frame a block draws.
enum SequenceBlockKind {
  /// `loop`.
  loop,

  /// `opt`.
  opt,

  /// `alt`.
  alt,

  /// `par`.
  par,

  /// `critical`.
  critical,

  /// `break` — a keyword in Dart, so the value is named for what the
  /// frame does: the exchange breaks out of the sequence there.
  breakOut;

  /// The word drawn on its tab.
  String get title => switch (this) {
    SequenceBlockKind.loop => 'loop',
    SequenceBlockKind.opt => 'opt',
    SequenceBlockKind.alt => 'alt',
    SequenceBlockKind.par => 'par',
    SequenceBlockKind.critical => 'critical',
    SequenceBlockKind.breakOut => 'break',
  };
}

/// One section of a block, split by `else`/`and`.
final class SequenceSection {
  /// Creates a section.
  const new({required this.label, required this.items});

  /// The text after `else`/`and`, or empty.
  final String label;

  /// What happens in it.
  final List<SequenceItem> items;
}

/// A frame around a run of items.
final class SequenceBlock extends SequenceItem {
  /// Creates a block.
  const new({required this.kind, required this.sections});

  /// The frame's kind.
  final SequenceBlockKind kind;

  /// Its sections, one unless split.
  final List<SequenceSection> sections;
}

/// A parsed sequence diagram.
final class SequenceDiagram {
  /// Creates a sequence diagram.
  const new({
    required this.participants,
    required this.items,
    this.boxes = const [],
    this.skipped = const [],
    this.unmet = const [],
  });

  /// Every participant, in the order they first appear.
  final List<SequenceParticipant> participants;

  /// The top-level items, in order.
  final List<SequenceItem> items;

  /// The boxes round some of the participants, in the order written.
  final List<SequenceBox> boxes;

  /// The statements the parser stepped over, as they were written: a title,
  /// a link, the `create` and `destroy` it draws as if they always were.
  final List<String> skipped;

  /// Those of [skipped] that name a participant not read yet, each after how
  /// many were: with a `link` another Mermaid adds them there, before the
  /// ones that follow.
  final List<String> unmet;
}

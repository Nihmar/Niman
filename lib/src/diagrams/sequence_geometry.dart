/// Where a sequence diagram's parts sit once laid out (#530).
///
/// Geometry only, in logical pixels: the canvas and the SVG both draw from
/// it, so neither keeps a measurement of its own. Every part can be moved
/// across, which is how the layout makes room for what reaches left of the
/// first participant.
library;

import 'package:flutter/painting.dart';
import 'package:niman/src/diagrams/sequence_model.dart';

/// A sequence diagram with every part placed.
final class SequenceLayout {
  /// Creates a layout.
  const new({
    required this.size,
    required this.participants,
    required this.messages,
    required this.notes,
    required this.frames,
    this.boxes = const [],
    this.shades = const [],
    this.activations = const [],
  });

  /// The drawing's size.
  final Size size;

  /// The participant boxes and lifelines.
  final List<LaidOutParticipant> participants;

  /// The messages.
  final List<LaidOutMessage> messages;

  /// The notes.
  final List<LaidOutNote> notes;

  /// The frames, outermost first, so they can be painted in order.
  final List<LaidOutFrame> frames;

  /// The boxes round participants.
  final List<LaidOutBox> boxes;

  /// The shades of the `rect`s, outermost first.
  final List<LaidOutShade> shades;

  /// The bars on the lifelines of who is active, an outer one before the
  /// ones it carries.
  final List<Rect> activations;
}

/// One box round participants, from over their heads to under their feet.
final class LaidOutBox {
  /// Creates a placed box.
  const new({required this.box, required this.rect, required this.titleBox});

  /// The model.
  final SequenceBox box;

  /// Where it sits.
  final Rect rect;

  /// Where its title is written.
  final Rect titleBox;

  /// This, [dx] to the right.
  LaidOutBox moved(double dx) => LaidOutBox(
    box: box,
    rect: rect.translate(dx, 0),
    titleBox: titleBox.translate(dx, 0),
  );
}

/// One `rect`'s shade.
final class LaidOutShade {
  /// Creates a placed shade.
  const new({required this.shade, required this.rect});

  /// The model.
  final SequenceShade shade;

  /// Where it lies.
  final Rect rect;

  /// This, [dx] to the right.
  LaidOutShade moved(double dx) =>
      LaidOutShade(shade: shade, rect: rect.translate(dx, 0));
}

/// One participant's boxes, at the top and the foot, and its lifeline.
final class LaidOutParticipant {
  /// Creates a placed participant.
  const new({
    required this.participant,
    required this.head,
    required this.foot,
    required this.lines,
  });

  /// The model.
  final SequenceParticipant participant;

  /// Its box at the top.
  final Rect head;

  /// The same box at the foot, where a long exchange is read back to.
  final Rect foot;

  /// Its label, wrapped.
  final List<String> lines;

  /// The x its lifeline and messages meet.
  double get centerX => head.center.dx;

  /// This, [dx] to the right.
  LaidOutParticipant moved(double dx) => LaidOutParticipant(
    participant: participant,
    head: head.translate(dx, 0),
    foot: foot.translate(dx, 0),
    lines: lines,
  );
}

/// One message's arrow and its text.
final class LaidOutMessage {
  /// Creates a placed message.
  const new({
    required this.message,
    required this.y,
    required this.fromX,
    required this.toX,
    required this.textBox,
    required this.text,
    this.loop,
    this.number,
    this.numberBox,
  });

  /// The model.
  final SequenceMessage message;

  /// The arrow's y; for a message to itself, where its loop leaves.
  final double y;

  /// The tail's x.
  final double fromX;

  /// The head's x.
  final double toX;

  /// Where the text sits.
  final Rect textBox;

  /// The text, wrapped.
  final List<String> text;

  /// The box a message to its own sender loops round, or null.
  final Rect? loop;

  /// Its number under an `autonumber`, or null.
  final String? number;

  /// The badge at its tail the number is written in, or null.
  final Rect? numberBox;

  /// This, [dx] to the right.
  LaidOutMessage moved(double dx) => LaidOutMessage(
    message: message,
    y: y,
    fromX: fromX + dx,
    toX: toX + dx,
    textBox: textBox.translate(dx, 0),
    text: text,
    loop: loop?.translate(dx, 0),
    number: number,
    numberBox: numberBox?.translate(dx, 0),
  );
}

/// One note's box and text.
final class LaidOutNote {
  /// Creates a placed note.
  const new({required this.note, required this.rect, required this.lines});

  /// The model.
  final SequenceNote note;

  /// Its box.
  final Rect rect;

  /// Its text, wrapped.
  final List<String> lines;

  /// This, [dx] to the right.
  LaidOutNote moved(double dx) =>
      LaidOutNote(note: note, rect: rect.translate(dx, 0), lines: lines);
}

/// One frame, its tab and its section separators.
final class LaidOutFrame {
  /// Creates a placed frame.
  const new({
    required this.block,
    required this.rect,
    required this.tab,
    required this.label,
    required this.separators,
  });

  /// The model.
  final SequenceBlock block;

  /// The model's kind.
  SequenceBlockKind get kind => block.kind;

  /// The frame's box.
  final Rect rect;

  /// The tab its kind is written in, at the top left.
  final Rect tab;

  /// The text after the tab: the first section's condition.
  final String label;

  /// The separators, with the text on each.
  final List<({double y, String label})> separators;

  /// This, [dx] to the right.
  LaidOutFrame moved(double dx) => LaidOutFrame(
    block: block,
    rect: rect.translate(dx, 0),
    tab: tab.translate(dx, 0),
    label: label,
    separators: separators,
  );
}

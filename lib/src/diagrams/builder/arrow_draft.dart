/// An arrow of the flowchart the builder edits (#1415): which steps it
/// joins and how it is drawn.
library;

import 'package:flutter/foundation.dart';

/// How an arrow's line is drawn.
enum ArrowLine {
  /// A plain line.
  solid,

  /// A dotted line.
  dotted,

  /// A thick line.
  thick,

  /// A link that places its steps and draws nothing, `~~~`.
  invisible,
}

/// What an arrow ends in.
enum ArrowEnds {
  /// An arrowhead at the target: `-->`.
  arrow,

  /// A line with no head: `---`.
  none,

  /// An arrowhead at each end: `<-->`.
  both,

  /// A circle at the target: `--o`.
  circle,

  /// A cross at the target: `--x`.
  cross,
}

/// One arrow: from a step to a step, or to a group, with an optional label.
@immutable
final class ArrowDraft {
  /// Creates an arrow.
  const new({
    required this.from,
    required this.to,
    this.label,
    this.line = ArrowLine.solid,
    this.ends = ArrowEnds.arrow,
    this.writtenIn,
    this.looks = const [],
    this.kept = const [],
  });

  /// The id of the step or group it leaves.
  final String from;

  /// The id of the step or group it reaches.
  final String to;

  /// The text on the arrow; null or empty is none.
  final String? label;

  /// How the line is drawn.
  final ArrowLine line;

  /// What the line ends in; an invisible link has none.
  final ArrowEnds ends;

  /// The state diagram's group it is written in, or null for none. It is
  /// drawn the same: it is kept for the arrows to stay in their order.
  final String? writtenIn;

  /// What each `linkStyle` gives it, as written. They go with the arrow,
  /// whatever its place becomes.
  final List<String> looks;

  /// The lines kept as written after it.
  final List<String> kept;

  /// This arrow with what is given changed. [label] null
  /// keeps the label; [clearLabel] drops it.
  ArrowDraft copyWith({
    String? from,
    String? to,
    String? label,
    bool clearLabel = false,
    ArrowLine? line,
    ArrowEnds? ends,
    List<String>? kept,
  }) => ArrowDraft(
    from: from ?? this.from,
    to: to ?? this.to,
    label: clearLabel ? null : label ?? this.label,
    line: line ?? this.line,
    ends: ends ?? this.ends,
    writtenIn: writtenIn,
    looks: looks,
    kept: kept ?? this.kept,
  );

  /// This arrow's label as Mermaid draws it: null when there is none.
  String? get effectiveLabel =>
      (label == null || label!.isEmpty) ? null : label;

  /// This arrow's ends as Mermaid reads them: an invisible link has none.
  ArrowEnds get effectiveEnds =>
      line == ArrowLine.invisible ? ArrowEnds.none : ends;

  /// This arrow written in the group [id], or in none.
  ArrowDraft inside(String? id) => ArrowDraft(
    from: from,
    to: to,
    label: label,
    line: line,
    ends: ends,
    writtenIn: id,
    looks: looks,
    kept: kept,
  );

  @override
  bool operator ==(Object other) =>
      other is ArrowDraft &&
      other.from == from &&
      other.to == to &&
      other.effectiveLabel == effectiveLabel &&
      other.line == line &&
      other.effectiveEnds == effectiveEnds &&
      listEquals(other.looks, looks) &&
      listEquals(other.kept, kept);

  @override
  int get hashCode => Object.hash(
    from,
    to,
    effectiveLabel,
    line,
    effectiveEnds,
    Object.hashAll(looks),
    Object.hashAll(kept),
  );

  @override
  String toString() => 'ArrowDraft($from $line/$ends $to, $label)';
}

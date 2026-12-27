/// A step of the flowchart the builder edits (#1415): the box a person sees
/// and names, with the id Mermaid joins arrows by.
library;

import 'package:flutter/foundation.dart';

/// The shapes a step is offered in, with the brackets Mermaid writes them
/// in.
enum StepShape {
  /// A rectangle, `[ ]`.
  box('[', ']'),

  /// A rectangle with rounded corners, `( )`.
  rounded('(', ')'),

  /// A pill, `([ ])`.
  pill('([', '])'),

  /// A diamond: a question with branches, `{ }`.
  choice('{', '}'),

  /// A circle, `(( ))`.
  circle('((', '))'),

  /// A circle in a circle, `((( )))`.
  doubleCircle('(((', ')))'),

  /// A rectangle with a bar at each side, `[[ ]]`.
  subroutine('[[', ']]'),

  /// A cylinder, `[( )]`.
  database('[(', ')]'),

  /// A hexagon, `{{ }}`.
  hexagon('{{', '}}'),

  /// A box with a notch at its left, `> ]`.
  flag('>', ']'),

  /// A box leaning right, `[/ /]`.
  parallelogram('[/', '/]'),

  /// A box leaning left, `[\\ \\]`.
  parallelogramAlt(r'[\', r'\]'),

  /// A box narrower at the top, `[/ \\]`.
  trapezoid('[/', r'\]'),

  /// A box narrower at the foot, `[\\ /]`.
  trapezoidAlt(r'[\', '/]'),

  /// Where a state diagram starts: `[*]` before an arrow.
  start('', ''),

  /// Where a state diagram ends: `[*]` after an arrow.
  end('', ''),

  /// A state diagram's bar that parts one arrow in several: `<<fork>>`.
  fork('', ''),

  /// The bar that joins several into one: `<<join>>`, drawn the same.
  join('', ''),

  /// A note on a state.
  note('', '');

  new(this.open, this.close);

  /// What opens the label.
  final String open;

  /// What closes it.
  final String close;

  /// The shapes of a flowchart's steps.
  static final List<StepShape> ofFlowchart = [
    for (final shape in values)
      if (shape.open.isNotEmpty) shape,
  ];

  /// The shapes a state is given; a start, an end and a note are added as
  /// they are.
  static const List<StepShape> ofState = [rounded, choice, fork];
}

/// One step: an [id] that never changes once given, a [label] the person
/// edits, a [shape], and the [group] it is in.
@immutable
final class StepDraft {
  /// Creates a step.
  const new({
    required this.id,
    required this.label,
    this.shape = StepShape.box,
    this.group,
    this.className,
    this.noteOn,
    this.isLeft = false,
    this.kept = const [],
  });

  /// The id arrows name; letters and digits, never shown.
  final String id;

  /// The text in the box. Empty is drawn as the id, as Mermaid does for a
  /// box with no text.
  final String label;

  /// The shape of the box.
  final StepShape shape;

  /// The id of the group it is in, or null.
  final String? group;

  /// The class written after it, `:::name`, or null. Mermaid takes one
  /// there; any other is a `ClassUseDraft`'s.
  final String? className;

  /// What a [StepShape.note] is on: a state or a group.
  final String? noteOn;

  /// Whether a note is on the left of it.
  final bool isLeft;

  /// The lines kept as written after it.
  final List<String> kept;

  /// The text the box is drawn with: the label, or the id when it is empty.
  String get shownLabel => label.isEmpty ? id : label;

  /// This step with what is given changed; the rest stays.
  StepDraft copyWith({
    String? label,
    StepShape? shape,
    bool? isLeft,
    List<String>? kept,
  }) => StepDraft(
    id: id,
    label: label ?? this.label,
    shape: shape ?? this.shape,
    group: group,
    className: className,
    noteOn: noteOn,
    isLeft: isLeft ?? this.isLeft,
    kept: kept ?? this.kept,
  );

  /// This step in the group [id], or in none.
  StepDraft inGroup(String? id) => StepDraft(
    id: this.id,
    label: label,
    shape: shape,
    group: id,
    className: className,
    noteOn: noteOn,
    isLeft: isLeft,
    kept: kept,
  );

  /// This step with the class [name] after it, or with none.
  StepDraft withClass(String? name) => StepDraft(
    id: id,
    label: label,
    shape: shape,
    group: group,
    className: name,
    kept: kept,
  );

  @override
  bool operator ==(Object other) =>
      other is StepDraft &&
      other.id == id &&
      other.shownLabel == shownLabel &&
      other.shape == shape &&
      other.group == group &&
      other.className == className &&
      other.noteOn == noteOn &&
      other.isLeft == isLeft &&
      listEquals(other.kept, kept);

  @override
  int get hashCode => Object.hash(
    id,
    shownLabel,
    shape,
    group,
    className,
    noteOn,
    isLeft,
    Object.hashAll(kept),
  );

  @override
  String toString() => 'StepDraft($id, $shape, $label, in $group)';
}

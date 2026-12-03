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
  circle('((', '))');

  new(this.open, this.close);

  /// What opens the label.
  final String open;

  /// What closes it.
  final String close;
}

/// One step: an [id] that never changes once given, a [label] the person
/// edits, and a [shape].
@immutable
final class StepDraft {
  /// Creates a step.
  const new({
    required this.id,
    required this.label,
    this.shape = StepShape.box,
  });

  /// The id arrows name; letters and digits, never shown.
  final String id;

  /// The text in the box. Empty is drawn as the id, as Mermaid does for a
  /// box with no text.
  final String label;

  /// The shape of the box.
  final StepShape shape;

  /// The text the box is drawn with: the label, or the id when it is empty.
  String get shownLabel => label.isEmpty ? id : label;

  /// This step with [label] and [shape] changed; the id stays.
  StepDraft copyWith({String? label, StepShape? shape}) =>
      StepDraft(id: id, label: label ?? this.label, shape: shape ?? this.shape);

  @override
  bool operator ==(Object other) =>
      other is StepDraft &&
      other.id == id &&
      other.shownLabel == shownLabel &&
      other.shape == shape;

  @override
  int get hashCode => Object.hash(id, shownLabel, shape);

  @override
  String toString() => 'StepDraft($id, $shape, $label)';
}

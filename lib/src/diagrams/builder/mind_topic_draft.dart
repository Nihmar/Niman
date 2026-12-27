/// A topic of the mind map the builder edits (#1585).
library;

import 'package:flutter/foundation.dart';

/// The outlines a topic is written with, and the brackets they are.
enum MindShape {
  /// No brackets: another Mermaid draws it with no box.
  plain('', ''),

  /// A rectangle, `[ ]`.
  box('[', ']'),

  /// A rectangle with rounded corners, `( )`.
  rounded('(', ')'),

  /// A circle, `(( ))`.
  circle('((', '))'),

  /// A hexagon, `{{ }}`.
  hexagon('{{', '}}'),

  /// A cloud, `) (`, which Niman draws as a rounded box.
  cloud(')', '('),

  /// A burst, `)) ((`, which Niman draws as a circle.
  bang('))', '((');

  new(this.open, this.close);

  /// What opens the label.
  final String open;

  /// What closes it.
  final String close;

  /// Whether Niman draws it as what it is: the others are kept where they
  /// are written, and not offered.
  bool get isDrawn => this != cloud && this != bang;
}

/// One topic: the [label] in it, how [depth] it hangs, and its [shape].
@immutable
final class MindTopicDraft {
  /// Creates a topic.
  const new({
    required this.id,
    required this.label,
    required this.depth,
    this.name = '',
    this.shape = MindShape.plain,
    this.kept = const [],
  });

  /// What the builder knows it by: never written, and no part of what the
  /// topic says.
  final String id;

  /// The text in it.
  final String label;

  /// How far it is from the root, which is at 0.
  final int depth;

  /// What is written before the brackets, which is not drawn.
  final String name;

  /// Its outline.
  final MindShape shape;

  /// The lines kept as written after it: an `::icon(…)`, a comment.
  final List<String> kept;

  /// This topic with what is given changed; the rest stays.
  MindTopicDraft copyWith({
    String? label,
    int? depth,
    MindShape? shape,
    List<String>? kept,
  }) => MindTopicDraft(
    id: id,
    label: label ?? this.label,
    depth: depth ?? this.depth,
    name: name,
    shape: shape ?? this.shape,
    kept: kept ?? this.kept,
  );

  @override
  bool operator ==(Object other) =>
      other is MindTopicDraft &&
      other.label == label &&
      other.depth == depth &&
      other.name == name &&
      other.shape == shape &&
      listEquals(other.kept, kept);

  @override
  int get hashCode =>
      Object.hash(label, depth, name, shape, Object.hashAll(kept));

  @override
  String toString() => 'MindTopicDraft($depth, $shape, $label)';
}

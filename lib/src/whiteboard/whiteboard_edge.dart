/// An arrow of a whiteboard, as JSON Canvas 1.0 has it (#1608).
library;

/// One arrow of a whiteboard.
final class WhiteboardEdge {
  /// An edge as the file says it is.
  const new({
    required this.id,
    required this.fromNode,
    required this.toNode,
    this.fromSide,
    this.fromEnd,
    this.toSide,
    this.toEnd,
    this.color,
    this.label,
    this.extra = const <String, Object?>{},
  });

  /// Its id, unique among the whiteboard's edges.
  final String id;

  /// The id of the node it starts at.
  final String fromNode;

  /// The id of the node it ends at.
  final String toNode;

  /// The side it leaves: `top`, `right`, `bottom` or `left`.
  final String? fromSide;

  /// The side it enters: `top`, `right`, `bottom` or `left`.
  final String? toSide;

  /// The end it leaves from: `none` or `arrow`.
  final String? fromEnd;

  /// The end it points to: `none` or `arrow`.
  final String? toEnd;

  /// Its colour: `1` to `6` or `#RRGGBB`.
  final String? color;

  /// The words written on it.
  final String? label;

  /// Fields JSON Canvas 1.0 does not name, kept as they were read.
  final Map<String, Object?> extra;

  /// The edge as JSON Canvas writes it, unknown fields included.
  Map<String, Object?> toJson() => {
    'id': id,
    'fromNode': fromNode,
    'fromSide': ?fromSide,
    'fromEnd': ?fromEnd,
    'toNode': toNode,
    'toSide': ?toSide,
    'toEnd': ?toEnd,
    if (color != null) 'color': color,
    if (label != null) 'label': label,
    ...extra,
  };
}

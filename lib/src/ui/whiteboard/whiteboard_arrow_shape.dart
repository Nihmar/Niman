/// The line of a whiteboard's arrow (#1610): from the middle of one card's
/// side to the middle of another's, curved, with its heads outside the cards.
library;

import 'dart:math' as math;
import 'dart:ui' show Offset, Path, Rect;

import 'package:niman/src/whiteboard/whiteboard_document.dart';

/// A side of a card, named as JSON Canvas names it.
enum WhiteboardSide {
  /// The top side.
  top(Offset(0, -1)),

  /// The right side.
  right(Offset(1, 0)),

  /// The bottom side.
  bottom(Offset(0, 1)),

  /// The left side.
  left(Offset(-1, 0));

  new(this.outward);

  /// The direction that leaves the card on this side.
  final Offset outward;

  /// The side [name] says, or null for none or an unknown one.
  static WhiteboardSide? named(String? name) {
    for (final side in values) {
      if (side.name == name) return side;
    }
    return null;
  }

  /// The middle of this side of [box].
  Offset middleOf(Rect box) => switch (this) {
    top => box.topCenter,
    right => box.centerRight,
    bottom => box.bottomCenter,
    left => box.centerLeft,
  };

  /// The side of [box] whose middle is nearest to [point].
  static WhiteboardSide nearest(Rect box, Offset point) => values.reduce(
    (a, b) =>
        (b.middleOf(box) - point).distanceSquared <
            (a.middleOf(box) - point).distanceSquared
        ? b
        : a,
  );
}

/// Where an arrow runs, in whiteboard units.
final class WhiteboardArrowShape {
  new _({
    required this.fromSide,
    required this.toSide,
    required this.fromHead,
    required this.toHead,
    required this._start,
    required this._startPull,
    required this._endPull,
    required this._end,
    required this.tips,
    required this.bounds,
    required this._labelled,
  });

  /// The line of [edge] between the boxes [from] and [to]. A side the file
  /// does not say is the one that makes the shortest line; JSON Canvas points
  /// an arrow at its end and not at its start unless told otherwise.
  factory between(WhiteboardEdge edge, Rect from, Rect to) {
    final (fromSide, toSide) = _sides(
      WhiteboardSide.named(edge.fromSide),
      WhiteboardSide.named(edge.toSide),
      from,
      to,
    );
    final fromHead = edge.fromEnd == 'arrow';
    final toHead = edge.toEnd != 'none';
    final a = fromSide.middleOf(from);
    final b = toSide.middleOf(to);
    // The line stops at the foot of the head, so its square end does not show
    // through the point.
    final start = a + fromSide.outward * (fromHead ? gap + headLength : 0);
    final end = b + toSide.outward * (toHead ? gap + headLength : 0);
    final pull = ((end - start).distance / 2).clamp(12.0, 160.0);
    final startPull = start + fromSide.outward * pull;
    final endPull = end + toSide.outward * pull;
    final tips = [
      if (fromHead) (at: a + fromSide.outward * gap, back: fromSide.outward),
      if (toHead) (at: b + toSide.outward * gap, back: toSide.outward),
    ];
    // A curve stays inside its control points. The label may be wider than
    // the line it sits on.
    var bounds = Rect.fromPoints(
      a,
      b,
    ).expandToInclude(Rect.fromPoints(startPull, endPull)).inflate(headLength);
    if ((edge.label ?? '').isNotEmpty) {
      bounds = Rect.fromLTRB(
        bounds.left - labelWidth / 2,
        bounds.top - 24,
        bounds.right + labelWidth / 2,
        bounds.bottom + 24,
      );
    }
    return WhiteboardArrowShape._(
      fromSide: fromSide,
      toSide: toSide,
      fromHead: fromHead,
      toHead: toHead,
      start: start,
      startPull: startPull,
      endPull: endPull,
      end: end,
      tips: tips,
      bounds: bounds,
      labelled: (edge.label ?? '').isNotEmpty,
    );
  }

  /// The room between a head's point and its card.
  static const double gap = 3;

  /// How long a head is.
  static const double headLength = 10;

  /// How wide a label runs before it wraps.
  static const double labelWidth = 200;

  /// The side it leaves.
  final WhiteboardSide fromSide;

  /// The side it enters.
  final WhiteboardSide toSide;

  /// Whether it has a head where it starts.
  final bool fromHead;

  /// Whether it has a head where it ends.
  final bool toHead;

  final Offset _start;
  final Offset _startPull;
  final Offset _endPull;
  final Offset _end;

  /// The point of each head, and the direction from it back along the line.
  final List<({Offset at, Offset back})> tips;

  final bool _labelled;

  /// The box it is drawn in, its label included.
  final Rect bounds;

  /// The line, without its heads.
  late final Path line = Path()
    ..moveTo(_start.dx, _start.dy)
    ..cubicTo(
      _startPull.dx,
      _startPull.dy,
      _endPull.dx,
      _endPull.dy,
      _end.dx,
      _end.dy,
    );

  /// Its heads, filled.
  late final Path heads = () {
    final path = Path();
    for (final tip in tips) {
      final foot = tip.at + tip.back * headLength;
      final across = Offset(-tip.back.dy, tip.back.dx) * (headLength * 0.45);
      path.addPolygon([tip.at, foot + across, foot - across], true);
    }
    return path;
  }();

  /// The middle of the line, where its label goes.
  Offset get middle => _pointAt(0.5);

  /// The box its line, its heads and its label take: closer than [bounds],
  /// which has room for the line's control points too.
  Rect get extent {
    var box = Rect.fromCircle(center: _start, radius: headLength);
    for (var i = 1; i <= _steps; i++) {
      box = box.expandToInclude(
        Rect.fromCircle(center: _pointAt(i / _steps), radius: headLength),
      );
    }
    if (!_labelled) return box;
    return box.expandToInclude(
      Rect.fromCenter(center: middle, width: labelWidth, height: 40),
    );
  }

  /// How far [point] is from the line.
  double distanceTo(Offset point) {
    var nearest = double.infinity;
    var from = _start;
    for (var i = 1; i <= _steps; i++) {
      final to = _pointAt(i / _steps);
      nearest = math.min(nearest, _toSegment(point, from, to));
      from = to;
    }
    for (final tip in tips) {
      nearest = math.min(nearest, (point - tip.at).distance);
    }
    return nearest;
  }

  static const int _steps = 24;

  Offset _pointAt(double t) {
    final u = 1 - t;
    return _start * (u * u * u) +
        _startPull * (3 * u * u * t) +
        _endPull * (3 * u * t * t) +
        _end * (t * t * t);
  }

  static double _toSegment(Offset point, Offset from, Offset to) {
    final along = to - from;
    final length = along.distanceSquared;
    if (length == 0) return (point - from).distance;
    final at =
        (((point - from).dx * along.dx + (point - from).dy * along.dy) / length)
            .clamp(0.0, 1.0);
    return (point - (from + along * at)).distance;
  }

  static (WhiteboardSide, WhiteboardSide) _sides(
    WhiteboardSide? from,
    WhiteboardSide? to,
    Rect fromBox,
    Rect toBox,
  ) {
    if (from != null && to != null) return (from, to);
    (WhiteboardSide, WhiteboardSide)? best;
    var shortest = double.infinity;
    for (final a in from == null ? WhiteboardSide.values : [from]) {
      for (final b in to == null ? WhiteboardSide.values : [to]) {
        final between = b.middleOf(toBox) - a.middleOf(fromBox);
        if (between.distanceSquared < shortest && between != Offset.zero) {
          shortest = between.distanceSquared;
          best = (a, b);
        }
      }
    }
    return best ?? (WhiteboardSide.right, WhiteboardSide.left);
  }
}

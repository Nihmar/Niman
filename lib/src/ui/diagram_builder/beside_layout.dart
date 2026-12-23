import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Places a small panel over or by a part of the preview (#1583), wholly
/// inside it.
final class BesideLayout extends SingleChildLayoutDelegate {
  /// The panel beside [anchor]: above it, [above] away, or below it,
  /// [below] away, where above has no room.
  const new({required this.anchor, required this.above, required this.below})
    : over = false;

  /// The panel over the middle of [anchor].
  const new over(this.anchor) : above = 0, below = 0, over = true;

  /// The part, in the preview's own coordinates.
  final Rect anchor;

  /// The room left between the panel and the part's top.
  final double above;

  /// The room left between the part's bottom and the panel.
  final double below;

  /// Whether the panel goes on the part itself.
  final bool over;

  static const double _edge = 4;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      BoxConstraints(
        maxWidth: math.max(0, constraints.maxWidth - 2 * _edge),
        maxHeight: math.max(0, constraints.maxHeight - 2 * _edge),
      );

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final top = over
        ? anchor.center.dy - childSize.height / 2
        : _beside(size.height, childSize.height);
    return Offset(
      _within(
        anchor.center.dx - childSize.width / 2,
        childSize.width,
        size.width,
      ),
      _within(top, childSize.height, size.height),
    );
  }

  double _beside(double room, double height) {
    final over = anchor.top - above - height;
    if (over >= _edge) return over;
    final under = anchor.bottom + below;
    if (under + height <= room - _edge) return under;
    // Room on neither side: where there is more of it.
    return anchor.top > room - anchor.bottom ? over : under;
  }

  double _within(double at, double length, double room) =>
      at.clamp(_edge, math.max(_edge, room - _edge - length));

  @override
  bool shouldRelayout(BesideLayout oldDelegate) =>
      oldDelegate.anchor != anchor ||
      oldDelegate.above != above ||
      oldDelegate.below != below ||
      oldDelegate.over != over;
}

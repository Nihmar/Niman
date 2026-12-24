/// Keeps a bar beside what is selected on a whiteboard (#1610), as the surface
/// moves under it: over the card, or under it when there is no room, and away
/// while a gesture is moving the card.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_preview.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_viewport.dart';

/// [child] beside [box].
final class WhiteboardBeside extends StatelessWidget {
  /// Puts [child] beside [box], in whiteboard units.
  const new({
    required this.box,
    required this.viewport,
    required this.preview,
    required this.child,
    super.key,
  });

  /// What it is about.
  final Rect box;

  /// Where the surface is looked at.
  final WhiteboardViewport viewport;

  /// The gesture under way.
  final WhiteboardPreview preview;

  /// The bar.
  final Widget child;

  @override
  Widget build(BuildContext context) => CustomSingleChildLayout(
    delegate: _Beside(box, viewport),
    child: ListenableBuilder(
      listenable: preview,
      builder: (context, child) =>
          Visibility.maintain(visible: !preview.busy, child: child!),
      child: child,
    ),
  );
}

final class _Beside extends SingleChildLayoutDelegate {
  new(this.box, this.viewport) : super(relayout: viewport);

  final Rect box;
  final WhiteboardViewport viewport;

  /// Clear of the points on the card's edge.
  static const double _gap = 18;
  static const double _edge = 8;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      constraints.loosen();

  @override
  Offset getPositionForChild(Size size, Size child) {
    final at = viewport.rectToScreen(box);
    final over = at.top - _gap - child.height;
    final under = at.bottom + _gap;
    // The bars at the foot keep their place.
    final lowest = size.height - child.height - 64;
    final y = over >= _edge
        ? over
        : under <= lowest
        ? under
        : _edge;
    double clamp(double value, double most) =>
        most <= _edge ? _edge : value.clamp(_edge, most);
    return Offset(
      clamp(at.center.dx - child.width / 2, size.width - child.width - _edge),
      clamp(y, lowest),
    );
  }

  @override
  bool shouldRelayout(_Beside old) =>
      old.box != box || old.viewport != viewport;
}

import 'dart:math' as math;
import 'dart:ui';

import 'package:niman/src/diagrams/builder/flowchart_draft.dart';

/// How far a handle's centre stands from the box's side.
const double handleGap = 28;

/// Half the target of a handle, and a little: how near an edge of the
/// preview its centre may be.
const double _handleRoom = 26;

/// Where the two handles of a step stand, given the step's [box] in a
/// preview of [viewport]: one on the side the chart runs towards, one on
/// the side across it.
///
/// Where the preview ends before it, a handle stands on the opposite side:
/// kept in sight on its own side it would cover the box, and take the taps
/// meant for that.
({Offset after, Offset beside}) handleCenters(
  Rect box,
  FlowchartDirection direction,
  Size viewport,
) {
  const down = Offset(0, 1);
  const right = Offset(1, 0);
  final (after, beside) = switch (direction) {
    FlowchartDirection.down => (down, right),
    FlowchartDirection.up => (-down, right),
    FlowchartDirection.right => (right, down),
    FlowchartDirection.left => (-right, down),
  };
  return (
    after: _center(box, after, viewport),
    beside: _center(box, beside, viewport),
  );
}

Offset _center(Rect box, Offset side, Size viewport) {
  Offset at(Offset side) =>
      box.center +
      Offset(
        side.dx * (box.width / 2 + handleGap),
        side.dy * (box.height / 2 + handleGap),
      );
  final room = (Offset.zero & viewport).deflate(_handleRoom - 1);
  for (final center in [at(side), at(-side)]) {
    if (room.contains(center)) return center;
  }
  final near = at(side);
  return Offset(
    near.dx.clamp(
      _handleRoom,
      math.max(_handleRoom, viewport.width - _handleRoom),
    ),
    near.dy.clamp(
      _handleRoom,
      math.max(_handleRoom, viewport.height - _handleRoom),
    ),
  );
}

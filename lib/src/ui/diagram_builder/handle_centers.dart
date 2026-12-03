import 'dart:ui';

import 'package:niman/src/diagrams/builder/flowchart_draft.dart';

/// Where the two handles of a step stand, given the step's [box] on screen:
/// one on the side the chart runs towards, one on the side across it.
({Offset after, Offset beside}) handleCenters(
  Rect box,
  FlowchartDirection direction, {
  double gap = 28,
}) => switch (direction) {
  FlowchartDirection.down => (
    after: box.bottomCenter.translate(0, gap),
    beside: box.centerRight.translate(gap, 0),
  ),
  FlowchartDirection.up => (
    after: box.topCenter.translate(0, -gap),
    beside: box.centerRight.translate(gap, 0),
  ),
  FlowchartDirection.right => (
    after: box.centerRight.translate(gap, 0),
    beside: box.bottomCenter.translate(0, gap),
  ),
  FlowchartDirection.left => (
    after: box.centerLeft.translate(-gap, 0),
    beside: box.bottomCenter.translate(0, gap),
  ),
};

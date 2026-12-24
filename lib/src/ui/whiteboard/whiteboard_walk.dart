/// The order the keyboard goes through a whiteboard in (#1610).
library;

import 'package:niman/src/ui/whiteboard/whiteboard_scene.dart';
import 'package:niman/src/whiteboard/whiteboard_document.dart';

/// Something the keyboard stops at: a card, a group or an arrow.
typedef WhiteboardStop = ({String id, bool arrow});

/// The stops of [scene] in reading order, top to bottom and then along the
/// line, each card followed by the arrows that leave it. A group comes before
/// what it holds, its corner being above theirs.
List<WhiteboardStop> whiteboardStops(
  WhiteboardScene scene, {
  bool arrows = true,
}) {
  final nodes = [...scene.nodes.values]..sort(_reading);
  final leaving = <String, List<WhiteboardArrow>>{};
  if (arrows) {
    for (final arrow in scene.arrows) {
      (leaving[arrow.from.id] ??= []).add(arrow);
    }
  }
  return [
    for (final node in nodes) ...[
      (id: node.id, arrow: false),
      for (final arrow in leaving[node.id] ?? const <WhiteboardArrow>[])
        (id: arrow.edge.id, arrow: true),
    ],
  ];
}

/// The stop after the one at [id], or before it when not [forward]; the first
/// one, or the last, when [id] is none of [stops]. Null past the end: the
/// keyboard goes on to the bars.
WhiteboardStop? stopAfter(
  List<WhiteboardStop> stops,
  String? id, {
  required bool forward,
}) {
  if (stops.isEmpty) return null;
  final at = id == null ? -1 : stops.indexWhere((stop) => stop.id == id);
  if (at < 0) return forward ? stops.first : stops.last;
  final next = forward ? at + 1 : at - 1;
  return next < 0 || next >= stops.length ? null : stops[next];
}

int _reading(WhiteboardNode a, WhiteboardNode b) {
  final byTop = a.y.compareTo(b.y);
  if (byTop != 0) return byTop;
  final byLeft = a.x.compareTo(b.x);
  if (byLeft != 0) return byLeft;
  // The same corner: the group first.
  return (b.isGroup ? 1 : 0).compareTo(a.isGroup ? 1 : 0);
}

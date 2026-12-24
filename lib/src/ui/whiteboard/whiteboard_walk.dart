/// The order the keyboard goes through a whiteboard in (#1610).
library;

import 'package:niman/src/ui/whiteboard/whiteboard_scene.dart';
import 'package:niman/src/whiteboard/whiteboard_document.dart';
import 'package:niman/src/whiteboard/whiteboard_outline.dart';

/// Something the keyboard stops at: a card, a group or an arrow.
typedef WhiteboardStop = ({String id, bool arrow});

/// The stops of [scene] in the order its List reads them: by rows, a group
/// followed by what it holds, each card by the arrows that leave it.
List<WhiteboardStop> whiteboardStops(
  WhiteboardScene scene, {
  bool arrows = true,
}) {
  final leaving = <String, List<WhiteboardArrow>>{};
  if (arrows) {
    for (final arrow in scene.arrows) {
      (leaving[arrow.from.id] ??= []).add(arrow);
    }
  }
  final stops = <WhiteboardStop>[];
  void visit(Iterable<WhiteboardNode> nodes) {
    for (final node in whiteboardReadingOrder(nodes)) {
      stops
        ..add((id: node.id, arrow: false))
        ..addAll([
          for (final arrow in leaving[node.id] ?? const <WhiteboardArrow>[])
            (id: arrow.edge.id, arrow: true),
        ]);
      if (node.isGroup) visit(scene.outline.childrenOf(node.id));
    }
  }

  visit(scene.outline.outside);
  return stops;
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

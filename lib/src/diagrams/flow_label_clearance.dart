/// Keeping an edge's label clear of what is drawn round it (#530).
///
/// A label sits halfway along its edge, and there it could cover what
/// another part put in the same place: a subgraph's title, crossed by an
/// edge into a composite state ("invia" over "Revisione"); a node; the cap
/// at another edge's end — a requirement's circled cross under «satisfies»;
/// another edge's label, two edges crossing at their middles; or a
/// subgraph's outline, where an edge into it crosses — a label is wholly
/// in a box or wholly out of it. Once the drawing is turned to its
/// direction, such a label slides along its own curve, the whole chain of
/// its pieces, to the nearest point where it covers none of them, the labels
/// placed in the order the edges were written. A label with nowhere free on
/// its curve stays at the middle.
library;

import 'package:flutter/painting.dart';
import 'package:niman/src/diagrams/diagram_layout.dart';

/// The points along a curve a label may move to, nearest the middle first.
const List<double> _stops = [0.4, 0.6, 0.33, 0.67, 0.25, 0.75, 0.18, 0.82];

/// How far round an edge's end its cap may reach: the longest, a crow's
/// foot and its ring, is 22 from the point.
const double _capReach = 22;

/// How many times a node, a title or an end's text weighs what a label does,
/// when a label has to cover something (#1482).
const double _hardWeight = 8;

/// Every other tenth of the curve, tried when the stops above found nothing
/// free (#1482).
const List<double> _scan = [
  0.05,
  0.1,
  0.15,
  0.2,
  0.3,
  0.35,
  0.45,
  0.55,
  0.65,
  0.7,
  0.8,
  0.85,
  0.9,
  0.95,
];

/// [edges] with their labels moved along them off every title and
/// outline in [subgraphs], every node in [nodes], every other edge's caps
/// and end texts, and every label placed before them, each label's
/// background [padding] wider than its box.
List<LaidOutEdge> placeEdgeLabels(
  List<LaidOutEdge> edges,
  List<LaidOutSubgraph> subgraphs,
  List<Rect> nodes, {
  required double padding,
}) {
  final fixed = <Rect>[
    for (final sub in subgraphs) sub.titleRect.inflate(2),
    ...nodes,
    for (final edge in edges) ...[?edge.startLabelBox, ?edge.endLabelBox],
  ];
  List<Rect> caps(LaidOutEdge edge) => [
    if (edge.edge.start.isMarked)
      Rect.fromCircle(center: edge.start, radius: _capReach),
    if (edge.edge.end.isMarked)
      Rect.fromCircle(center: edge.end, radius: _capReach),
  ];
  final hard = fixed.toSet();
  final placed = <Rect>[];
  final result = <LaidOutEdge>[];
  for (var i = 0; i < edges.length; i++) {
    final edge = edges[i];
    final box = edge.labelBox;
    if (box == null) {
      result.add(edge);
      continue;
    }
    final taken = [
      ...fixed,
      ...placed,
      for (var j = 0; j < edges.length; j++)
        if (j != i) ...caps(edges[j]),
    ];
    // What is checked is what is drawn: the label's background reaches
    // [padding] past its box.
    bool free(Rect r) {
      final drawn = r.inflate(padding);
      return !taken.any((t) => t.overlaps(drawn)) &&
          !subgraphs.any((sub) => _straddles(drawn, sub.rect));
    }

    // How much of what is in the way a place covers: nothing, where it is
    // free. A node or a title weighs more than a label or a cap, which a
    // label may share a corner with.
    double covered(Rect r) {
      final drawn = r.inflate(padding);
      var area = 0.0;
      double within(Rect t) {
        final both = t.intersect(drawn);
        return both.width > 0 && both.height > 0 ? both.width * both.height : 0;
      }

      for (final t in taken) {
        area += within(t) * (hard.contains(t) ? _hardWeight : 1);
      }
      for (final sub in subgraphs) {
        if (_straddles(drawn, sub.rect)) area += drawn.width * drawn.height;
      }
      return area;
    }

    var chosen = box;
    if (!free(box)) {
      // The first place along the curve that is free; failing all of them,
      // the one that covers least (#1482): a label on a crowded curve may
      // touch a neighbour, and is not kept at the middle to cover the most.
      var least = covered(box);
      var found = false;
      for (final t in [..._stops, ..._scan]) {
        final moved = Rect.fromCenter(
          center: edge.at(t),
          width: box.width,
          height: box.height,
        );
        if (free(moved)) {
          chosen = moved;
          found = true;
          break;
        }
        final area = covered(moved);
        if (area < least) {
          least = area;
          chosen = moved;
        }
      }
      // Nowhere on the curve: beside it, touching it, on either side.
      if (!found && least > 0) {
        for (final t in [0.5, ..._stops, ..._scan]) {
          for (final side in const [1.0, -1.0]) {
            final moved = _beside(edge, t, side, box, padding);
            if (free(moved)) {
              chosen = moved;
              found = true;
              break;
            }
            final area = covered(moved);
            if (area < least) {
              least = area;
              chosen = moved;
            }
          }
          if (found) break;
        }
      }
    }
    placed.add(chosen);
    result.add(chosen == box ? edge : edge.withLabelBox(chosen));
  }
  return result;
}

/// [box]'s size, put at the point [t] of [edge]'s curve and then moved off
/// it, to [side] (1 or -1) of it, just far enough not to cover it.
Rect _beside(
  LaidOutEdge edge,
  double t,
  double side,
  Rect box,
  double padding,
) {
  final here = edge.at(t);
  final tangent = edge.at(t + 0.01) - edge.at(t - 0.01);
  final length = tangent.distance;
  if (length == 0) {
    return Rect.fromCenter(center: here, width: box.width, height: box.height);
  }
  final normal = Offset(-tangent.dy, tangent.dx) / length * side;
  // Half the box's extent along the normal, and the room its background
  // reaches past it.
  final reach =
      normal.dx.abs() * box.width / 2 +
      normal.dy.abs() * box.height / 2 +
      padding +
      1;
  return Rect.fromCenter(
    center: here + normal * reach,
    width: box.width,
    height: box.height,
  );
}

/// Whether [label] lies across [box]'s outline: partly in, partly out.
bool _straddles(Rect label, Rect box) {
  if (!label.overlaps(box)) return false;
  final inside = box.inflate(0.01);
  return !(inside.contains(label.topLeft) &&
      inside.contains(label.bottomRight));
}

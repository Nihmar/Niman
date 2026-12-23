/// Where a laid-out diagram's parts sit, so a tap on the builder's drawing
/// can name the one it landed on (#1415), and a selected one be outlined,
/// typed over and joined (#1583).
library;

import 'dart:ui';

import 'package:niman/src/diagrams/builder/diagram_draft.dart';
import 'package:niman/src/diagrams/builder/draft_part.dart';
import 'package:niman/src/diagrams/builder/sequence_item_draft.dart';
import 'package:niman/src/diagrams/diagram_drawing.dart';
import 'package:niman/src/diagrams/diagram_layout.dart';
import 'package:niman/src/diagrams/flow_model.dart';
import 'package:niman/src/diagrams/pie_geometry.dart';
import 'package:niman/src/diagrams/sequence_geometry.dart';

/// One part of the drawing, in the drawing's own coordinates.
final class DraftTarget {
  /// [part] drawn at [rect], along [line] or over [area] where it is no box.
  const new({
    required this.part,
    required this.rect,
    this.line = const [],
    this.area = const [],
    this.drawn = true,
  });

  /// The part.
  final DraftPart part;

  /// Its box; for what is drawn along [line], its label's, or an empty one
  /// at the middle of the line where it has none.
  final Rect rect;

  /// The points an arrow or a message is drawn through, or empty.
  final List<Offset> line;

  /// The outline of a slice, or empty.
  final List<Offset> area;

  /// Whether there is something to see, and so to tap: a hidden arrow has
  /// a place and nothing in it.
  final bool drawn;

  /// The smallest box round all of it.
  Rect get bounds {
    var box = rect;
    for (final point in line.followedBy(area)) {
      box = box.expandToInclude(Rect.fromPoints(point, point));
    }
    return box;
  }

  bool _holds(Offset point) => area.isEmpty
      ? rect.contains(point)
      : (Path()..addPolygon(area, true)).contains(point);
}

/// How finely a curve's pieces are cut into straight lines.
const int _cutsPerPiece = 12;

/// The parts of [draft] as [drawing], its own, shows them: a flowchart's
/// steps and arrows; a sequence's participants (at the top and at the
/// foot), messages and notes; a pie's title and slices, by their legend and
/// on the pie.
///
/// The writer puts every row on a line of its own and in order, so the
/// drawing's rows are the draft's.
List<DraftTarget> draftTargets(DiagramDraft draft, DiagramDrawing drawing) =>
    switch (drawing) {
      FlowDrawing(:final layout) => [
        for (final (i, edge) in layout.edges.indexed) _arrow(i, edge),
        for (final laid in layout.nodes)
          DraftTarget(part: DraftBox(laid.node.id), rect: laid.rect),
      ],
      SequenceDrawing(:final layout) => _sequence(draft, layout),
      PieDrawing(:final layout) => _pie(draft, layout),
      _ => const [],
    };

DraftTarget _arrow(int index, LaidOutEdge edge) {
  final cuts = (edge.path.length - 1) ~/ 3 * _cutsPerPiece;
  return DraftTarget(
    part: DraftRow(index),
    rect: edge.labelBox ?? _at(edge.at(0.5)),
    line: [for (var i = 0; i <= cuts; i++) edge.at(i / cuts)],
    drawn: edge.edge.style != FlowEdgeStyle.invisible,
  );
}

List<DraftTarget> _sequence(DiagramDraft draft, SequenceLayout layout) {
  final messages = layout.messages.iterator;
  final notes = layout.notes.iterator;
  return [
    for (final laid in layout.participants) ...[
      DraftTarget(part: DraftBox(laid.participant.id), rect: laid.head),
      DraftTarget(part: DraftBox(laid.participant.id), rect: laid.foot),
    ],
    for (final (i, row) in draftRows(draft).indexed)
      if (row is MessageDraft && messages.moveNext())
        _message(i, messages.current)
      else if (row is NoteDraft && notes.moveNext())
        DraftTarget(part: DraftRow(i), rect: notes.current.rect),
  ];
}

DraftTarget _message(int index, LaidOutMessage laid) {
  final loop = laid.loop;
  final line = loop == null
      ? [Offset(laid.fromX, laid.y), Offset(laid.toX, laid.y)]
      : [loop.topLeft, loop.topRight, loop.bottomRight, loop.bottomLeft];
  return DraftTarget(
    part: DraftRow(index),
    rect: laid.text.isEmpty
        ? _at(loop?.centerRight ?? (line.first + line.last) / 2)
        : laid.textBox,
    line: line,
  );
}

List<DraftTarget> _pie(DiagramDraft draft, PieLayout layout) {
  // Past the palette's colours the last legend row is several slices
  // together, and none of them.
  final slices = draftRows(draft).length;
  final own = slices > layout.legend.length
      ? layout.legend.length - 1
      : layout.legend.length;
  return [
    if (layout.titleBox case final box?)
      DraftTarget(part: const DraftTitle(), rect: box),
    for (final (i, row) in layout.legend.take(own).indexed)
      DraftTarget(
        part: DraftRow(i),
        rect: row.swatch.expandToInclude(row.textBox),
      ),
    for (final slice in layout.slices)
      if (slice.colour < own)
        DraftTarget(
          part: DraftRow(slice.colour),
          rect: _around(slice.outline),
          area: slice.outline,
        ),
  ];
}

Rect _at(Offset point) => Rect.fromCenter(center: point, width: 0, height: 0);

Rect _around(List<Offset> points) => points
    .skip(1)
    .fold(_at(points.first), (box, p) => box.expandToInclude(_at(p)));

/// The part at [point], or null where there is none: the box drawn last
/// where two overlap, else the nearest line within [reach], which is wider
/// than the line so that it can be hit.
DraftPart? draftTargetAt(
  List<DraftTarget> targets,
  Offset point, {
  double reach = 0,
}) {
  for (final target in targets.reversed) {
    if (target.drawn && target._holds(point)) return target.part;
  }
  DraftPart? nearest;
  var least = reach;
  for (final target in targets) {
    if (!target.drawn || target.line.isEmpty) continue;
    final distance = _distance(target.line, point);
    if (distance > least) continue;
    least = distance;
    nearest = target.part;
  }
  return nearest;
}

/// The step or participant an arrow dragged to [point] reaches, or null: a
/// step's box, or a participant's whole column, its lifeline with its two
/// boxes.
String? draftBoxAt(List<DraftTarget> targets, Offset point) {
  final columns = <String, Rect>{};
  for (final target in targets) {
    if (target.part case DraftBox(:final id)) {
      columns[id] = columns[id]?.expandToInclude(target.rect) ?? target.rect;
    }
  }
  String? found;
  for (final MapEntry(key: id, value: box) in columns.entries) {
    if (box.contains(point)) found = id;
  }
  return found;
}

/// How far [point] is from the nearest point of [line].
double _distance(List<Offset> line, Offset point) {
  var least = double.infinity;
  for (var i = 0; i + 1 < line.length; i++) {
    final along = line[i + 1] - line[i];
    final from = point - line[i];
    final length = along.distanceSquared;
    final t = length == 0
        ? 0.0
        : ((from.dx * along.dx + from.dy * along.dy) / length).clamp(0.0, 1.0);
    final distance = (from - along * t).distance;
    if (distance < least) least = distance;
  }
  return least;
}

/// Where [part] is drawn — the top box for a participant, the legend for a
/// slice — or null.
DraftTarget? draftTargetOf(List<DraftTarget> targets, DraftPart part) {
  for (final target in targets) {
    if (target.part == part) return target;
  }
  return null;
}

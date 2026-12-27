/// Where a laid-out diagram's parts sit, so a tap on the builder's drawing
/// can name the one it landed on (#1415), and a selected one be outlined,
/// typed over and joined (#1583).
library;

import 'dart:ui';

import 'package:niman/src/diagrams/builder/diagram_draft.dart';
import 'package:niman/src/diagrams/builder/draft_part.dart';
import 'package:niman/src/diagrams/builder/flowchart_draft.dart';
import 'package:niman/src/diagrams/builder/gantt_draft.dart';
import 'package:niman/src/diagrams/builder/mindmap_draft.dart';
import 'package:niman/src/diagrams/builder/sectioned_draft.dart';
import 'package:niman/src/diagrams/builder/sequence_draft.dart';
import 'package:niman/src/diagrams/builder/sequence_item_draft.dart';
import 'package:niman/src/diagrams/builder/step_draft.dart';
import 'package:niman/src/diagrams/diagram_drawing.dart';
import 'package:niman/src/diagrams/diagram_layout.dart';
import 'package:niman/src/diagrams/flow_model.dart';
import 'package:niman/src/diagrams/gantt_geometry.dart';
import 'package:niman/src/diagrams/pie_geometry.dart';
import 'package:niman/src/diagrams/sequence_geometry.dart';
import 'package:niman/src/diagrams/state_parser.dart';
import 'package:niman/src/diagrams/timeline_geometry.dart';

/// One part of the drawing, in the drawing's own coordinates.
final class DraftTarget {
  /// [part] drawn at [rect], along [line] or over [area] where it is no box.
  const new({
    required this.part,
    required this.rect,
    this.line = const [],
    this.area = const [],
    this.drawn = true,
    this.isFrame = false,
    this.textRect,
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

  /// Whether it is drawn round others — a group, a box, a block — and so is
  /// tapped only where none of them is.
  final bool isFrame;

  /// Where a frame's text is written, or null where that is [rect].
  final Rect? textRect;

  /// What of it is brought into view and typed over: a frame's text, since
  /// a frame may be larger than the view.
  Rect get face => textRect ?? rect;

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
/// steps, groups and arrows; a sequence's participants (at the top and at
/// the foot) and the boxes round them, messages, notes and blocks; a pie's
/// title and slices, by their legend and on the pie; the title, sections and
/// rows of a Gantt chart and of a timeline.
///
/// The writer puts every row on a line of its own and in order, so the
/// drawing's rows are the draft's.
List<DraftTarget> draftTargets(DiagramDraft draft, DiagramDrawing drawing) =>
    switch (drawing) {
      FlowDrawing(:final layout) when draft is MindMapDraft => [
        // The lines between them are the outline's, and no part of their own.
        for (final (i, laid) in layout.nodes.indexed)
          if (i < draft.topics.length)
            DraftTarget(part: DraftBox(draft.topics[i].id), rect: laid.rect),
      ],
      FlowDrawing(:final layout)
          when draft is FlowchartDraft && draft.isState =>
        _states(draft, layout),
      FlowDrawing(:final layout) => [
        for (final laid in layout.subgraphs)
          DraftTarget(
            part: DraftBox(laid.subgraph.id),
            rect: laid.rect,
            textRect: laid.titleRect,
            isFrame: true,
          ),
        for (final (i, edge) in layout.edges.indexed) _arrow(i, edge),
        for (final laid in layout.nodes)
          DraftTarget(part: DraftBox(laid.node.id), rect: laid.rect),
      ],
      SequenceDrawing(:final layout) => _sequence(draft, layout),
      PieDrawing(:final layout) => _pie(draft, layout),
      GanttDrawing(:final layout) when draft is GanttDraft => _gantt(
        draft,
        layout,
      ),
      TimelineDrawing(:final layout) when draft is SectionedDraft => _timeline(
        draft,
        layout,
      ),
      _ => const [],
    };

/// A state diagram's: the engine names a start, an end and a note its own
/// way, and draws a tie from each note, which is no arrow.
List<DraftTarget> _states(FlowchartDraft draft, DiagramLayout layout) {
  final notes = [
    for (final step in draft.steps)
      if (step.shape == StepShape.note) step.id,
  ];
  final ids = {
    for (final step in draft.steps)
      if (step.shape == StepShape.start)
        stateStartId(step.group ?? ''): step.id
      else if (step.shape == StepShape.end)
        stateEndId(step.group ?? ''): step.id,
    for (final (i, id) in notes.indexed) 'note-$i': id,
  };
  return [
    for (final laid in layout.subgraphs)
      DraftTarget(
        part: DraftBox(laid.subgraph.id),
        rect: laid.rect,
        textRect: laid.titleRect,
        isFrame: true,
      ),
    for (final (i, edge) in layout.edges.indexed)
      if (i < draft.arrows.length) _arrow(i, edge),
    for (final laid in layout.nodes)
      DraftTarget(
        part: DraftBox(ids[laid.node.id] ?? laid.node.id),
        rect: laid.rect,
      ),
  ];
}

List<DraftTarget> _gantt(GanttDraft draft, GanttLayout layout) => [
  if (layout.titleBox case final box?)
    DraftTarget(part: const DraftTitle(), rect: box),
  // What is before the first section has a band with no name.
  for (final (row, band) in _paired(
    _named(draft),
    layout.bands.skip(_startsLoose(draft) ? 1 : 0),
  ))
    DraftTarget(part: DraftBox(row.key), rect: band.nameBox),
  for (final (task, bar) in _paired(draft.tasks, layout.bars))
    DraftTarget(
      part: DraftBox(task.key),
      rect: bar.rect.expandToInclude(bar.labelBox),
    ),
];

List<DraftTarget> _timeline(SectionedDraft draft, TimelineLayout layout) => [
  if (layout.titleBox case final box?)
    DraftTarget(part: const DraftTitle(), rect: box),
  for (final (row, box) in _paired(_named(draft), layout.sections))
    DraftTarget(part: DraftBox(row.key), rect: box.rect),
  for (final (row, box) in _paired(
    draft.rows.where((row) => (row.rank ?? 0) > 0),
    layout.boxes,
  ))
    DraftTarget(part: DraftBox(row.key), rect: box.rect),
];

/// Whether a row to draw stands before the first section.
bool _startsLoose(SectionedDraft draft) =>
    draft.rows.where((row) => row.rank != null).firstOrNull?.rank != 0;

/// The sections drawn: those with something in them.
Iterable<SectionedRow> _named(SectionedDraft draft) => [
  for (final (i, row) in draft.rows.indexed)
    if (row.rank == 0 &&
        draft.rows
                .skip(i + 1)
                .where((row) => row.rank != null)
                .firstOrNull
                ?.rank ==
            1)
      row,
];

Iterable<(A, B)> _paired<A, B>(Iterable<A> rows, Iterable<B> drawn) sync* {
  final a = rows.iterator;
  final b = drawn.iterator;
  while (a.moveNext() && b.moveNext()) {
    yield (a.current, b.current);
  }
}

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
  // A block starts under the one written before it: by their tops they are
  // in the order of their rows.
  final frames = ([
    ...layout.frames,
  ]..sort((a, b) => a.rect.top.compareTo(b.rect.top))).iterator;
  final shades = ([
    ...layout.shades,
  ]..sort((a, b) => a.rect.top.compareTo(b.rect.top))).iterator;
  // The frames open where the rows have got to, with their sections to come.
  final open = <_Sections>[];
  final boxes = <String>{
    if (draft is SequenceDraft)
      for (final p in draft.participants) ?p.box,
  }.toList();
  return [
    for (final (i, laid) in layout.boxes.indexed)
      if (i < boxes.length)
        DraftTarget(
          part: DraftBox(boxes[i]),
          rect: laid.rect,
          textRect: laid.titleBox,
          isFrame: true,
        ),
    for (final laid in layout.participants) ...[
      DraftTarget(part: DraftBox(laid.participant.id), rect: laid.head),
      DraftTarget(part: DraftBox(laid.participant.id), rect: laid.foot),
    ],
    for (final (i, row) in draftRows(draft).indexed)
      ...switch (row) {
        MessageDraft() when messages.moveNext() => [
          _message(i, messages.current),
        ],
        NoteDraft() when notes.moveNext() => [
          DraftTarget(part: DraftRow(i), rect: notes.current.rect),
        ],
        BlockDraft(kind: BlockKind.rect) when shades.moveNext() => [
          _shade(i, shades.current, open),
        ],
        BlockDraft() when frames.moveNext() => [
          _block(i, frames.current, open),
        ],
        SectionDraft() when open.isNotEmpty && open.last.moveNext() => [
          open.last.current(i),
        ],
        BlockEndDraft() when open.isNotEmpty => _closed(open),
        _ => const [],
      },
  ];
}

typedef _Sections = Iterator<DraftTarget Function(int index)>;

DraftTarget _shade(int index, LaidOutShade laid, List<_Sections> open) {
  open.add(const <DraftTarget Function(int)>[].iterator);
  return DraftTarget(part: DraftRow(index), rect: laid.rect, isFrame: true);
}

DraftTarget _block(int index, LaidOutFrame laid, List<_Sections> open) {
  final rect = laid.rect;
  open.add(
    [
      for (final (:y, label: _) in laid.separators)
        (int index) => DraftTarget(
          part: DraftRow(index),
          rect: Rect.fromLTWH(rect.left, y, rect.width, laid.tab.height),
          line: [Offset(rect.left, y), Offset(rect.right, y)],
        ),
    ].iterator,
  );
  return DraftTarget(
    part: DraftRow(index),
    rect: rect,
    textRect: Rect.fromLTRB(
      laid.tab.right,
      rect.top,
      rect.right,
      laid.tab.bottom,
    ),
    isFrame: true,
  );
}

List<DraftTarget> _closed(List<_Sections> open) {
  open.removeLast();
  return const [];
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
/// than the line so that it can be hit, else the smallest frame round it.
DraftPart? draftTargetAt(
  List<DraftTarget> targets,
  Offset point, {
  double reach = 0,
}) {
  for (final target in targets.reversed) {
    if (target.isFrame || !target.drawn) continue;
    if (target._holds(point)) return target.part;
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
  return nearest ?? _frameAt(targets, point)?.part;
}

DraftTarget? _frameAt(Iterable<DraftTarget> targets, Offset point) {
  DraftTarget? smallest;
  for (final target in targets) {
    if (!target.isFrame || !target._holds(point)) continue;
    if (smallest != null && _area(smallest.rect) <= _area(target.rect)) {
      continue;
    }
    smallest = target;
  }
  return smallest;
}

double _area(Rect rect) => rect.width * rect.height;

/// The id an arrow dragged to [point] reaches among those [offers] takes, or
/// null: a step's box, or a participant's whole column, its lifeline with
/// its two boxes; else the smallest group round the point.
String? draftBoxAt(
  List<DraftTarget> targets,
  Offset point, {
  required bool Function(String id) offers,
}) {
  final columns = <String, Rect>{};
  final frames = <DraftTarget>[];
  for (final target in targets) {
    if (target.part case DraftBox(:final id) when offers(id)) {
      if (target.isFrame) {
        frames.add(target);
      } else {
        columns[id] = columns[id]?.expandToInclude(target.rect) ?? target.rect;
      }
    }
  }
  String? found;
  for (final MapEntry(key: id, value: box) in columns.entries) {
    if (box.contains(point)) found = id;
  }
  if (found != null) return found;
  return switch (_frameAt(frames, point)?.part) {
    DraftBox(:final id) => id,
    _ => null,
  };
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

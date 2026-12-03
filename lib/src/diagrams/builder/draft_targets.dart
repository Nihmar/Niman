/// Where a laid-out diagram's steps and participants sit, so a tap on the
/// builder's preview can name the one it landed on (#1415).
library;

import 'dart:ui';

import 'package:niman/src/diagrams/diagram_drawing.dart';

/// One box of the drawing a tap can select, by the id its draft gives it.
final class DraftTarget {
  /// A box at [rect] for the step or participant [id].
  const new({required this.id, required this.rect});

  /// The id of the step or participant.
  final String id;

  /// Where it sits, in the drawing's own coordinates.
  final Rect rect;
}

/// The boxes of [drawing] a tap can select: a flowchart's steps, a
/// sequence's participants (at the top and at the foot). A pie has none.
List<DraftTarget> draftTargets(DiagramDrawing drawing) => switch (drawing) {
  FlowDrawing(:final layout) => [
    for (final laid in layout.nodes)
      DraftTarget(id: laid.node.id, rect: laid.rect),
  ],
  SequenceDrawing(:final layout) => [
    for (final laid in layout.participants) ...[
      DraftTarget(id: laid.participant.id, rect: laid.head),
      DraftTarget(id: laid.participant.id, rect: laid.foot),
    ],
  ],
  _ => const [],
};

/// The id of the box at [point], the one drawn last where two overlap, or
/// null where there is none.
String? draftTargetAt(List<DraftTarget> targets, Offset point) {
  for (var i = targets.length - 1; i >= 0; i--) {
    if (targets[i].rect.contains(point)) return targets[i].id;
  }
  return null;
}

/// The rectangle of the box for [id] — the top one for a participant — or
/// null.
Rect? draftTargetRect(List<DraftTarget> targets, String id) {
  for (final target in targets) {
    if (target.id == id) return target.rect;
  }
  return null;
}

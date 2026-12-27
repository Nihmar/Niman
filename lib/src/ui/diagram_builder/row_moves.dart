/// Moving a row one place from its menu (#1584), for who does not drag.
library;

import 'package:flutter/foundation.dart';
import 'package:niman/src/diagrams/builder/draft_part.dart';
import 'package:niman/src/diagrams/builder/flowchart_draft.dart';
import 'package:niman/src/diagrams/builder/pie_draft.dart';
import 'package:niman/src/diagrams/builder/rows_draft.dart';
import 'package:niman/src/diagrams/builder/sequence_draft.dart';
import 'package:niman/src/diagrams/builder/sequence_rows.dart';
import 'package:niman/src/ui/diagram_builder/builder_controller.dart';

/// What moves a row up and down, null where it cannot go.
typedef RowMoves = ({VoidCallback? up, VoidCallback? down});

/// The moves of [part], the row at [index] of its list, as dragging it past
/// its neighbour would.
RowMoves rowMoves(
  DiagramBuilderController controller,
  DraftPart part,
  int index,
) {
  final draft = controller.draft;
  if (draft is RowsDraft) {
    VoidCallback? step({required bool after}) {
      final next = draft.stepRow(index, after: after);
      if (next == draft) return null;
      return () => controller
        ..select(part)
        ..update(next, reveal: true);
    }

    return (up: step(after: false), down: step(after: true));
  }
  final (count, moved) = switch (draft) {
    FlowchartDraft() when part is DraftBox => (
      draft.steps.length,
      draft.moveStep,
    ),
    FlowchartDraft() => (draft.arrows.length, draft.moveArrow),
    SequenceDraft() => (draft.items.length, draft.moveItem),
    PieDraft() => (draft.slices.length, draft.moveSlice),
    _ => throw ArgumentError.value(draft),
  };
  VoidCallback? to(int other) {
    if (other < 0 || other >= count) return null;
    final next = moved(index, other);
    if (next == draft) return null;
    return () => controller
      ..select(part)
      ..update(next, reveal: true);
  }

  return (up: to(index - 1), down: to(index + 1));
}

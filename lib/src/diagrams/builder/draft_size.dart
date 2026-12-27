/// How big a draft the builder opens (#1415).
library;

import 'package:niman/src/diagrams/builder/diagram_draft.dart';
import 'package:niman/src/diagrams/builder/flowchart_draft.dart';
import 'package:niman/src/diagrams/builder/pie_draft.dart';
import 'package:niman/src/diagrams/builder/rows_draft.dart';
import 'package:niman/src/diagrams/builder/sequence_draft.dart';

/// The most rows (slices, steps and arrows, participants and items, topics,
/// tasks, events) a block
/// may have for the builder to open it.
///
/// Not a limit of speed: a diagram of a thousand steps lays out in tens of
/// milliseconds. It is a limit of use: fitted into a preview it cannot be
/// read, and a list of hundreds of rows is a poor way to find one among
/// them. The text is the better tool there, and the builder says so rather
/// than open a form nobody can work in.
const int maxEditableRows = 300;

/// How many rows [draft]'s form has.
int draftRowCount(DiagramDraft draft) => switch (draft) {
  PieDraft() => draft.slices.length,
  FlowchartDraft() =>
    draft.steps.length + draft.arrows.length + draft.groups.length,
  SequenceDraft() => draft.participants.length + draft.items.length,
  RowsDraft() => draft.rows.length,
  _ => 0,
};

/// Whether [draft] has more rows than the builder opens.
bool isTooLargeToEdit(DiagramDraft draft) =>
    draftRowCount(draft) > maxEditableRows;

/// The parts of a draft a person selects, names and edits (#1583): the same
/// in the forms and on the drawing.
library;

import 'package:flutter/foundation.dart';
import 'package:niman/src/diagrams/builder/diagram_draft.dart';
import 'package:niman/src/diagrams/builder/flowchart_draft.dart';
import 'package:niman/src/diagrams/builder/pie_draft.dart';
import 'package:niman/src/diagrams/builder/rows_draft.dart';
import 'package:niman/src/diagrams/builder/sequence_draft.dart';

/// One part of a draft: a [DraftBox], a [DraftRow] or the [DraftTitle].
@immutable
sealed class DraftPart {
  const new();
}

/// What has an id of its own: a flowchart's step or group, a sequence's
/// participant or the box round some, a mind map's topic.
final class DraftBox extends DraftPart {
  /// The part named [id].
  const new(this.id);

  /// Its id.
  final String id;

  @override
  bool operator ==(Object other) => other is DraftBox && other.id == id;

  @override
  int get hashCode => Object.hash(DraftBox, id);

  @override
  String toString() => 'DraftBox($id)';
}

/// What is known by its place in a list ([draftRows]): a flowchart's arrow,
/// a sequence's row, a pie's slice, a Gantt chart's or a timeline's row.
final class DraftRow extends DraftPart {
  /// The row at [index].
  const new(this.index);

  /// Where it stands in its list.
  final int index;

  @override
  bool operator ==(Object other) => other is DraftRow && other.index == index;

  @override
  int get hashCode => Object.hash(DraftRow, index);

  @override
  String toString() => 'DraftRow($index)';
}

/// The title of a pie, a Gantt chart or a timeline.
final class DraftTitle extends DraftPart {
  /// The title.
  const new();

  @override
  bool operator ==(Object other) => other is DraftTitle;

  @override
  int get hashCode => (DraftTitle).hashCode;

  @override
  String toString() => 'DraftTitle()';
}

/// The parts of [draft] that are a list: a flowchart's arrows, a
/// sequence's rows, a pie's slices, the rows of a [RowsDraft]. A [DraftRow]
/// counts them.
List<Object> draftRows(DiagramDraft draft) => switch (draft) {
  FlowchartDraft(:final arrows) => arrows,
  SequenceDraft(:final items) => items,
  PieDraft(:final slices) => slices,
  RowsDraft(:final rows) => rows,
  _ => const [],
};

/// Whether [draft] has [part].
bool draftHasPart(DiagramDraft draft, DraftPart part) => switch (part) {
  _ when draft is RowsDraft =>
    draft.rowOf(part) != null || (part is DraftTitle && draft.hasTitle),
  DraftBox(:final id) => switch (draft) {
    FlowchartDraft() => draft.step(id) != null || draft.group(id) != null,
    SequenceDraft() => draft.participant(id) != null || draft.box(id) != null,
    _ => false,
  },
  DraftRow(:final index) => index >= 0 && index < draftRows(draft).length,
  DraftTitle() => draft is PieDraft,
};

/// [part] of [before] as it stands in [after], or null when the edit took
/// it away.
///
/// A row has only its place, and an edit moves places: the rows an edit
/// leaves alone are the same objects in both drafts, so a row is followed
/// by identity, and one that is nowhere was edited where it stands.
DraftPart? followPart(DraftPart part, DiagramDraft before, DiagramDraft after) {
  if (part is DraftRow) {
    final places = followRows(draftRows(before), draftRows(after));
    final to = places.indexOf(part.index);
    return to < 0 ? null : DraftRow(to);
  }
  return draftHasPart(after, part) ? part : null;
}

/// For each row of [after], its place in [before], or -1 for a new one.
///
/// A row both lists hold is found by identity. What is left of the two is
/// what the edit replaced, and is paired place by place where both lists
/// have an unpaired row there and the edit neither added nor removed any.
List<int> followRows(List<Object> before, List<Object> after) {
  final waiting = Map<Object, List<int>>.identity();
  for (var i = 0; i < before.length; i++) {
    waiting.putIfAbsent(before[i], () => []).add(i);
  }
  final places = List.filled(after.length, -1);
  final taken = <int>{};
  // The rows that did not move first, so that of two the same object each
  // keeps its own place.
  for (var i = 0; i < after.length && i < before.length; i++) {
    if (!identical(before[i], after[i])) continue;
    places[i] = i;
    taken.add(i);
  }
  for (var i = 0; i < after.length; i++) {
    if (places[i] >= 0) continue;
    for (final from in waiting[after[i]] ?? const <int>[]) {
      if (!taken.add(from)) continue;
      places[i] = from;
      break;
    }
  }
  if (before.length == after.length) {
    for (var i = 0; i < after.length; i++) {
      if (places[i] < 0 && taken.add(i)) places[i] = i;
    }
  }
  return places;
}

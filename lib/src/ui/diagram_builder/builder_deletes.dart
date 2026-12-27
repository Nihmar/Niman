/// Deleting a part of a draft (#1583), the same from a form's row and from
/// the bar over the drawing: what takes others with it asks first.
library;

import 'package:flutter/widgets.dart';
import 'package:niman/src/diagrams/builder/diagram_draft.dart';
import 'package:niman/src/diagrams/builder/draft_part.dart';
import 'package:niman/src/diagrams/builder/flowchart_draft.dart';
import 'package:niman/src/diagrams/builder/flowchart_groups.dart';
import 'package:niman/src/diagrams/builder/mindmap_draft.dart';
import 'package:niman/src/diagrams/builder/pie_draft.dart';
import 'package:niman/src/diagrams/builder/rows_draft.dart';
import 'package:niman/src/diagrams/builder/sequence_boxes.dart';
import 'package:niman/src/diagrams/builder/sequence_draft.dart';
import 'package:niman/src/diagrams/builder/sequence_rows.dart';
import 'package:niman/src/diagrams/builder/timeline_draft.dart';
import 'package:niman/src/ui/diagram_builder/builder_controller.dart';
import 'package:niman/src/ui/diagram_builder/confirm_builder_dialog.dart';
import 'package:niman/src/ui/strings.dart';

/// Deletes [part] from [controller]'s draft: a step or a group with arrows,
/// a participant with messages, a topic with others under it, or a period
/// with events, once the person said yes.
Future<void> deletePart(
  BuildContext context,
  DiagramBuilderController controller,
  DraftPart part,
) async {
  final draft = controller.draft;
  if (!draftHasPart(draft, part)) return;
  final next = switch ((draft, part)) {
    (final FlowchartDraft chart, DraftBox(:final id)) =>
      chart.step(id) == null ? chart.removeGroup(id) : chart.removeStep(id),
    (final FlowchartDraft chart, DraftRow(:final index)) => chart.removeArrow(
      index,
    ),
    (final SequenceDraft sequence, DraftBox(:final id)) =>
      sequence.participant(id) == null
          ? sequence.removeBox(id)
          : sequence.removeParticipant(id),
    (final SequenceDraft sequence, DraftRow(:final index)) =>
      sequence.removeItem(index),
    (final PieDraft pie, DraftRow(:final index)) => pie.removeSlice(index),
    (final PieDraft pie, DraftTitle()) => pie.withTitle(null),
    (final RowsDraft rows, _) => switch (rows.rowOf(part)) {
      final row? => rows.removeRow(row),
      null => rows.withTitle(''),
    },
    _ => null,
  };
  if (next == null) return;
  if (part is DraftBox && !await _agreed(context, draft, next, part.id)) {
    return;
  }
  if (identical(controller.draft, draft)) controller.update(next);
}

/// Whether what goes from [draft] to [next] with the part [id] may go: asked
/// only when something does.
Future<bool> _agreed(
  BuildContext context,
  DiagramDraft draft,
  DiagramDraft next,
  String id,
) {
  final (lost, title, body, confirm) = switch ((draft, next)) {
    (final FlowchartDraft before, final FlowchartDraft after)
        when before.step(id) == null =>
      (
        before.arrows.length - after.arrows.length,
        AppStrings.diagramBuilderRemoveGroupTitle,
        AppStrings.diagramBuilderRemoveGroupBody,
        AppStrings.diagramBuilderRemove,
      ),
    // A start and an end are nothing without their arrows.
    (final FlowchartDraft before, FlowchartDraft())
        when !before.isStep(before.step(id)!) =>
      (0, '', (int _) => '', ''),
    (final FlowchartDraft before, final FlowchartDraft after) => (
      before.arrows.length - after.arrows.length,
      before.isState
          ? AppStrings.diagramBuilderDeleteStateTitle
          : AppStrings.diagramBuilderDeleteStepTitle,
      AppStrings.diagramBuilderDeleteStepBody,
      AppStrings.actionDelete,
    ),
    (final SequenceDraft before, final SequenceDraft after) => (
      before.items.length - after.items.length,
      AppStrings.diagramBuilderRemoveParticipantTitle,
      AppStrings.diagramBuilderRemoveParticipantBody,
      AppStrings.diagramBuilderRemove,
    ),
    (final MindMapDraft before, final MindMapDraft after) => (
      // The topic itself is what was asked for.
      before.topics.length - after.topics.length - 1,
      AppStrings.diagramBuilderDeleteTopicTitle,
      AppStrings.diagramBuilderDeleteTopicBody,
      AppStrings.actionDelete,
    ),
    (final TimelineDraft before, final TimelineDraft after) => (
      before.rows.length - after.rows.length - 1,
      AppStrings.diagramBuilderDeletePeriodTitle,
      AppStrings.diagramBuilderDeletePeriodBody,
      AppStrings.actionDelete,
    ),
    _ => (0, '', (int _) => '', ''),
  };
  if (lost <= 0) return Future.value(true);
  return confirmBuilderDialog(
    context,
    title: title,
    body: body(lost),
    confirm: confirm,
  );
}

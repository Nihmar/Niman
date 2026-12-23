/// Deleting a part of a draft (#1583), the same from a form's row and from
/// the bar over the drawing: what takes others with it asks first.
library;

import 'package:flutter/widgets.dart';
import 'package:niman/src/diagrams/builder/diagram_draft.dart';
import 'package:niman/src/diagrams/builder/draft_part.dart';
import 'package:niman/src/diagrams/builder/flowchart_draft.dart';
import 'package:niman/src/diagrams/builder/pie_draft.dart';
import 'package:niman/src/diagrams/builder/sequence_draft.dart';
import 'package:niman/src/ui/diagram_builder/builder_controller.dart';
import 'package:niman/src/ui/diagram_builder/confirm_builder_dialog.dart';
import 'package:niman/src/ui/strings.dart';

/// Deletes [part] from [controller]'s draft: a step with arrows, or a
/// participant with messages, once the person said yes.
Future<void> deletePart(
  BuildContext context,
  DiagramBuilderController controller,
  DraftPart part,
) async {
  if (!draftHasPart(controller.draft, part)) return;
  if (part is DraftBox && !await _agreed(context, controller.draft, part.id)) {
    return;
  }
  final next = switch ((controller.draft, part)) {
    (final FlowchartDraft chart, DraftBox(:final id)) => chart.removeStep(id),
    (final FlowchartDraft chart, DraftRow(:final index)) => chart.removeArrow(
      index,
    ),
    (final SequenceDraft sequence, DraftBox(:final id)) =>
      sequence.removeParticipant(id),
    (final SequenceDraft sequence, DraftRow(:final index)) =>
      sequence.removeItem(index),
    (final PieDraft pie, DraftRow(:final index)) => pie.removeSlice(index),
    (final PieDraft pie, DraftTitle()) => pie.withTitle(null),
    _ => null,
  };
  if (next != null) controller.update(next);
}

/// Whether what goes with step or participant [id] may go: asked only when
/// something does.
Future<bool> _agreed(BuildContext context, DiagramDraft draft, String id) {
  final (touching, title, body, confirm) = switch (draft) {
    FlowchartDraft(:final arrows) => (
      arrows.where((a) => a.from == id || a.to == id).length,
      AppStrings.diagramBuilderDeleteStepTitle,
      AppStrings.diagramBuilderDeleteStepBody,
      AppStrings.actionDelete,
    ),
    SequenceDraft(:final items) => (
      items.where((item) => item.participantIds.contains(id)).length,
      AppStrings.diagramBuilderRemoveParticipantTitle,
      AppStrings.diagramBuilderRemoveParticipantBody,
      AppStrings.diagramBuilderRemove,
    ),
    _ => (0, '', (int _) => '', ''),
  };
  if (touching == 0) return Future.value(true);
  return confirmBuilderDialog(
    context,
    title: title,
    body: body(touching),
    confirm: confirm,
  );
}

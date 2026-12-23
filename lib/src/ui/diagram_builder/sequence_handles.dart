import 'package:niman/src/diagrams/builder/draft_part.dart';
import 'package:niman/src/diagrams/builder/flowchart_draft.dart';
import 'package:niman/src/diagrams/builder/sequence_boxes.dart';
import 'package:niman/src/diagrams/builder/sequence_draft.dart';
import 'package:niman/src/diagrams/builder/sequence_item_draft.dart';
import 'package:niman/src/ui/diagram_builder/builder_controller.dart';
import 'package:niman/src/ui/diagram_builder/preview_handles.dart';
import 'package:niman/src/ui/strings.dart';

/// The **+** handle of a sequence's selected participant (#1583): dragged to
/// another it adds a message to it, and a tap adds a participant with a
/// message to it, as a flowchart's does a step with an arrow.
///
/// It stands under the participant's box, on the lifeline messages leave.
PreviewHandles sequenceHandles(DiagramBuilderController controller) {
  SequenceDraft sequence() => controller.draft as SequenceDraft;
  return PreviewHandles(
    direction: FlowchartDirection.down,
    afterLabel: AppStrings.diagramBuilderAddParticipantAfter,
    onAfter: (from) {
      final before = sequence();
      final next = before.addParticipantAfter(from);
      final at = before.participants.indexWhere((p) => p.id == from) + 1;
      controller.update(
        next,
        select: DraftBox(next.participants[at].id),
        reveal: true,
      );
    },
    onConnect: (from, to) {
      final next = sequence().addItem(MessageDraft(from: from, to: to));
      controller.update(
        next,
        select: DraftRow(next.items.length - 1),
        reveal: true,
      );
    },
    carries: (id) => sequence().participant(id) != null,
    canConnect: (_, to) => sequence().participant(to) != null,
  );
}

import 'package:niman/src/diagrams/builder/arrow_draft.dart';
import 'package:niman/src/diagrams/builder/draft_part.dart';
import 'package:niman/src/diagrams/builder/flowchart_draft.dart';
import 'package:niman/src/ui/diagram_builder/builder_controller.dart';
import 'package:niman/src/ui/diagram_builder/preview_handles.dart';
import 'package:niman/src/ui/strings.dart';

/// The **+** handles of a flowchart's selected step (#1415).
///
/// *After* adds a step joined from the selected one. Mermaid places by
/// rank, so the one *beside* is joined from the step that leads to the
/// selected one: a sibling in the same rank, where there is such a step.
PreviewHandles flowchartHandles(DiagramBuilderController controller) {
  FlowchartDraft chart() => controller.draft as FlowchartDraft;

  String? leadsTo(String id) {
    for (final arrow in chart().arrows) {
      if (arrow.to == id && arrow.from != id) return arrow.from;
    }
    return null;
  }

  void addAfter(String from) {
    final next = chart().addStepAfter(from);
    controller.update(next, select: DraftBox(next.steps.last.id), reveal: true);
  }

  return PreviewHandles(
    direction: chart().direction,
    afterLabel: AppStrings.diagramBuilderAddAfter,
    onAfter: addAfter,
    onConnect: (from, to) {
      final next = chart().addArrow(ArrowDraft(from: from, to: to));
      controller.update(
        next,
        select: DraftRow(next.arrows.length - 1),
        reveal: true,
      );
    },
    onBeside: (id) {
      final from = leadsTo(id);
      if (from != null) addAfter(from);
    },
    canBeside: (id) => leadsTo(id) != null,
  );
}

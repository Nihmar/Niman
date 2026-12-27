import 'package:niman/src/diagrams/builder/diagram_draft.dart';
import 'package:niman/src/diagrams/builder/flowchart_draft.dart';
import 'package:niman/src/diagrams/builder/flowchart_groups.dart';
import 'package:niman/src/diagrams/builder/gantt_draft.dart';
import 'package:niman/src/diagrams/builder/mindmap_draft.dart';
import 'package:niman/src/diagrams/builder/pie_draft.dart';
import 'package:niman/src/diagrams/builder/sequence_draft.dart';
import 'package:niman/src/diagrams/builder/sequence_item_draft.dart';
import 'package:niman/src/diagrams/builder/timeline_draft.dart';
import 'package:niman/src/ui/strings.dart';

/// A line a screen reader gives the preview: what the draft is and how big.
String draftSummary(DiagramDraft draft) => switch (draft) {
  FlowchartDraft(isState: true) => AppStrings.diagramBuilderSummaryState(
    draft.steps.where(draft.isStep).length + draft.groups.length,
    draft.arrows.length,
  ),
  FlowchartDraft() => AppStrings.diagramBuilderSummaryFlowchart(
    draft.steps.length,
    draft.arrows.length,
  ),
  SequenceDraft() => AppStrings.diagramBuilderSummarySequence(
    draft.participants.length,
    draft.items
        .where((item) => item is MessageDraft || item is NoteDraft)
        .length,
  ),
  PieDraft() => AppStrings.diagramBuilderSummaryPie(draft.slices.length),
  MindMapDraft() => AppStrings.diagramBuilderSummaryMindMap(
    draft.topics.length,
  ),
  GanttDraft() => AppStrings.diagramBuilderSummaryGantt(draft.tasks.length),
  TimelineDraft() => AppStrings.diagramBuilderSummaryTimeline(
    draft.rows.whereType<PeriodDraft>().length,
    draft.rows.whereType<EventDraft>().length,
  ),
  _ => '',
};

/// What the preview says in place of a drawing when [draft] has nothing to
/// draw yet, or null when it has.
String? draftEmptyHint(DiagramDraft draft) => switch (draft) {
  FlowchartDraft(isState: true, :final steps, :final groups) =>
    steps.isEmpty && groups.isEmpty
        ? AppStrings.diagramBuilderEmptyState
        : null,
  FlowchartDraft(:final steps) when steps.isEmpty =>
    AppStrings.diagramBuilderEmptyFlowchart,
  SequenceDraft(:final isComplete) when !isComplete =>
    AppStrings.diagramBuilderEmptySequence,
  PieDraft(:final isComplete) when !isComplete =>
    AppStrings.diagramBuilderEmptyPie,
  GanttDraft(:final tasks) when tasks.isEmpty =>
    AppStrings.diagramBuilderEmptyGantt,
  GanttDraft(:final isComplete) when !isComplete =>
    draft.tasks.any((task) => task.lasts != null && !task.isDuration)
        ? AppStrings.diagramBuilderValueInvalid
        : AppStrings.diagramBuilderTaskDateInvalid(draft.format.text),
  TimelineDraft(:final isComplete) when !isComplete =>
    AppStrings.diagramBuilderEmptyTimeline,
  _ => null,
};

/// What is done to a Gantt chart's task (#1585), the same in its row and in
/// the bar over the drawing.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/diagrams/builder/draft_part.dart';
import 'package:niman/src/diagrams/builder/flowchart_direction.dart';
import 'package:niman/src/diagrams/builder/gantt_draft.dart';
import 'package:niman/src/ui/diagram_builder/builder_controller.dart';
import 'package:niman/src/ui/diagram_builder/preview_handles.dart';
import 'package:niman/src/ui/diagram_builder/selection_action.dart';
import 'package:niman/src/ui/strings.dart';

GanttDraft _chart(DiagramBuilderController controller) =>
    controller.draft as GanttDraft;

/// What [task] is called.
String ganttTaskName(GanttTaskDraft? task) =>
    task == null || task.label.trim().isEmpty
    ? AppStrings.diagramBuilderAddTask
    : task.label;

/// Whether the task [key] is planned, under way or done, and whether it is
/// critical and a milestone. Off when [key] is null, and none for a row that
/// is no task.
List<SelectionAction> ganttTaskActions(
  DiagramBuilderController controller,
  String? key,
) {
  final task = _chart(controller).task(key);
  if (key != null && task == null) return const [];
  void set(GanttTaskDraft next) =>
      controller.update(_chart(controller).withTask(next));
  SelectionChoice progress({required bool done, required bool active}) {
    final (label, icon) = _progress(done: done, active: active);
    return SelectionChoice(
      label: label,
      icon: Icon(icon, size: 20),
      onChosen: () => set(task!.copyWith(done: done, active: active)),
    );
  }

  final (label, icon) = _progress(
    done: task?.done ?? false,
    active: task?.active ?? false,
  );
  final critical = task?.critical ?? false;
  final milestone = task?.milestone ?? false;
  return [
    SelectionAction.menu(
      name: 'progress',
      label: AppStrings.diagramBuilderTaskProgress,
      icon: Icon(icon, size: 20),
      value: task == null ? null : label,
      choices: [
        progress(done: false, active: false),
        progress(done: false, active: true),
        progress(done: true, active: false),
      ],
    ),
    SelectionAction(
      name: 'critical',
      label: AppStrings.diagramBuilderTaskCritical,
      icon: Icon(critical ? Icons.flag : Icons.flag_outlined, size: 20),
      isOn: critical,
      onPressed: task == null
          ? null
          : () => set(task.copyWith(critical: !critical)),
    ),
    SelectionAction(
      name: 'milestone',
      label: AppStrings.diagramBuilderTaskMilestone,
      icon: Icon(milestone ? Icons.diamond : Icons.diamond_outlined, size: 20),
      isOn: milestone,
      onPressed: task == null
          ? null
          : () => set(task.copyWith(milestone: !milestone)),
    ),
  ];
}

(String, IconData) _progress({required bool done, required bool active}) => done
    ? (AppStrings.diagramBuilderTaskDone, Icons.check_circle_outline)
    : active
    ? (AppStrings.diagramBuilderTaskActive, Icons.timelapse_outlined)
    : (AppStrings.diagramBuilderTaskPlanned, Icons.radio_button_unchecked);

/// What the start of the task with [key] is: when the one before it ends, a
/// date, or when another ends. One that waits for it already is not offered.
SelectionAction ganttStartAction(
  DiagramBuilderController controller,
  String key,
) {
  final chart = _chart(controller);
  final task = chart.task(key)!;
  final after = task.after;
  void set(GanttDraft next) => controller.update(next);
  return SelectionAction.menu(
    name: 'starts',
    label: AppStrings.diagramBuilderTaskStarts,
    icon: const Icon(Icons.start, size: 20),
    value: task.start == null
        ? AppStrings.diagramBuilderTaskPrevious
        : after.isEmpty
        ? AppStrings.diagramBuilderTaskOnDate
        : AppStrings.diagramBuilderKeptAfter(
            [for (final id in after) ganttTaskName(chart.named(id))].join(', '),
          ),
    choices: [
      SelectionChoice(
        label: AppStrings.diagramBuilderTaskOnDate,
        isCurrent: task.start != null && after.isEmpty,
        onChosen: () => set(chart.startOnDate(key)),
      ),
      if (chart.canFollowPrevious(key))
        SelectionChoice(
          label: AppStrings.diagramBuilderTaskPrevious,
          isCurrent: task.start == null,
          onChosen: () => set(chart.startAfterPrevious(key)),
        ),
      for (final other in chart.tasks)
        if (chart.canWait(key, other.key))
          SelectionChoice(
            label: AppStrings.diagramBuilderKeptAfter(ganttTaskName(other)),
            isCurrent: after.contains(other.id),
            onChosen: () => set(chart.startAfter(key, other.key)),
          ),
    ],
  );
}

/// What the end of the task with [key] is: how long it lasts, a date, or
/// when another starts.
SelectionAction ganttEndAction(
  DiagramBuilderController controller,
  String key,
) {
  final chart = _chart(controller);
  final task = chart.task(key)!;
  final until = task.until;
  final lasts = task.lasts != null;
  void set(GanttDraft next) => controller.update(next);
  return SelectionAction.menu(
    name: 'ends',
    label: lasts
        ? AppStrings.diagramBuilderTaskLasts
        : AppStrings.diagramBuilderTaskEnds,
    icon: const Icon(Icons.keyboard_tab, size: 20),
    // How long it is, is said beside it.
    value: lasts
        ? ''
        : until == null
        ? AppStrings.diagramBuilderTaskOnDate
        : AppStrings.diagramBuilderTaskUntil(ganttTaskName(chart.named(until))),
    choices: [
      SelectionChoice(
        label: AppStrings.diagramBuilderTaskLasts,
        isCurrent: lasts,
        onChosen: () => set(chart.lastAsNow(key)),
      ),
      SelectionChoice(
        label: AppStrings.diagramBuilderTaskOnDate,
        isCurrent: !lasts && until == null,
        onChosen: () => set(chart.endOnDate(key)),
      ),
      for (final other in chart.tasks)
        if (chart.canWait(key, other.key))
          SelectionChoice(
            label: AppStrings.diagramBuilderTaskUntil(ganttTaskName(other)),
            isCurrent: until != null && until == other.id,
            onChosen: () => set(chart.lastUntil(key, other.key)),
          ),
    ],
  );
}

/// Adds a task after the row [key], and selects it.
void addGanttTask(DiagramBuilderController controller, String? key) {
  final (next, fresh) = _chart(controller).addTask(key);
  controller.update(next, select: DraftBox(fresh), reveal: true);
}

/// The **+** handle of a Gantt chart's selected task: a task after it, or,
/// dragged to another task, that one starting when this one ends.
PreviewHandles ganttHandles(DiagramBuilderController controller) =>
    PreviewHandles(
      direction: FlowchartDirection.right,
      afterLabel: AppStrings.diagramBuilderAddTaskAfter,
      onAfter: (key) => addGanttTask(controller, key),
      carries: (key) => _chart(controller).task(key) != null,
      canConnect: (from, to) => _chart(controller).canWait(to, from),
      onConnect: (from, to) => controller.update(
        _chart(controller).startAfter(to, from),
        select: DraftBox(to),
        reveal: true,
      ),
    );

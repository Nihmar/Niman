import 'package:flutter/material.dart';
import 'package:niman/src/diagrams/builder/draft_part.dart';
import 'package:niman/src/diagrams/builder/gantt_draft.dart';
import 'package:niman/src/diagrams/builder/kept_lines.dart';
import 'package:niman/src/diagrams/builder/sectioned_draft.dart';
import 'package:niman/src/ui/diagram_builder/add_button.dart';
import 'package:niman/src/ui/diagram_builder/builder_controller.dart';
import 'package:niman/src/ui/diagram_builder/draft_row_tile.dart';
import 'package:niman/src/ui/diagram_builder/gantt_actions.dart';
import 'package:niman/src/ui/diagram_builder/gantt_settings.dart';
import 'package:niman/src/ui/diagram_builder/gantt_task_details.dart';
import 'package:niman/src/ui/diagram_builder/rows_form.dart';
import 'package:niman/src/ui/diagram_builder/timeline_form.dart';
import 'package:niman/src/ui/strings.dart';

/// The Gantt chart builder's form (#1585): sections and tasks, a row each,
/// the selected task open on its dates, and the chart's settings under them.
final class GanttForm extends StatelessWidget {
  /// A form over [controller]'s chart.
  const new({required this.controller, super.key});

  /// What is being built.
  final DiagramBuilderController controller;

  GanttDraft get _chart => controller.draft as GanttDraft;

  @override
  Widget build(BuildContext context) => RowsForm(
    controller: controller,
    ids: () => [for (final row in _chart.rows) row.key],
    kept: () => keptBeforeRows(_chart),
    settings: (_) => GanttSettings(controller: controller),
    row: (index, {required isFresh, required add}) {
      final row = _chart.rows[index];
      return switch (row) {
        GanttTaskDraft() => DraftRowTile(
          controller: controller,
          index: index,
          id: row.key,
          label: AppStrings.diagramBuilderAddTask,
          autofocus: isFresh,
          onSubmitted: () => add(() => addGanttTask(controller, row.key)),
          below: GanttTaskDetails(
            controller: controller,
            task: row,
            isOpen: controller.part == DraftBox(row.key),
          ),
        ),
        KeptRowDraft() => keptRow(context, controller, row),
        _ => sectionRow(controller, index, isFresh: isFresh),
      };
    },
    buttons: (add) => [
      AddButton(
        key: const Key('gantt-add-task'),
        label: AppStrings.diagramBuilderAddTask,
        onPressed: () =>
            add(() => addGanttTask(controller, controller.selected)),
      ),
      addSectionButton(controller, add),
    ],
  );
}

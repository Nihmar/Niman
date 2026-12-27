import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/diagrams/builder/draft_part.dart';
import 'package:niman/src/diagrams/builder/kept_lines.dart';
import 'package:niman/src/diagrams/builder/sectioned_draft.dart';
import 'package:niman/src/diagrams/builder/timeline_draft.dart';
import 'package:niman/src/ui/diagram_builder/add_button.dart';
import 'package:niman/src/ui/diagram_builder/builder_controller.dart';
import 'package:niman/src/ui/diagram_builder/builder_deletes.dart';
import 'package:niman/src/ui/diagram_builder/draft_row_tile.dart';
import 'package:niman/src/ui/diagram_builder/kept_line_row.dart';
import 'package:niman/src/ui/diagram_builder/rows_form.dart';
import 'package:niman/src/ui/strings.dart';

/// The timeline builder's form (#1585): sections, periods and events, a row
/// each, the events set in under their period.
final class TimelineForm extends StatelessWidget {
  /// A form over [controller]'s timeline.
  const new({required this.controller, super.key});

  /// What is being built.
  final DiagramBuilderController controller;

  TimelineDraft get _line => controller.draft as TimelineDraft;

  void _addEvent(String key) {
    final (next, fresh) = _line.addEvent(key);
    controller.update(next, select: DraftBox(fresh), reveal: true);
  }

  void _addPeriod(String? key) {
    final (next, fresh) = _line.addPeriod(key);
    controller.update(next, select: DraftBox(fresh), reveal: true);
  }

  @override
  Widget build(BuildContext context) => RowsForm(
    controller: controller,
    ids: () => [for (final row in _line.rows) row.key],
    kept: () => keptBeforeRows(_line),
    row: (index, {required isFresh, required add}) {
      final row = _line.rows[index];
      return switch (row) {
        KeptRowDraft() => keptRow(context, controller, row),
        SectionRowDraft() => sectionRow(controller, index, isFresh: isFresh),
        _ => DraftRowTile(
          controller: controller,
          index: index,
          id: row.key,
          label: row is EventDraft
              ? AppStrings.novelEvent
              : AppStrings.diagramBuilderAddPeriod,
          autofocus: isFresh,
          indent: row is EventDraft ? 24 : 0,
          // After a period or an event comes what happened next.
          onSubmitted: () => add(() => _addEvent(row.key)),
        ),
      };
    },
    buttons: (add) {
      final selected = controller.selected;
      return [
        AddButton(
          key: const Key('timeline-add-period'),
          label: AppStrings.diagramBuilderAddPeriod,
          onPressed: () => add(() => _addPeriod(selected)),
        ),
        AddButton(
          key: const Key('timeline-add-event'),
          label: AppStrings.novelEvent,
          onPressed: _line.canAddEvent(selected)
              ? () => add(() => _addEvent(selected!))
              : null,
        ),
        addSectionButton(controller, add),
      ];
    },
  );
}

/// The row of the section at [index] of a [SectionedDraft].
Widget sectionRow(
  DiagramBuilderController controller,
  int index, {
  required bool isFresh,
}) => DraftRowTile(
  controller: controller,
  index: index,
  id: (controller.draft as SectionedDraft).rows[index].key,
  label: AppStrings.diagramBuilderBlockSection,
  autofocus: isFresh,
);

/// The row of a line of a [SectionedDraft] kept as it is written.
Widget keptRow(
  BuildContext context,
  DiagramBuilderController controller,
  KeptRowDraft row,
) {
  final part = DraftBox(row.key);
  return KeptLineRow(
    text: row.line,
    detail: AppStrings.diagramBuilderKept,
    selected: controller.part == part,
    onTap: () => controller.select(part),
    onDelete: () => unawaited(deletePart(context, controller, part)),
  );
}

/// The button that adds a section to a [SectionedDraft].
Widget addSectionButton(DiagramBuilderController controller, RowAdder add) =>
    AddButton(
      key: const Key('rows-add-section'),
      label: AppStrings.diagramBuilderBlockSection,
      onPressed: () => add(() {
        final (next, fresh) = (controller.draft as SectionedDraft).addSection(
          controller.selected,
        );
        controller.update(next, select: DraftBox(fresh), reveal: true);
      }),
    );

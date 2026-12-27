import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/diagrams/builder/draft_part.dart';
import 'package:niman/src/diagrams/builder/flowchart_draft.dart';
import 'package:niman/src/diagrams/builder/flowchart_groups.dart';
import 'package:niman/src/diagrams/builder/group_draft.dart';
import 'package:niman/src/ui/diagram_builder/builder_controller.dart';
import 'package:niman/src/ui/diagram_builder/builder_deletes.dart';
import 'package:niman/src/ui/diagram_builder/colour_actions.dart';
import 'package:niman/src/ui/diagram_builder/draft_text_field.dart';
import 'package:niman/src/ui/diagram_builder/group_action.dart';
import 'package:niman/src/ui/diagram_builder/row_action.dart';
import 'package:niman/src/ui/diagram_builder/row_frame.dart';
import 'package:niman/src/ui/diagram_builder/row_menu.dart';
import 'package:niman/src/ui/diagram_builder/selection_action.dart';
import 'package:niman/src/ui/diagram_builder/state_actions.dart';
import 'package:niman/src/ui/strings.dart';

/// The name a person knows a [direction] by.
String directionLabel(FlowchartDirection direction) => switch (direction) {
  FlowchartDirection.down => AppStrings.diagramBuilderDirectionDown,
  FlowchartDirection.right => AppStrings.diagramBuilderDirectionRight,
  FlowchartDirection.up => AppStrings.diagramBuilderDirectionUp,
  FlowchartDirection.left => AppStrings.diagramBuilderDirectionLeft,
};

/// The picture of a [direction].
IconData directionIcon(FlowchartDirection direction) => switch (direction) {
  FlowchartDirection.down => Icons.arrow_downward,
  FlowchartDirection.right => Icons.arrow_forward,
  FlowchartDirection.up => Icons.arrow_upward,
  FlowchartDirection.left => Icons.arrow_back,
};

/// One group of a flowchart (#1584): its title, what it holds, and, in its
/// menu, its direction, its colour and the group round it.
final class FlowchartGroupRow extends StatelessWidget {
  /// The row of [group] in [controller]'s chart.
  const new({
    required this.controller,
    required this.group,
    this.autofocus = false,
    super.key,
  });

  /// What is being built.
  final DiagramBuilderController controller;

  /// The group.
  final GroupDraft group;

  /// Whether the title takes the focus when the row shows.
  final bool autofocus;

  FlowchartDraft get _chart => controller.draft as FlowchartDraft;

  SelectionAction _direction() => SelectionAction.menu(
    name: 'direction',
    label: AppStrings.diagramBuilderDirection,
    icon: Icon(
      group.direction == null
          ? Icons.swap_calls
          : directionIcon(group.direction!),
    ),
    value: group.direction == null
        ? AppStrings.diagramBuilderDirectionAsChart
        : directionLabel(group.direction!),
    choices: [
      SelectionChoice(
        label: AppStrings.diagramBuilderDirectionAsChart,
        icon: const Icon(Icons.swap_calls, size: 20),
        onChosen: () => controller.update(_chart.runGroup(group.id, null)),
      ),
      for (final direction in FlowchartDirection.values)
        SelectionChoice(
          label: directionLabel(direction),
          icon: Icon(directionIcon(direction), size: 20),
          onChosen: () =>
              controller.update(_chart.runGroup(group.id, direction)),
        ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final part = DraftBox(group.id);
    final parent = group.parent == null ? null : _chart.group(group.parent!);
    return RowFrame(
      selected: controller.part == part,
      onTap: () => controller.select(part),
      child: Row(
        children: [
          const SizedBox(width: 40, child: Icon(Icons.select_all)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: DraftTextField(
                    fieldKey: Key('group-title-${group.id}'),
                    value: group.title,
                    label: AppStrings.diagramBuilderTitle,
                    hint: group.id,
                    autofocus: autofocus,
                    onFocus: () => controller.select(part),
                    onChanged: (title) => controller.update(
                      _chart.renameGroup(group.id, title),
                      typing: part,
                    ),
                  ),
                ),
                Text(
                  [
                    if (_chart.isState)
                      AppStrings.diagramBuilderGroupStates(
                        _chart.stepsIn(group.id),
                      )
                    else
                      AppStrings.diagramBuilderGroupSteps(
                        _chart.stepsIn(group.id),
                      ),
                    ?parent?.shownTitle,
                  ].join(' · '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          RowMenu(
            key: Key('group-menu-${group.id}'),
            actions: const [RowAction.delete],
            more: [
              if (_chart.isState)
                addNoteAction(controller, group.id)
              else
                flowColourAction(context, controller, group.id),
              _direction(),
              groupAction(context, controller, group.id),
            ],
            onAction: (_) => unawaited(deletePart(context, controller, part)),
          ),
        ],
      ),
    );
  }
}

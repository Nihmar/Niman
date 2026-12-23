import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/diagrams/builder/flowchart_draft.dart';
import 'package:niman/src/diagrams/builder/flowchart_groups.dart';
import 'package:niman/src/ui/diagram_builder/builder_controller.dart';
import 'package:niman/src/ui/diagram_builder/confirm_builder_dialog.dart';
import 'package:niman/src/ui/diagram_builder/selection_action.dart';
import 'package:niman/src/ui/strings.dart';

/// Which group the flowchart's step or group [id] is in (#1584): none, one
/// of the chart's, or a new one. Off when [id] is null.
SelectionAction groupAction(
  BuildContext context,
  DiagramBuilderController controller,
  String? id,
) {
  FlowchartDraft chart() => controller.draft as FlowchartDraft;
  final isGroup = id != null && chart().group(id) != null;
  final now = id == null
      ? null
      : isGroup
      ? chart().group(id)!.parent
      : chart().step(id)?.group;
  final inside = isGroup ? chart().groupsIn(id) : const <String>{};

  FlowchartDraft placed(FlowchartDraft chart, String? group) =>
      isGroup ? chart.withGroupIn(id, group) : chart.withStepIn(id!, group);

  void intoNew() {
    final next = chart().addGroup(parent: now);
    unawaited(_regroup(context, controller, placed(next, next.groups.last.id)));
  }

  return SelectionAction.menu(
    name: 'group',
    label: AppStrings.diagramBuilderGroup,
    icon: const Icon(Icons.select_all),
    value: id == null
        ? null
        : now == null
        ? AppStrings.diagramBuilderGroupNone
        : chart().group(now)?.shownTitle ?? now,
    choices: [
      SelectionChoice(
        label: AppStrings.diagramBuilderGroupNone,
        isCurrent: now == null,
        onChosen: () =>
            unawaited(_regroup(context, controller, placed(chart(), null))),
      ),
      for (final group in chart().groups)
        if (!inside.contains(group.id))
          SelectionChoice(
            label: group.shownTitle,
            isCurrent: now == group.id,
            onChosen: () => unawaited(
              _regroup(context, controller, placed(chart(), group.id)),
            ),
          ),
      SelectionChoice(
        label: AppStrings.diagramBuilderGroupNew,
        icon: const Icon(Icons.add, size: 20),
        isCurrent: false,
        onChosen: intoNew,
      ),
    ],
  );
}

/// Takes [next], once the person said yes where a group it leaves empty
/// loses its arrows.
Future<void> _regroup(
  BuildContext context,
  DiagramBuilderController controller,
  FlowchartDraft next,
) async {
  final before = controller.draft as FlowchartDraft;
  final lost = before.arrows.length - next.arrows.length;
  if (lost > 0) {
    final agreed = await confirmBuilderDialog(
      context,
      title: AppStrings.diagramBuilderEmptyGroupTitle,
      body: AppStrings.diagramBuilderEmptyGroupBody(lost),
      confirm: AppStrings.actionDelete,
    );
    if (!agreed || !identical(controller.draft, before)) return;
  }
  controller.update(next);
}

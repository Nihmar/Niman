import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:niman/src/diagrams/builder/kept_lines.dart';
import 'package:niman/src/diagrams/builder/mindmap_draft.dart';
import 'package:niman/src/ui/diagram_builder/add_button.dart';
import 'package:niman/src/ui/diagram_builder/builder_controller.dart';
import 'package:niman/src/ui/diagram_builder/draft_row_tile.dart';
import 'package:niman/src/ui/diagram_builder/mindmap_actions.dart';
import 'package:niman/src/ui/diagram_builder/rows_form.dart';
import 'package:niman/src/ui/diagram_builder/selection_action.dart';
import 'package:niman/src/ui/strings.dart';

/// The mind map builder's form (#1585): the outline, a topic a row, each as
/// far in as it is deep, and what adds to it and moves the selected one a
/// level in or out.
final class MindMapForm extends StatelessWidget {
  /// A form over [controller]'s mind map.
  const new({required this.controller, super.key});

  /// What is being built.
  final DiagramBuilderController controller;

  /// How far in one level is, and how many levels still show: past them a
  /// phone's row would have no room for its text.
  static const double _level = 18;
  static const int _levels = 7;

  MindMapDraft get _map => controller.draft as MindMapDraft;

  @override
  Widget build(BuildContext context) => RowsForm(
    controller: controller,
    ids: () => [for (final topic in _map.topics) topic.id],
    kept: () => keptByTopic(_map),
    row: (index, {required isFresh, required add}) {
      final topic = _map.topics[index];
      return DraftRowTile(
        controller: controller,
        index: index,
        id: topic.id,
        label: AppStrings.diagramBuilderText,
        autofocus: isFresh,
        isFixed: index == 0,
        indent: math.min(topic.depth, _levels) * _level,
        // An outline goes on with the next one.
        onSubmitted: () => add(() => addTopicAfter(controller, topic.id)),
        more: [
          SelectionAction(
            name: 'under',
            label: AppStrings.diagramBuilderAddTopicUnder,
            icon: const Icon(Icons.subdirectory_arrow_right, size: 20),
            onPressed: () => add(() => addTopicUnder(controller, topic.id)),
          ),
          if (index > 0) ...mindLevelActions(controller, topic.id),
          mindShapeAction(
            controller,
            topic.id,
            Theme.of(context).colorScheme.primary,
          ),
        ],
      );
    },
    buttons: (add) {
      final [outdent, indent] = mindLevelActions(
        controller,
        controller.selected,
      );
      return [
        AddButton(
          key: const Key('mindmap-add-topic'),
          label: AppStrings.courseTopic,
          onPressed: () =>
              add(() => addTopicAfter(controller, controller.selected)),
        ),
        AddButton(
          key: const Key('mindmap-outdent'),
          label: outdent.label,
          icon: Icons.format_indent_decrease,
          onPressed: outdent.onPressed,
        ),
        AddButton(
          key: const Key('mindmap-indent'),
          label: indent.label,
          icon: Icons.format_indent_increase,
          onPressed: indent.onPressed,
        ),
      ];
    },
  );
}

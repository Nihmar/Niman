/// What is done to a mind map's topic (#1585), the same from its row, from
/// the form's buttons and from the bar over the drawing.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/diagrams/builder/draft_part.dart';
import 'package:niman/src/diagrams/builder/flowchart_direction.dart';
import 'package:niman/src/diagrams/builder/mindmap_draft.dart';
import 'package:niman/src/diagrams/builder/step_draft.dart';
import 'package:niman/src/ui/diagram_builder/builder_controller.dart';
import 'package:niman/src/ui/diagram_builder/preview_handles.dart';
import 'package:niman/src/ui/diagram_builder/selection_action.dart';
import 'package:niman/src/ui/diagram_builder/step_shape_glyph.dart';
import 'package:niman/src/ui/strings.dart';

/// The name a person knows [shape] by.
String mindShapeLabel(MindShape shape) => switch (shape) {
  MindShape.plain => AppStrings.diagramBuilderShapePlain,
  MindShape.box => AppStrings.diagramBuilderShapeBox,
  MindShape.rounded => AppStrings.diagramBuilderShapeRounded,
  MindShape.circle => AppStrings.diagramBuilderShapeCircle,
  MindShape.hexagon => AppStrings.diagramBuilderShapeHexagon,
  MindShape.cloud => AppStrings.diagramBuilderShapeCloud,
  MindShape.bang => AppStrings.diagramBuilderShapeBang,
};

Widget _picture(MindShape shape, Color color) => switch (shape) {
  MindShape.plain => Icon(Icons.text_fields, size: 20, color: color),
  MindShape.box => StepShapeGlyph(shape: StepShape.box, color: color),
  MindShape.rounded => StepShapeGlyph(shape: StepShape.rounded, color: color),
  MindShape.circle => StepShapeGlyph(shape: StepShape.circle, color: color),
  MindShape.hexagon => StepShapeGlyph(shape: StepShape.hexagon, color: color),
  MindShape.cloud => Icon(Icons.cloud_outlined, size: 20, color: color),
  MindShape.bang => Icon(Icons.flare_outlined, size: 20, color: color),
};

/// The outline of the topic [id]: those Niman draws, and the one it has. Off
/// when [id] is null.
SelectionAction mindShapeAction(
  DiagramBuilderController controller,
  String? id,
  Color color,
) {
  MindMapDraft map() => controller.draft as MindMapDraft;
  final at = id == null ? -1 : map().indexOf(id);
  final now = at < 0 ? null : map().topics[at].shape;
  return SelectionAction.menu(
    name: 'shape',
    label: AppStrings.diagramBuilderShape,
    icon: _picture(now ?? MindShape.plain, color),
    value: now == null ? null : mindShapeLabel(now),
    choices: [
      for (final shape in MindShape.values)
        if (shape.isDrawn || shape == now)
          SelectionChoice(
            label: mindShapeLabel(shape),
            icon: _picture(shape, color),
            onChosen: () => controller.update(
              map().withTopic(at, map().topics[at].copyWith(shape: shape)),
            ),
          ),
    ],
  );
}

/// One level in and one level out for the topic [id], each off where it
/// cannot go.
List<SelectionAction> mindLevelActions(
  DiagramBuilderController controller,
  String? id,
) {
  final map = controller.draft as MindMapDraft;
  final at = id == null ? -1 : map.indexOf(id);
  VoidCallback? to(MindMapDraft Function(int) move, {required bool isOn}) =>
      isOn ? () => controller.update(move(at), reveal: true) : null;
  return [
    SelectionAction(
      name: 'outdent',
      label: AppStrings.toolbarOutdent,
      icon: const Icon(Icons.format_indent_decrease, size: 20),
      onPressed: to(map.outdent, isOn: at >= 0 && map.canOutdent(at)),
    ),
    SelectionAction(
      name: 'indent',
      label: AppStrings.toolbarIndent,
      icon: const Icon(Icons.format_indent_increase, size: 20),
      onPressed: to(map.indent, isOn: at >= 0 && map.canIndent(at)),
    ),
  ];
}

/// Adds a topic under the one with [id], and selects it.
void addTopicUnder(DiagramBuilderController controller, String? id) =>
    _added(controller, (map, at) => map.addUnder(at), id);

/// Adds a topic after the one with [id], as deep as it, and selects it.
void addTopicAfter(DiagramBuilderController controller, String? id) =>
    _added(controller, (map, at) => map.addAfter(at), id);

void _added(
  DiagramBuilderController controller,
  (MindMapDraft, String) Function(MindMapDraft map, int at) add,
  String? id,
) {
  final map = controller.draft as MindMapDraft;
  final at = id == null ? 0 : map.indexOf(id);
  final (next, fresh) = add(map, at < 0 ? 0 : at);
  controller.update(next, select: DraftBox(fresh), reveal: true);
}

/// The **+** handles of a mind map's selected topic: one under it, one
/// beside it. The first is also dragged to another topic, which then hangs
/// from this one.
PreviewHandles mindMapHandles(DiagramBuilderController controller) {
  MindMapDraft map() => controller.draft as MindMapDraft;
  return PreviewHandles(
    direction: FlowchartDirection.right,
    afterLabel: AppStrings.diagramBuilderAddTopicUnder,
    besideLabel: AppStrings.diagramBuilderAddTopicBeside,
    onAfter: (id) => addTopicUnder(controller, id),
    onBeside: (id) => addTopicAfter(controller, id),
    canBeside: (id) => map().indexOf(id) > 0,
    carries: (id) => map().indexOf(id) >= 0,
    canConnect: (from, to) => map().canMoveUnder(to, from),
    onConnect: (from, to) => controller.update(
      map().moveUnder(to, from),
      select: DraftBox(to),
      reveal: true,
    ),
  );
}

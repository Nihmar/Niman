import 'package:flutter/material.dart';
import 'package:niman/src/diagrams/builder/step_draft.dart';
import 'package:niman/src/ui/diagram_builder/draft_text_field.dart';
import 'package:niman/src/ui/diagram_builder/row_action.dart';
import 'package:niman/src/ui/diagram_builder/row_drag_handle.dart';
import 'package:niman/src/ui/diagram_builder/row_frame.dart';
import 'package:niman/src/ui/diagram_builder/row_menu.dart';
import 'package:niman/src/ui/diagram_builder/step_shape_glyph.dart';
import 'package:niman/src/ui/pointer_menu.dart';
import 'package:niman/src/ui/strings.dart';

/// One step of a flowchart (#1415): a handle, its shape, its label and, in
/// muted type, the id arrows know it by.
final class FlowchartStepRow extends StatelessWidget {
  /// The row for [step] at [index].
  const new({
    required this.index,
    required this.step,
    required this.selected,
    required this.onSelect,
    required this.onLabel,
    required this.onShape,
    required this.onAction,
    this.autofocus = false,
    super.key,
  });

  /// Where the step stands in the list.
  final int index;

  /// The step.
  final StepDraft step;

  /// Whether it is the selected one.
  final bool selected;

  /// Called when the row is chosen.
  final VoidCallback onSelect;

  /// Called with the label after an edit.
  final ValueChanged<String> onLabel;

  /// Called with the shape chosen.
  final ValueChanged<StepShape> onShape;

  /// Called with the menu's choice.
  final ValueChanged<RowAction> onAction;

  /// Whether the label takes the focus when the row shows.
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return RowFrame(
      selected: selected,
      onTap: onSelect,
      child: Row(
        children: [
          RowDragHandle(index: index),
          PopupMenuButton<StepShape>(
            key: Key('step-shape-${step.id}'),
            tooltip:
                '${AppStrings.diagramBuilderShape}: '
                '${stepShapeLabel(step.shape)}',
            onSelected: onShape,
            itemBuilder: (context) => [
              for (final shape in StepShape.values)
                menuItem<StepShape>(
                  context,
                  value: shape,
                  child: Row(
                    children: [
                      StepShapeGlyph(shape: shape, color: scheme.onSurface),
                      const SizedBox(width: 12),
                      Flexible(child: Text(stepShapeLabel(shape))),
                    ],
                  ),
                ),
            ],
            child: SizedBox.square(
              dimension: 48,
              child: Center(
                child: StepShapeGlyph(shape: step.shape, color: scheme.primary),
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: DraftTextField(
                fieldKey: Key('step-label-${step.id}'),
                value: step.label,
                label: AppStrings.diagramBuilderLabel,
                hint: step.id,
                autofocus: autofocus,
                onFocus: onSelect,
                onChanged: onLabel,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              step.id,
              key: Key('step-id-${step.id}'),
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ),
          RowMenu(
            actions: const [RowAction.duplicate, RowAction.delete],
            onAction: onAction,
          ),
        ],
      ),
    );
  }
}

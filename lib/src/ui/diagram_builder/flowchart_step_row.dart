import 'package:flutter/material.dart';
import 'package:niman/src/diagrams/builder/step_draft.dart';
import 'package:niman/src/ui/diagram_builder/draft_text_field.dart';
import 'package:niman/src/ui/diagram_builder/row_action.dart';
import 'package:niman/src/ui/diagram_builder/row_drag_handle.dart';
import 'package:niman/src/ui/diagram_builder/row_frame.dart';
import 'package:niman/src/ui/diagram_builder/row_menu.dart';
import 'package:niman/src/ui/diagram_builder/row_moves.dart';
import 'package:niman/src/ui/diagram_builder/selection_action.dart';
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
    required this.moves,
    this.more = const [],
    this.isState = false,
    this.noteOn,
    this.group,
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

  /// What moves it from its menu.
  final RowMoves Function() moves;

  /// What else its menu offers.
  final List<SelectionAction> more;

  /// Whether it is a state diagram's.
  final bool isState;

  /// What a note is on, by its name.
  final String? noteOn;

  /// The title of the group it is in, or null.
  final String? group;

  /// Whether the label takes the focus when the row shows.
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final muted = Theme.of(context).textTheme.bodySmall
        ?.copyWith(color: scheme.onSurfaceVariant);
    final isNote = step.shape == StepShape.note;
    final hasText = !isState || isNote || step.shape == StepShape.rounded;
    final shapes = isState ? StepShape.ofState : StepShape.ofFlowchart;
    final shapeName = isState ? stateShapeLabel : stepShapeLabel;
    // A start, an end and a note are what they are.
    final canChange =
        !isState || shapes.contains(step.shape) || step.shape == StepShape.join;
    final field = Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: hasText
          ? DraftTextField(
              fieldKey: Key('step-label-${step.id}'),
              value: step.label,
              label: isNote
                  ? AppStrings.diagramBuilderText
                  : AppStrings.diagramBuilderLabel,
              hint: isNote ? null : step.id,
              autofocus: autofocus,
              onFocus: onSelect,
              onChanged: onLabel,
            )
          : Text(shapeName(step.shape)),
    );
    final id = Text(
      noteOn ?? (canChange ? step.id : ''),
      key: Key('step-id-${step.id}'),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: muted,
    );
    // In less room than this the id and the group go under the label, which
    // they would squeeze.
    final least = 200 + MediaQuery.textScalerOf(context).scale(156);
    return RowFrame(
      selected: selected,
      onTap: onSelect,
      child: LayoutBuilder(
        builder: (context, box) {
          final narrow = box.maxWidth < least;
          return Row(
            children: [
              RowDragHandle(index: index),
              PopupMenuButton<StepShape>(
                key: Key('step-shape-${step.id}'),
                tooltip:
                    '${AppStrings.diagramBuilderShape}: '
                    '${shapeName(step.shape)}',
                enabled: canChange,
                onSelected: onShape,
                itemBuilder: (context) => [
                  for (final shape in shapes)
                    menuItem<StepShape>(
                      context,
                      value: shape,
                      child: Row(
                        children: [
                          StepShapeGlyph(shape: shape, color: scheme.onSurface),
                          const SizedBox(width: 12),
                          Flexible(child: Text(shapeName(shape))),
                        ],
                      ),
                    ),
                ],
                child: SizedBox.square(
                  dimension: 48,
                  child: Center(
                    child: StepShapeGlyph(
                      shape: step.shape,
                      color: canChange
                          ? scheme.primary
                          : scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: narrow
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          field,
                          Row(
                            children: [
                              Flexible(child: id),
                              if (group case final group?)
                                Flexible(
                                  child: Text(
                                    ' · $group',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: muted,
                                  ),
                                ),
                            ],
                          ),
                        ],
                      )
                    : field,
              ),
              if (!narrow)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 96),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        id,
                        if (group case final group?)
                          Text(
                            group,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: muted,
                          ),
                      ],
                    ),
                  ),
                ),
              RowMenu(
                key: Key('step-menu-${step.id}'),
                actions: [if (canChange) RowAction.duplicate, RowAction.delete],
                more: more,
                moves: moves,
                onAction: onAction,
              ),
            ],
          );
        },
      ),
    );
  }
}

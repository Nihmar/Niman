import 'package:flutter/material.dart';
import 'package:niman/src/diagrams/builder/arrow_draft.dart';
import 'package:niman/src/diagrams/builder/flowchart_draft.dart';
import 'package:niman/src/ui/diagram_builder/flowchart_arrow_sheet.dart';
import 'package:niman/src/ui/diagram_builder/row_action.dart';
import 'package:niman/src/ui/diagram_builder/row_drag_handle.dart';
import 'package:niman/src/ui/diagram_builder/row_frame.dart';
import 'package:niman/src/ui/diagram_builder/row_menu.dart';
import 'package:niman/src/ui/diagram_builder/row_moves.dart';
import 'package:niman/src/ui/diagram_builder/step_shape_glyph.dart';

/// One arrow of a flowchart (#1415): a handle, the two steps it joins, its
/// label and how it is drawn. A tap opens its sheet.
final class FlowchartArrowRow extends StatelessWidget {
  /// The row for [arrow] at [index] of [chart]'s arrows.
  const new({
    required this.index,
    required this.arrow,
    required this.chart,
    required this.onEdit,
    required this.onDelete,
    required this.moves,
    this.selected = false,
    super.key,
  });

  /// Where the arrow stands in the list.
  final int index;

  /// The arrow.
  final ArrowDraft arrow;

  /// The chart, to name what it joins by its text.
  final FlowchartDraft chart;

  /// Whether it is the selected one.
  final bool selected;

  /// Called to open the arrow's sheet.
  final VoidCallback onEdit;

  /// What moves it from its menu.
  final RowMoves Function() moves;

  /// Called to delete the arrow.
  final VoidCallback onDelete;

  String _name(String id) => stepName(chart, id);

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final detail = [
      if (arrow.effectiveLabel != null) arrow.effectiveLabel!,
      if (!chart.isState) arrowLineLabel(arrow.line),
    ].join(' · ');
    return RowFrame(
      selected: selected,
      onTap: onEdit,
      child: Row(
        children: [
          RowDragHandle(index: index),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Semantics(
                button: true,
                onTap: onEdit,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${_name(arrow.from)} → ${_name(arrow.to)}',
                      style: text.bodyLarge,
                    ),
                    if (detail.isNotEmpty)
                      Text(
                        detail,
                        style: text.bodySmall?.copyWith(color: muted),
                      ),
                  ],
                ),
              ),
            ),
          ),
          RowMenu(
            actions: const [RowAction.edit, RowAction.delete],
            moves: moves,
            onAction: (action) =>
                action == RowAction.edit ? onEdit() : onDelete(),
          ),
        ],
      ),
    );
  }
}

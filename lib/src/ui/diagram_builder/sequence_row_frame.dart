import 'package:flutter/material.dart';
import 'package:niman/src/diagrams/builder/draft_part.dart';
import 'package:niman/src/ui/diagram_builder/builder_controller.dart';
import 'package:niman/src/ui/diagram_builder/row_action.dart';
import 'package:niman/src/ui/diagram_builder/row_drag_handle.dart';
import 'package:niman/src/ui/diagram_builder/row_frame.dart';
import 'package:niman/src/ui/diagram_builder/row_menu.dart';
import 'package:niman/src/ui/diagram_builder/row_moves.dart';
import 'package:niman/src/ui/diagram_builder/selection_action.dart';

/// What the one-line rows of a sequence share (#1584): the handle, the
/// picture, the menu, and the part they select.
final class SequenceRowFrame extends StatelessWidget {
  /// A row at [index] of [controller]'s items holding [child].
  const new({
    required this.controller,
    required this.index,
    required this.icon,
    required this.child,
    required this.onDelete,
    this.selects,
    this.more = const [],
    super.key,
  });

  /// What is being built.
  final DiagramBuilderController controller;

  /// Where the row stands in the list.
  final int index;

  /// Its picture, or a control in its place.
  final Widget icon;

  /// What it says.
  final Widget child;

  /// Called to delete it.
  final VoidCallback onDelete;

  /// The row a tap selects, where it is not this one.
  final int? selects;

  /// What else its menu offers.
  final List<SelectionAction> more;

  @override
  Widget build(BuildContext context) {
    final part = DraftRow(selects ?? index);
    return RowFrame(
      selected: controller.part == part,
      onTap: () => controller.select(part),
      child: Row(
        children: [
          RowDragHandle(index: index),
          icon,
          const SizedBox(width: 8),
          Expanded(child: child),
          RowMenu(
            key: Key('row-menu-$index'),
            actions: const [RowAction.delete],
            more: more,
            moves: () => rowMoves(controller, DraftRow(index), index),
            onAction: (_) => onDelete(),
          ),
        ],
      ),
    );
  }
}

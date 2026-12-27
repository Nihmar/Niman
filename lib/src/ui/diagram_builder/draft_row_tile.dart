import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/diagrams/builder/draft_part.dart';
import 'package:niman/src/diagrams/builder/rows_draft.dart';
import 'package:niman/src/ui/diagram_builder/builder_controller.dart';
import 'package:niman/src/ui/diagram_builder/builder_deletes.dart';
import 'package:niman/src/ui/diagram_builder/draft_text_field.dart';
import 'package:niman/src/ui/diagram_builder/row_action.dart';
import 'package:niman/src/ui/diagram_builder/row_drag_handle.dart';
import 'package:niman/src/ui/diagram_builder/row_frame.dart';
import 'package:niman/src/ui/diagram_builder/row_menu.dart';
import 'package:niman/src/ui/diagram_builder/row_moves.dart';
import 'package:niman/src/ui/diagram_builder/selection_action.dart';

/// A row of a [RowsDraft]'s form (#1585): its handle, its text, its menu,
/// and what else it says under them.
final class DraftRowTile extends StatelessWidget {
  /// The row at [index], which is the part [id].
  const new({
    required this.controller,
    required this.index,
    required this.id,
    required this.label,
    this.autofocus = false,
    this.isFixed = false,
    this.indent = 0,
    this.more = const [],
    this.onSubmitted,
    this.below,
    super.key,
  });

  /// What is being built.
  final DiagramBuilderController controller;

  /// Where the row is.
  final int index;

  /// Its part's id.
  final String id;

  /// What its text is called.
  final String label;

  /// Whether its field takes the focus: it was just added.
  final bool autofocus;

  /// Whether it can be neither moved nor deleted.
  final bool isFixed;

  /// How far in it starts.
  final double indent;

  /// What else its menu does.
  final List<SelectionAction> more;

  /// Called on Enter in its text, or null to go to the next field.
  final VoidCallback? onSubmitted;

  /// What is under its text, or null.
  final Widget? below;

  @override
  Widget build(BuildContext context) {
    final part = DraftBox(id);
    final draft = controller.draft as RowsDraft;
    return Padding(
      padding: EdgeInsetsDirectional.only(start: indent),
      child: RowFrame(
        selected: controller.part == part,
        onTap: () => controller.select(part),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                // Its place is kept, for the rows to line up.
                if (isFixed)
                  const SizedBox(width: 40)
                else
                  RowDragHandle(index: index),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: DraftTextField(
                      fieldKey: Key('row-text-$index'),
                      value: draft.textAt(index) ?? '',
                      label: label,
                      autofocus: autofocus,
                      onFocus: () => controller.select(part),
                      onChanged: (text) => controller.update(
                        (controller.draft as RowsDraft).withTextAt(index, text),
                        typing: part,
                      ),
                      onSubmitted: onSubmitted,
                    ),
                  ),
                ),
                RowMenu(
                  key: Key('row-menu-$index'),
                  actions: [if (!isFixed) RowAction.delete],
                  moves: isFixed
                      ? null
                      : () => rowMoves(controller, part, index),
                  more: more,
                  onAction: (_) =>
                      unawaited(deletePart(context, controller, part)),
                ),
              ],
            ),
            if (below case final below?)
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(40, 0, 8, 4),
                child: below,
              ),
          ],
        ),
      ),
    );
  }
}

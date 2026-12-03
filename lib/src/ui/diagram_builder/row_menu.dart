import 'package:flutter/material.dart';
import 'package:niman/src/ui/diagram_builder/row_action.dart';
import 'package:niman/src/ui/pointer_menu.dart';
import 'package:niman/src/ui/strings.dart';

/// The more menu of a row: [actions], reported to [onAction].
final class RowMenu extends StatelessWidget {
  /// A menu of [actions].
  const new({required this.actions, required this.onAction, super.key});

  /// What it offers, in order.
  final List<RowAction> actions;

  /// Called with the action chosen.
  final ValueChanged<RowAction> onAction;

  static String _label(RowAction action) => switch (action) {
    RowAction.edit => AppStrings.diagramBuilderEdit,
    RowAction.duplicate => AppStrings.actionDuplicate,
    RowAction.delete => AppStrings.actionDelete,
  };

  static IconData _icon(RowAction action) => switch (action) {
    RowAction.edit => Icons.edit_outlined,
    RowAction.duplicate => Icons.content_copy_outlined,
    RowAction.delete => Icons.delete_outline,
  };

  @override
  Widget build(BuildContext context) => PopupMenuButton<RowAction>(
    tooltip: AppStrings.diagramBuilderMore,
    icon: const Icon(Icons.more_vert),
    onSelected: onAction,
    itemBuilder: (context) => [
      for (final action in actions)
        menuItem<RowAction>(
          context,
          value: action,
          child: Row(
            children: [
              Icon(_icon(action), size: 20),
              const SizedBox(width: 12),
              Flexible(child: Text(_label(action))),
            ],
          ),
        ),
    ],
  );
}

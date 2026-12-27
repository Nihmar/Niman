import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/ui/diagram_builder/row_action.dart';
import 'package:niman/src/ui/diagram_builder/row_moves.dart';
import 'package:niman/src/ui/diagram_builder/selection_action.dart';
import 'package:niman/src/ui/diagram_builder/selection_menu.dart';
import 'package:niman/src/ui/pointer_menu.dart';
import 'package:niman/src/ui/strings.dart';

/// The more menu of a row: [actions], reported to [onAction].
final class RowMenu extends StatelessWidget {
  /// A menu of [actions].
  const new({
    required this.actions,
    required this.onAction,
    this.more = const [],
    this.moves,
    super.key,
  });

  /// What it offers, in order.
  final List<RowAction> actions;

  /// Called with the action chosen.
  final ValueChanged<RowAction> onAction;

  /// What else it offers, before deleting; a menu opens in its place.
  final List<SelectionAction> more;

  /// What moves the row, asked for as the menu opens, or null for a row
  /// that stays where it is.
  final RowMoves Function()? moves;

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
  Widget build(BuildContext context) => PopupMenuButton<Object>(
    tooltip: AppStrings.diagramBuilderMore,
    icon: const Icon(Icons.more_vert),
    onSelected: (chosen) => switch (chosen) {
      final RowAction action => onAction(action),
      final SelectionAction action => unawaited(
        openSelectionMenu(context, action),
      ),
      final VoidCallback move => move(),
      _ => null,
    },
    itemBuilder: (context) => [
      if (moves?.call() case (:final up, :final down)) ...[
        _move(context, up, Icons.arrow_upward, AppStrings.kanbanMoveUp),
        _move(context, down, Icons.arrow_downward, AppStrings.kanbanMoveDown),
      ],
      for (final action in actions)
        if (action != RowAction.delete)
          _item(context, action, Icon(_icon(action), size: 20), _label(action)),
      for (final action in more)
        _item(
          context,
          action,
          SizedBox(width: 26, child: Center(child: action.icon)),
          action.fullLabel,
          isOn: action.choices.isNotEmpty || action.onPressed != null,
        ),
      if (actions.contains(RowAction.delete))
        _item(
          context,
          RowAction.delete,
          Icon(_icon(RowAction.delete), size: 20),
          _label(RowAction.delete),
          destructive: true,
        ),
    ],
  );

  PopupMenuEntry<Object> _move(
    BuildContext context,
    VoidCallback? move,
    IconData icon,
    String label,
  ) => _item(
    context,
    move ?? label,
    Icon(icon, size: 20),
    label,
    isOn: move != null,
  );

  PopupMenuEntry<Object> _item(
    BuildContext context,
    Object value,
    Widget icon,
    String label, {
    bool isOn = true,
    bool destructive = false,
  }) {
    final color = destructive ? Theme.of(context).colorScheme.error : null;
    return menuItem<Object>(
      context,
      value: value,
      enabled: isOn,
      child: Row(
        children: [
          if (color == null)
            icon
          else
            IconTheme.merge(
              data: IconThemeData(color: color),
              child: icon,
            ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              label,
              style: color == null ? null : TextStyle(color: color),
            ),
          ),
        ],
      ),
    );
  }
}

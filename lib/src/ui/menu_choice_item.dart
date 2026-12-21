import 'package:flutter/material.dart';
import 'package:niman/src/ui/pointer_menu.dart';

/// A menu entry of a choice, with the check leading when it is the one
/// [checked].
///
/// A plain item, not a `CheckedPopupMenuItem`: that one draws a
/// [ListTile], and a tile keeps its own 48 px whatever height the item
/// was given — the sort menu stood twice as tall as the create menu
/// beside it because of it (#747). The check is said to a screen reader
/// as the checked state the old item carried (#785).
PopupMenuItem<T> menuChoiceItem<T>(
  BuildContext context, {
  required Key key,
  required T value,
  required bool checked,
  required String label,
  bool enabled = true,
}) {
  final theme = Theme.of(context);
  return menuItem<T>(
    context,
    key: key,
    value: value,
    enabled: enabled,
    child: Semantics(
      checked: checked,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // The room of the check a chosen entry wears, taken either way
          // so the labels line up.
          SizedBox(
            width: theme.menuIconSize,
            child: checked
                ? Icon(Icons.check, size: theme.menuIconSize)
                : const SizedBox.shrink(),
          ),
          SizedBox(width: theme.menuIconGap),
          Text(label, overflow: TextOverflow.ellipsis),
        ],
      ),
    ),
  );
}

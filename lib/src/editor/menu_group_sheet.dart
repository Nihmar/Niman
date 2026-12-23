/// The phone's face of a context menu's submenu (#260, #261).
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/editor/context_menu_items.dart';

/// The phone's face of a submenu: a sheet of its actions, the menu gone
/// first.
void showMenuGroupSheet(
  BuildContext context,
  ContextMenuGroup group, {
  required VoidCallback onDismiss,
}) {
  final navigator = Navigator.of(context);
  onDismiss();
  unawaited(
    showModalBottomSheet<void>(
      context: navigator.context,
      showDragHandle: true,
      builder: (context) {
        final error = Theme.of(context).colorScheme.error;
        return SafeArea(
          child: ListView(
            shrinkWrap: true,
            children: [
              for (final (i, section) in group.sections.indexed) ...[
                if (i > 0) const Divider(),
                for (final action in section)
                  ListTile(
                    key: Key(action.id),
                    leading: Icon(
                      action.icon,
                      color: action.destructive && action.onPressed != null
                          ? error
                          : null,
                    ),
                    title: Text(
                      action.label,
                      style: action.destructive && action.onPressed != null
                          ? TextStyle(color: error)
                          : null,
                    ),
                    enabled: action.onPressed != null,
                    onTap: () {
                      Navigator.of(context).pop();
                      action.onPressed?.call();
                    },
                  ),
              ],
            ],
          ),
        );
      },
    ),
  );
}

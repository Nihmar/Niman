import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/ui/diagram_builder/add_button.dart';
import 'package:niman/src/ui/diagram_builder/selection_action.dart';
import 'package:niman/src/ui/diagram_builder/selection_menu.dart';

/// An add button that asks which first (#1584): [action] is its menu, off
/// where it has no value.
final class AddMenuButton extends StatelessWidget {
  /// The button of [action].
  const new({
    required this.action,
    this.icon = Icons.add,
    this.isCompact = false,
    super.key,
  });

  /// What it offers.
  final SelectionAction action;

  /// Its icon.
  final IconData icon;

  /// Whether its icon stands alone, its label the tooltip.
  final bool isCompact;

  @override
  Widget build(BuildContext context) {
    final onPressed = action.value == null
        ? null
        : () => unawaited(openSelectionMenu(context, action));
    if (!isCompact) {
      return AddButton(label: action.label, icon: icon, onPressed: onPressed);
    }
    return IconButton.filledTonal(
      tooltip: action.label,
      constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
      icon: Icon(icon),
      onPressed: onPressed,
    );
  }
}

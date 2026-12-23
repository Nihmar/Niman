import 'package:flutter/material.dart';
import 'package:niman/src/ui/diagram_builder/selection_action.dart';
import 'package:niman/src/ui/pointer_menu.dart';

/// The entries of [action]'s menu, wherever it opens from: the drawing's
/// bar, or a row of a form.
List<PopupMenuEntry<SelectionChoice>> selectionMenuItems(
  BuildContext context,
  SelectionAction action,
) => [
  for (final choice in action.choices)
    menuItem<SelectionChoice>(
      context,
      value: choice,
      child: Semantics(
        selected: choice.isCurrent ?? choice.label == action.value,
        child: Row(
          children: [
            if (choice.icon case final icon?) ...[
              icon,
              const SizedBox(width: 12),
            ],
            Flexible(child: Text(choice.label)),
          ],
        ),
      ),
    ),
];

/// Opens [action]'s menu where the widget of [context] is, and makes the
/// choice; one that is a button is pressed.
Future<void> openSelectionMenu(
  BuildContext context,
  SelectionAction action,
) async {
  if (action.choices.isEmpty) return action.onPressed?.call();
  final button = context.findRenderObject()! as RenderBox;
  final overlay =
      Navigator.of(context).overlay!.context.findRenderObject()! as RenderBox;
  final choice = await showMenu<SelectionChoice>(
    context: context,
    position: RelativeRect.fromRect(
      MatrixUtils.transformRect(
        button.getTransformTo(overlay),
        Offset.zero & button.size,
      ),
      Offset.zero & overlay.size,
    ),
    items: selectionMenuItems(context, action),
  );
  choice?.onChosen();
}

/// A button that says what [action]'s menu is set to and opens it, for a
/// form.
final class SelectionMenuButton extends StatelessWidget {
  /// The button of [action], which is a menu.
  const new({required this.action, super.key});

  /// The menu.
  final SelectionAction action;

  @override
  Widget build(BuildContext context) => PopupMenuButton<SelectionChoice>(
    tooltip: action.fullLabel,
    enabled: action.value != null,
    onSelected: (choice) => choice.onChosen(),
    itemBuilder: (context) => selectionMenuItems(context, action),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            action.icon,
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                action.fullLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const Icon(Icons.arrow_drop_down),
          ],
        ),
      ),
    ),
  );
}

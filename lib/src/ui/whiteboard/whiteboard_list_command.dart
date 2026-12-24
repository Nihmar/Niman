import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:niman/src/ui/pointer_menu.dart';
import 'package:niman/src/ui/strings.dart';

/// A command of a row of the whiteboard's List.
@immutable
final class WhiteboardListCommand {
  /// The command [id], called [label].
  const new({
    required this.id,
    required this.icon,
    required this.label,
    required this.run,
    this.deletes = false,
  });

  /// What its menu entry's key says.
  final String id;

  /// Its icon.
  final IconData icon;

  /// Its words.
  final String label;

  /// Runs it.
  final VoidCallback run;

  /// Whether it deletes, and is drawn in the error colour.
  final bool deletes;
}

/// [commands] as a screen reader's actions on the row itself.
Map<CustomSemanticsAction, VoidCallback> whiteboardListActions(
  List<WhiteboardListCommand> commands,
) => {
  for (final command in commands)
    CustomSemanticsAction(label: command.label): command.run,
};

/// The *More actions* button of the row of [id], and its menu.
final class WhiteboardListMenu extends StatelessWidget {
  /// The menu of [commands].
  const new({required this.id, required this.commands, super.key});

  /// The card or the group.
  final String id;

  /// What it offers.
  final List<WhiteboardListCommand> commands;

  @override
  Widget build(BuildContext context) => PopupMenuButton<WhiteboardListCommand>(
    key: Key('whiteboard-list-menu-$id'),
    tooltip: AppStrings.audioMoreActions,
    icon: const Icon(Icons.more_vert),
    onSelected: (command) => command.run(),
    itemBuilder: (context) {
      final error = Theme.of(context).colorScheme.error;
      return [
        for (final command in commands)
          menuItem<WhiteboardListCommand>(
            context,
            key: Key('whiteboard-list-${command.id}-$id'),
            value: command,
            child: Row(
              children: [
                Icon(
                  command.icon,
                  size: 20,
                  color: command.deletes ? error : null,
                ),
                const SizedBox(width: 12),
                Flexible(
                  child: Text(
                    command.label,
                    style: command.deletes ? TextStyle(color: error) : null,
                  ),
                ),
              ],
            ),
          ),
      ];
    },
  );
}

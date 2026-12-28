/// What the marked rows can be given, listed once (#1549): the desktop's
/// menu of marked rows and the selection's bar read this list, so the two
/// cannot drift apart.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/ui/shell_marked_batch.dart';
import 'package:niman/src/ui/strings.dart';

/// An action on the marked rows. The name is the key's: `marked-menu-<name>`
/// in the menu, `selection-bar-<name>` in the bar.
enum MarkedAction {
  /// Pins the notes, or takes the pin off.
  pin,

  /// Converts the rows: notes, folders, books and pages (#1548).
  convert,

  /// Moves the rows into a folder.
  move,

  /// Renames the rows by rules.
  rename,

  /// Copies the files beside themselves.
  duplicate,

  /// Deletes the rows.
  delete,
}

/// One action as the menu and the bar show it.
typedef MarkedEntry = ({
  MarkedAction action,
  IconData icon,
  String label,
  bool enabled,
  bool destructive,
});

/// The actions in the order they are shown, each saying whether it applies to
/// what [facts] holds: the menu leaves out those that do not, the bar greys
/// them out in place so nothing moves under a thumb. Without [facts] — not
/// read yet, or too many rows to look at one by one — each applies.
List<MarkedEntry> markedEntries(MarkedFacts? facts) => [
  (
    action: MarkedAction.pin,
    icon: facts?.unpins ?? false ? Icons.push_pin : Icons.push_pin_outlined,
    label: facts?.unpins ?? false
        ? AppStrings.actionUnpin
        : AppStrings.actionPin,
    enabled: facts?.pinnable.isNotEmpty ?? true,
    destructive: false,
  ),
  (
    action: MarkedAction.convert,
    icon: Icons.transform_outlined,
    label: AppStrings.convertCommand,
    enabled: true,
    destructive: false,
  ),
  (
    action: MarkedAction.move,
    icon: Icons.drive_folder_upload_outlined,
    label: '${AppStrings.actionMove}…',
    enabled: true,
    destructive: false,
  ),
  (
    action: MarkedAction.rename,
    icon: Icons.drive_file_rename_outline,
    label: '${AppStrings.actionRename}…',
    enabled: true,
    destructive: false,
  ),
  (
    action: MarkedAction.duplicate,
    icon: Icons.copy_all_outlined,
    label: AppStrings.actionDuplicate,
    enabled: facts?.files.isNotEmpty ?? true,
    destructive: false,
  ),
  (
    action: MarkedAction.delete,
    icon: Icons.delete_outline,
    label: AppStrings.actionDelete,
    enabled: true,
    destructive: true,
  ),
];

/// The bar's order: what is asked most — the conversion and the move — first,
/// as the mockup draws it, where the menu opens on the pin.
const List<MarkedAction> _barOrder = [
  MarkedAction.convert,
  MarkedAction.move,
  MarkedAction.rename,
  MarkedAction.pin,
  MarkedAction.duplicate,
  MarkedAction.delete,
];

/// [markedEntries] in the bar's order.
List<MarkedEntry> markedBarEntries(MarkedFacts? facts) {
  final entries = markedEntries(facts);
  return [
    for (final action in _barOrder)
      entries.firstWhere((entry) => entry.action == action),
  ];
}

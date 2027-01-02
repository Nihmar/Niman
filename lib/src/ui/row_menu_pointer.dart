/// The tree row's menu where a pointer is: the same entries as the phone's
/// sheet (`shell_row_menu.dart`), in the order a right click is for.
///
/// Opening comes first and what is done to the file next, Delete with it and
/// each with its key; then what the note is, then what makes or copies
/// something, a submenu each on a file, and Select last: with a pointer a row
/// is selected by a click with Ctrl, and the entry is there to be found.
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:niman/src/core/settings/features.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/ui/app_shortcuts.dart';
import 'package:niman/src/ui/menu_row.dart';
import 'package:niman/src/ui/pointer_density.dart';
import 'package:niman/src/ui/pointer_menu.dart';
import 'package:niman/src/ui/shell_row_menu.dart';
import 'package:niman/src/ui/strings.dart';

/// A row of the pointer's menu.
sealed class RowMenuItem {
  const new();
}

/// A row that answers with its action.
final class RowMenuAction extends RowMenuItem {
  /// The row of [entry].
  const new(this.entry);

  /// What the row says and answers.
  final RowMenuEntry entry;
}

/// A row that opens more of them beside it.
final class RowMenuSubmenu extends RowMenuItem {
  /// The row called [label], holding [entries].
  const new({
    required this.key,
    required this.icon,
    required this.label,
    required this.entries,
  });

  /// The row's key.
  final Key key;

  /// The row's icon.
  final IconData icon;

  /// The row's name.
  final String label;

  /// What it opens.
  final List<RowMenuEntry> entries;
}

const List<String> _opening = ['newtab', 'beside', readIncognitoAction];
const _handling = ['rename', 'duplicate', 'move', 'delete'];
const _making = ['note', 'template'];
const _copying = ['copypath', 'copywikilink'];
const _leaving = ['reveal', 'openexternal'];
const List<String> _selecting = [
  selectRowAction,
  selectAllInFolderAction,
  deselectInFolderAction,
];

/// [groups], the sheet's, in the pointer's order. Every entry is in the
/// result once: one this order does not name keeps its group, in the middle.
List<List<RowMenuItem>> pointerRowGroups(List<List<RowMenuEntry>> groups) {
  final entries = {
    for (final group in groups)
      for (final entry in group) entry.value: entry,
  };
  // A folder's menu is opened to make something in it: those stay rows, and
  // first. A file's "here" is beside it, which is the afterthought.
  final folder = entries.containsKey('folder');
  List<RowMenuItem> take(List<String> values) => [
    for (final value in values)
      if (entries.remove(value) case final entry?) RowMenuAction(entry),
  ];
  RowMenuItem? submenu(
    List<String> values, {
    required Key key,
    required IconData icon,
    required String label,
  }) {
    final held = [for (final value in values) ?entries.remove(value)];
    return switch (held) {
      [] => null,
      [final only] => RowMenuAction(only),
      _ => RowMenuSubmenu(key: key, icon: icon, label: label, entries: held),
    };
  }

  final create = <RowMenuItem>[
    if (folder)
      for (final group in groups)
        if (group.any((entry) => entry.value == 'folder'))
          ...take([for (final entry in group) entry.value]),
  ];
  final open = take(_opening);
  final handle = take(_handling);
  final select = take(_selecting);
  final make = submenu(
    _making,
    key: const Key('menu-new'),
    icon: Icons.note_add_outlined,
    label: AppStrings.actionNew,
  );
  final copy = submenu(
    _copying,
    key: const Key('menu-copy'),
    icon: Icons.content_copy_outlined,
    label: AppStrings.cheatsheetCopy,
  );
  final leave = take(_leaving);
  final rest = [for (final entry in entries.values) RowMenuAction(entry)];
  return [
    create,
    open,
    handle,
    rest,
    [?make, ?copy, ...leave],
    select,
  ].where((group) => group.isNotEmpty).toList();
}

/// The key that runs [value] on the tree's row, as a person reads it, or null.
String? rowMenuKeys(String value) => switch (value) {
  'newtab' => describeActivator(
    SingleActivator(
      LogicalKeyboardKey.enter,
      control: !platformModifierIsMeta,
      meta: platformModifierIsMeta,
    ),
  ),
  'rename' => 'F2',
  'delete' => keyName(LogicalKeyboardKey.delete),
  _ => null,
};

/// The desktop's right-click menu (T-PP-20): the same actions at the
/// cursor instead of in a sheet. Resolves to the chosen action, or null.
///
/// No header here: the menu opens on the row with the cursor still on
/// it, so there is nothing to say about which row it belongs to. The
/// sheet covers the tree, and has to say it.
Future<String?> showRowMenuAt(
  BuildContext context, {
  required Note note,
  required bool isQuickNote,
  required Offset position,
  bool offersNewTab = false,
  bool offersRecognize = false,
  bool offersSelect = false,
  bool offersDeselect = false,
  bool offersProject = false,
  Features features = const Features(),
}) {
  final groups = rowMenuGroups(
    note,
    isQuickNote: isQuickNote,
    offersNewTab: offersNewTab,
    offersRecognize: offersRecognize,
    offersSelect: offersSelect,
    offersDeselect: offersDeselect,
    offersProject: offersProject,
    features: features,
  );
  if (!pointerDense(Theme.of(context))) {
    return showRowMenuEntriesAt(context, position: position, groups: groups);
  }
  final overlay = Overlay.of(context).context.findRenderObject()! as RenderBox;
  final error = Theme.of(context).colorScheme.error;
  return showMenu<String>(
    context: context,
    position: RelativeRect.fromRect(
      position & const Size(1, 1),
      Offset.zero & overlay.size,
    ),
    items: [
      for (final (index, group) in pointerRowGroups(groups).indexed) ...[
        if (index > 0) menuDivider(context),
        for (final row in group)
          switch (row) {
            RowMenuAction(:final entry) => menuItem<String>(
              context,
              key: entry.key,
              value: entry.value,
              child: _ActionRow(
                entry: entry,
                keys: rowMenuKeys(entry.value),
                color: entry.destructive ? error : null,
              ),
            ),
            RowMenuSubmenu() => _SubmenuEntry(submenu: row),
          },
      ],
    ],
  );
}

/// An entry's row, its key at the end in the menus' quiet style.
final class _ActionRow extends StatelessWidget {
  const new({required this.entry, this.keys, this.color});

  final RowMenuEntry entry;
  final String? keys;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final row = MenuRow(icon: entry.icon, label: entry.label, color: color);
    final keys = this.keys;
    if (keys == null) return row;
    final theme = Theme.of(context);
    return Row(
      children: [
        Expanded(child: row),
        const SizedBox(width: 24),
        Text(
          keys,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

/// A submenu's row in the popup menu: Flutter's own submenu, whose entries
/// close the popup with their action.
final class _SubmenuEntry extends PopupMenuEntry<String> {
  const new({required this.submenu});

  final RowMenuSubmenu submenu;

  @override
  double get height => pointerDenseItemHeight;

  @override
  bool represents(String? value) => false;

  @override
  State<_SubmenuEntry> createState() => _SubmenuEntryState();
}

final class _SubmenuEntryState extends State<_SubmenuEntry> {
  @override
  Widget build(BuildContext context) {
    final submenu = widget.submenu;
    return SubmenuButton(
      key: submenu.key,
      leadingIcon: Icon(submenu.icon),
      menuChildren: [
        for (final entry in submenu.entries)
          MenuItemButton(
            key: entry.key,
            leadingIcon: Icon(entry.icon),
            onPressed: () => Navigator.of(context).pop(entry.value),
            child: Text(entry.label),
          ),
      ],
      child: Text(submenu.label),
    );
  }
}

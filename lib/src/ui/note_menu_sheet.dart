/// The open note's ⋮ menu on a phone: a sheet, where a menu that grows from
/// the top corner is a screen tall and out of the thumb's reach.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/ui/action_sheet.dart';
import 'package:niman/src/ui/note_menu.dart';
import 'package:niman/src/ui/sheet_quick_actions.dart';
import 'package:niman/src/ui/strings.dart';

/// What is around the note, over the rows: the four places a reader goes to
/// from it.
const List<NoteMenuAction> _quick = [
  NoteMenuAction.outline,
  NoteMenuAction.tags,
  NoteMenuAction.links,
  NoteMenuAction.tasks,
];

/// Shows [groups] and answers with the action picked, or null. The last group
/// stays in sight under the others, which scroll.
Future<NoteMenuAction?> showNoteMenuSheet(
  BuildContext context,
  List<List<NoteMenuEntry>> groups,
) {
  final quick = [
    for (final group in groups)
      for (final entry in group)
        if (_quick.contains(entry.action)) entry,
  ];
  final rows = [
    for (final group in groups.take(groups.length - 1))
      [
        for (final entry in group)
          if (!quick.contains(entry)) entry,
      ],
  ].where((group) => group.isNotEmpty);
  return showActionSheet<NoteMenuAction>(
    context,
    sheetKey: const Key('note-menu-sheet'),
    items: (context) => [
      if (quick.isNotEmpty)
        SheetQuickActions(
          children: [
            for (final entry in quick)
              SheetQuickAction(
                key: entry.key,
                icon: entry.icon,
                // The note is the one open: the short name says enough.
                label: entry.action == NoteMenuAction.tasks
                    ? AppStrings.todoTitle
                    : entry.label,
                onTap: () => Navigator.pop(context, entry.action),
              ),
          ],
        ),
      for (final (index, group) in rows.indexed) ...[
        if (index > 0) const Divider(height: 1, indent: 16, endIndent: 16),
        for (final entry in group) _tile(context, entry),
      ],
    ],
    footer: (context) => [
      const Divider(height: 1, indent: 16, endIndent: 16),
      for (final entry in groups.last) _tile(context, entry),
    ],
  );
}

Widget _tile(BuildContext context, NoteMenuEntry entry) {
  final error = entry.destructive ? Theme.of(context).colorScheme.error : null;
  return ListTile(
    key: entry.key,
    leading: Icon(entry.icon),
    title: Text(entry.label),
    enabled: entry.enabled,
    iconColor: error,
    textColor: error,
    onTap: () => Navigator.pop(context, entry.action),
  );
}

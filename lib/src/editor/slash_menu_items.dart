/// What the `/` menu lists (#1465): the Paragraph and Insert groups of the
/// editor's context menu, so that an insert added there is here too.
library;

import 'package:niman/src/editor/context_menu_items.dart';
import 'package:niman/src/search/index_fold.dart';

/// The actions of [menu] a `/` at the start of a line offers, in the order
/// listed: what shapes the line, what is inserted, then the smaller headings.
///
/// Left out are what cannot run now, and Body, which an empty line already is.
List<ContextMenuAction> slashMenuItems(ContextMenuPart menu) {
  final items = [
    for (final id in const ['menu-paragraph', 'menu-insert'])
      for (final section in menu)
        for (final group in section.whereType<ContextMenuGroup>())
          if (group.id == id)
            for (final actions in group.sections)
              for (final action in actions)
                if (action.onPressed != null && action.id != 'menu-body')
                  action,
  ];
  bool small(ContextMenuAction action) => const {
    'menu-heading-4',
    'menu-heading-5',
    'menu-heading-6',
  }.contains(action.id);
  return [...items.where((action) => !small(action)), ...items.where(small)];
}

/// The [items] that match [query], capitals and accents aside: first those
/// whose name starts with it, then those that hold it, then those whose id
/// does — English whatever the app's language, for who has `/table` in the
/// fingers.
List<ContextMenuAction> matchSlashItems(
  List<ContextMenuAction> items,
  String query,
) {
  if (query.isEmpty) return items;
  final wanted = foldForIndex(query);
  int? rank(ContextMenuAction action) {
    final name = foldForIndex(action.label);
    if (name.startsWith(wanted)) return 0;
    if (name.contains(wanted)) return 1;
    final id = action.id.replaceFirst('menu-', '').replaceAll('-', ' ');
    return id.contains(wanted) ? 2 : null;
  }

  return [
    for (var wantedRank = 0; wantedRank < 3; wantedRank++)
      for (final action in items)
        if (rank(action) == wantedRank) action,
  ];
}

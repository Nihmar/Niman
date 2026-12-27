/// What a comic's row does not carry in a button, as a sheet from its "more"
/// button (#1420): the comic's less used verbs.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/ui/action_sheet.dart';
import 'package:niman/src/ui/pointer_density.dart';
import 'package:niman/src/ui/reader_incognito.dart';
import 'package:niman/src/ui/strings.dart';

/// One verb of the comic sheet, in the order the sheet lists them.
enum ComicAction {
  /// Lists the comic's bookmarks (#1574).
  bookmarks(Icons.bookmarks_outlined, 0),

  /// Annotates the page in view (#1420).
  annotate(Icons.edit_note, 0),

  /// Reads the text of the page being read (#1479).
  recognize(Icons.document_scanner_outlined, 0),

  /// Opens the sheet that sets how the comics look and read.
  look(Icons.tune, 0),

  /// Copies a link to the page being read (#282).
  copyLink(Icons.link, 0),

  /// Reads the comic in incognito.
  incognito(incognitoIcon, 1),

  /// Reads it normally again.
  incognitoOff(incognitoOnIcon, 1),

  /// Hands the comic to the system's application.
  openOutside(Icons.open_in_new, 2);

  new(this.icon, this.group);

  /// The icon before the verb.
  final IconData icon;

  /// The verbs of one group sit together, a line between the groups.
  final int group;

  /// The verb's name.
  String get label => switch (this) {
    ComicAction.bookmarks => AppStrings.bookmarks,
    ComicAction.annotate => AppStrings.annotateAction,
    ComicAction.recognize => AppStrings.ocrRecognizeAction,
    ComicAction.look => AppStrings.comicLookTitle,
    ComicAction.copyLink => AppStrings.copyPlaceLink,
    ComicAction.incognito => AppStrings.incognitoRead,
    ComicAction.incognitoOff => AppStrings.incognitoStop,
    ComicAction.openOutside => AppStrings.openInDefaultApp,
  };
}

/// Shows the verbs of the comic called [name]; resolves to the one picked, or
/// null when the sheet was dismissed.
///
/// Every verb in [listed] is shown, and one not in [enabled] is greyed
/// rather than left out, so a row does not move under a thumb. A pointer's
/// menu grows from [anchor], the button that opened it.
Future<ComicAction?> showComicSheet(
  BuildContext context, {
  required String name,
  required Set<ComicAction> listed,
  required Set<ComicAction> enabled,
  Rect? anchor,
}) {
  return showActionSheet<ComicAction>(
    context,
    sheetKey: const Key('comic-sheet'),
    anchor: anchor,
    items: (context) {
      final shown = [
        for (final action in ComicAction.values)
          if (listed.contains(action)) action,
      ];
      return [
        // The menu on a desktop grows from the comic's own row, which names
        // it; the sheet covers the comic, and has to.
        if (thumbDense(Theme.of(context))) _ComicHeader(name: name),
        for (final (index, action) in shown.indexed) ...[
          if (index > 0 && shown[index - 1].group != action.group)
            const Divider(height: 1, indent: 16, endIndent: 16),
          ListTile(
            key: Key('comic-${action.name}'),
            enabled: enabled.contains(action),
            leading: Icon(action.icon),
            title: Text(action.label),
            onTap: enabled.contains(action)
                ? () => Navigator.of(context).pop(action)
                : null,
          ),
        ],
      ];
    },
  );
}

/// What the sheet acts on: the comic's icon and name.
final class _ComicHeader extends StatelessWidget {
  const new({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      key: const Key('comic-sheet-header'),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      child: Row(
        children: [
          Icon(
            Icons.auto_stories_outlined,
            color: theme.colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleMedium,
            ),
          ),
        ],
      ),
    );
  }
}

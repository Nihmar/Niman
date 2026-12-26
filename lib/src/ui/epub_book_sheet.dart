/// What a book's row does not carry in a button, as a sheet from its "more"
/// button: the book's less used verbs.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/ui/action_sheet.dart';
import 'package:niman/src/ui/pointer_density.dart';
import 'package:niman/src/ui/reader_incognito.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:path/path.dart' as p;

/// One verb of the book sheet, in the order the sheet lists them.
enum EpubBookAction {
  /// Finds words in the book (#1498).
  find(Icons.search, 0),

  /// Reads the book aloud (#1276).
  readAloud(Icons.record_voice_over_outlined, 0),

  /// Annotates the paragraph being read (#284).
  annotate(Icons.edit_note, 0),

  /// Opens the sheet that sets how the books look.
  look(Icons.format_size, 0),

  /// Reads the book in incognito.
  incognito(incognitoIcon, 1),

  /// Reads it normally again.
  incognitoOff(incognitoOnIcon, 1),

  /// Copies a link to the place being read (#282).
  copyLink(Icons.link, 1),

  /// Gathers the book's highlights and annotations (#1474).
  gather(Icons.format_quote_outlined, 1),

  /// Converts the book into notes (#1138).
  convert(Icons.note_add_outlined, 1),

  /// Edits the book's text (#1535).
  edit(Icons.edit_outlined, 2),

  /// Edits what the book says of itself (#1538).
  details(Icons.list_alt_outlined, 2),

  /// Sets the book's cover (#1538).
  cover(Icons.image_outlined, 2),

  /// Hands the book to the system's application.
  openOutside(Icons.open_in_new, 3);

  new(this.icon, this.group);

  /// The icon before the verb.
  final IconData icon;

  /// The verbs of one group sit together, a line between the groups.
  final int group;

  /// The verb's name.
  String get label => switch (this) {
    EpubBookAction.find => AppStrings.editorFindHint,
    EpubBookAction.readAloud => AppStrings.readAloud,
    EpubBookAction.annotate => AppStrings.annotateAction,
    EpubBookAction.look => AppStrings.epubLookTitle,
    EpubBookAction.incognito => AppStrings.incognitoRead,
    EpubBookAction.incognitoOff => AppStrings.incognitoStop,
    EpubBookAction.copyLink => AppStrings.copyPlaceLink,
    EpubBookAction.gather => AppStrings.gatherHighlightsAction,
    EpubBookAction.convert => AppStrings.convertCommand,
    EpubBookAction.edit => AppStrings.epubEditAction,
    EpubBookAction.details => AppStrings.epubDetailsMenu,
    EpubBookAction.cover => AppStrings.epubCoverMenu,
    EpubBookAction.openOutside => AppStrings.openInDefaultApp,
  };
}

/// Shows the verbs of the book at [path]; resolves to the one picked, or
/// null when the sheet was dismissed.
///
/// Every verb in [listed] is shown, and one not in [enabled] is greyed
/// rather than left out: a book still being read, or a file outside a
/// library, does not make a row come and go. A pointer's menu grows from
/// [anchor], the button that opened it. A greyed verb says why, from
/// [reasons], under its name and in a tooltip.
Future<EpubBookAction?> showEpubBookSheet(
  BuildContext context, {
  required String path,
  required Set<EpubBookAction> listed,
  required Set<EpubBookAction> enabled,
  Map<EpubBookAction, String> reasons = const {},
  Rect? anchor,
}) {
  return showActionSheet<EpubBookAction>(
    context,
    sheetKey: const Key('epub-book-sheet'),
    anchor: anchor,
    items: (context) {
      final shown = [
        for (final action in EpubBookAction.values)
          if (listed.contains(action)) action,
      ];
      return [
        // The menu on a desktop grows from the book's own row, which
        // names it; the sheet covers the book, and has to.
        if (thumbDense(Theme.of(context))) _BookHeader(name: p.basename(path)),
        for (final (index, action) in shown.indexed) ...[
          if (index > 0 && shown[index - 1].group != action.group)
            const Divider(height: 1, indent: 16, endIndent: 16),
          Tooltip(
            message: enabled.contains(action) ? '' : reasons[action] ?? '',
            child: ListTile(
              key: Key('epub-book-${action.name}'),
              enabled: enabled.contains(action),
              leading: Icon(action.icon),
              title: Text(action.label),
              subtitle: !enabled.contains(action) && reasons[action] != null
                  ? Text(reasons[action]!)
                  : null,
              onTap: enabled.contains(action)
                  ? () => Navigator.of(context).pop(action)
                  : null,
            ),
          ),
        ],
      ];
    },
  );
}

/// What the sheet acts on: the book's icon and name.
final class _BookHeader extends StatelessWidget {
  const new({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      key: const Key('epub-book-sheet-header'),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      child: Row(
        children: [
          Icon(
            Icons.menu_book_outlined,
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

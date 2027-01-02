/// The tree row's context menu (issue #100, split out of `shell.dart`):
/// what a long press on a phone and a right click on the desktop offer
/// for one row, and nothing about what the choice then does.
///
/// The two presentations read one list of entries, which is the point:
/// the sheet and the cursor menu cannot drift apart. Each resolves to
/// the chosen action's name, or null — the shell runs it.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:niman/src/convert/convert_source.dart' show convertKindOf;
import 'package:niman/src/core/files.dart';
import 'package:niman/src/core/settings/features.dart';
import 'package:niman/src/core/settings/library_features.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/ui/action_sheet.dart';
import 'package:niman/src/ui/attachment_view.dart';
import 'package:niman/src/ui/create_kinds.dart';
import 'package:niman/src/ui/file_icon.dart';
import 'package:niman/src/ui/file_tree_context.dart';
import 'package:niman/src/ui/menu_row.dart';
import 'package:niman/src/ui/ocr/ocr_file_actions.dart';
import 'package:niman/src/ui/palette/command_features.dart';
import 'package:niman/src/ui/pointer_density.dart';
import 'package:niman/src/ui/pointer_menu.dart';
import 'package:niman/src/ui/reader_incognito.dart';
import 'package:niman/src/ui/sheet_quick_actions.dart';
import 'package:niman/src/ui/strings.dart';

/// One entry of the tree-row menu.
typedef RowMenuEntry = ({
  Key key,
  IconData icon,
  String label,
  String value,
  bool destructive,
});

/// [kind]'s entry, its key [prefix]ed by the menu it sits in: the one
/// builder both menus read (#1013).
RowMenuEntry _kindEntry(CreateKind kind, String prefix) => (
  key: Key('$prefix-${kind.keySuffix}'),
  icon: kind.icon,
  label: kind.label(),
  value: kind.value,
  destructive: false,
);

/// The action a folder's *Search in this folder* resolves to (#1462).
const String searchInFolderAction = 'searchfolder';

/// The action *Make this folder a project* resolves to (#1590).
const String makeProjectAction = 'makeproject';

/// The action *Read in incognito* resolves to.
const String readIncognitoAction = 'incognito';

/// The action *Select* resolves to (#1549): the row is marked and the
/// selection starts.
const String selectRowAction = 'select';

/// The action *Select all files in folder* resolves to: the folder's files
/// are marked and the selection starts.
const String selectAllInFolderAction = 'selectallfolder';

/// The action *Deselect files in folder* resolves to: the folder's marked
/// files are let go of, and no other mark.
const String deselectInFolderAction = 'deselectfolder';

/// The phone's long-press sheet (T-UI-05): the note actions, scoped to
/// the pressed row. Resolves to the chosen action, or null. A pointer's
/// menu grows from [anchor], the row held.
Future<String?> showRowMenuSheet(
  BuildContext context, {
  required Note note,
  required bool isQuickNote,
  bool offersRecognize = false,
  bool offersSelect = false,
  bool offersDeselect = false,
  bool offersProject = false,
  Features features = const Features(),
  Rect? anchor,
}) {
  final groups = rowMenuGroups(
    note,
    isQuickNote: isQuickNote,
    offersRecognize: offersRecognize,
    offersSelect: offersSelect,
    offersDeselect: offersDeselect,
    offersProject: offersProject,
    features: features,
  );
  // A phone's sheet has what it is opened for most over the rows, and Delete
  // under them, in sight however long they are. A pointer's menu is the
  // groups as they come.
  final quick = pointerDense(Theme.of(context))
      ? const <RowMenuEntry>[]
      : _quickEntries(groups, note);
  final rows = [
    for (final group in groups.take(groups.length - 1))
      [
        for (final entry in group)
          if (!quick.contains(entry)) entry,
      ],
  ].where((group) => group.isNotEmpty);
  return showActionSheet<String>(
    context,
    anchor: anchor,
    items: (context) => [
      RowMenuHeader(note: note),
      if (quick.isNotEmpty)
        SheetQuickActions(
          children: [
            for (final entry in quick)
              SheetQuickAction(
                key: entry.key,
                icon: entry.icon,
                label: entry.label,
                onTap: () => Navigator.pop(context, entry.value),
              ),
          ],
        ),
      for (final (index, group) in rows.indexed) ...[
        if (index > 0) const _GroupDivider(),
        for (final entry in group) _entryTile(context, entry),
      ],
    ],
    footer: (context) => [
      const _GroupDivider(),
      for (final entry in groups.last) _entryTile(context, entry),
    ],
  );
}

/// The entries of [groups] a phone's sheet has over its rows: Select, the pin
/// — a new note in a folder, a copy of a file with no pin — Rename and Move.
List<RowMenuEntry> _quickEntries(List<List<RowMenuEntry>> groups, Note note) {
  final entries = {
    for (final group in groups)
      for (final entry in group) entry.value: entry,
  };
  return [
    ?entries[selectRowAction],
    ?(note.isDir ? entries['note'] : entries['pin'] ?? entries['duplicate']),
    ?entries['rename'],
    ?entries['move'],
  ];
}

/// The line between two groups of the sheet.
final class _GroupDivider extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) =>
      const Divider(height: 1, indent: 16, endIndent: 16);
}

/// One entry of the sheet as a row, which answers with its action.
Widget _entryTile(BuildContext context, RowMenuEntry entry) {
  final error = entry.destructive ? Theme.of(context).colorScheme.error : null;
  return ListTile(
    key: entry.key,
    leading: Icon(entry.icon),
    title: Text(entry.label),
    iconColor: error,
    textColor: error,
    onTap: () => Navigator.pop(context, entry.value),
  );
}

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
  return _showEntriesAt(
    context,
    position: position,
    groups: rowMenuGroups(
      note,
      isQuickNote: isQuickNote,
      offersNewTab: offersNewTab,
      offersRecognize: offersRecognize,
      offersSelect: offersSelect,
      offersDeselect: offersDeselect,
      offersProject: offersProject,
      features: features,
    ),
  );
}

/// The right-click menu on the tree's empty space: what can be made at the
/// library's root. Resolves to `note`, `template`, `audio`, `slides`,
/// `flashcards` or `folder`, or null.
///
/// With [here] given — the folder the grid shows (#727) — "here" means
/// that folder, and the caller creates inside it: the Convert entry is the
/// folder's rather than the library's, and resolves to `convertfolder`
/// instead of `convertlibrary`.
Future<String?> showTreeBackgroundMenuAt(
  BuildContext context, {
  required Offset position,
  String? here,
  Features features = const Features(),
}) => _showEntriesAt(
  context,
  position: position,
  groups: <List<RowMenuEntry>>[
    <RowMenuEntry>[
      (
        key: const Key('tree-menu-new-note'),
        icon: Icons.note_add_outlined,
        label: AppStrings.newNoteHere,
        value: 'note',
        destructive: false,
      ),
      if (features.isOn(LibraryFeature.templates))
        (
          key: const Key('tree-menu-new-from-template'),
          icon: Icons.file_copy_outlined,
          label: AppStrings.newFromTemplateHere,
          value: 'template',
          destructive: false,
        ),
      for (final kind in createKinds)
        if (commandFeatureOn(kind.command, features))
          _kindEntry(kind, 'tree-menu'),
      (
        key: const Key('tree-menu-new-folder'),
        icon: Icons.create_new_folder_outlined,
        label: AppStrings.newFolderHere,
        value: 'folder',
        destructive: false,
      ),
      if (here != null && features.isOn(LibraryFeature.search))
        (
          key: const Key('tree-menu-search-folder'),
          icon: Icons.search,
          label: AppStrings.searchInFolderAction,
          value: searchInFolderAction,
          destructive: false,
        ),
      (
        key: const Key('tree-menu-convert'),
        icon: Icons.transform_outlined,
        label: here == null
            ? AppStrings.convertLibraryCommand
            : AppStrings.convertCommand,
        value: here == null ? 'convertlibrary' : 'convertfolder',
        destructive: false,
      ),
    ],
  ],
);

/// [groups] as a menu at [position], a divider between groups.
///
/// The rows are the app's menu rows (`pointer_menu.dart`): a pointer's
/// compact ones (#296), a phone's touch-sized ones.
Future<String?> _showEntriesAt(
  BuildContext context, {
  required Offset position,
  required List<List<RowMenuEntry>> groups,
}) {
  final overlay = Overlay.of(context).context.findRenderObject()! as RenderBox;
  final error = Theme.of(context).colorScheme.error;
  return showMenu<String>(
    context: context,
    position: RelativeRect.fromRect(
      position & const Size(1, 1),
      Offset.zero & overlay.size,
    ),
    items: [
      for (final (index, group) in groups.indexed) ...[
        if (index > 0) menuDivider(context),
        for (final entry in group)
          menuItem<String>(
            context,
            key: entry.key,
            value: entry.value,
            child: MenuRow(
              icon: entry.icon,
              label: entry.label,
              color: entry.destructive ? error : null,
            ),
          ),
      ],
    ],
  );
}

/// What the menu acts on: the row's icon, its name, and the folder it
/// sits in.
///
/// The sheet rises over the tree and the pressed row carries no mark, so
/// without this the menu is a list of verbs with no subject — and a long
/// press that landed one row off looks exactly like one that landed
/// right.
final class RowMenuHeader extends StatelessWidget {
  /// Creates the header for [note].
  const new({required this.note, super.key});

  /// The row the menu was opened from.
  final Note note;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final parent = parentOf(note.path);
    return Padding(
      key: const Key('row-menu-header'),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      child: Row(
        children: [
          Icon(
            note.isDir ? Icons.folder_outlined : fileIconFor(note.name),
            color: theme.colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  note.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium,
                ),
                Text(
                  parent.isEmpty ? AppStrings.libraryRoot : parent,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The entries for [note], in groups, shared by both presentations.
///
/// The groups say what the entries are *about* — what this note is, what
/// the file is, what to make near it — and leave the one that destroys
/// it alone at the bottom, where a thumb reaching for the row above it
/// does not land by accident.
///
/// Creating comes first on a folder and last on a note, because "here"
/// means two different things: inside the folder, which is most of why
/// its menu is opened at all, or merely beside the note, which is the
/// afterthought it looks like.
///
/// [offersNewTab] adds Open in new tab first, where tabs exist (#23).
/// [offersSelect] puts **Select** first, alone in a group (#1549): the tree's
/// rows and the grid's tiles start the selection with it, a pinned note's
/// copy does not. [offersDeselect] adds a folder's way back from *Select all
/// files in folder*, where it has marked files; [offersProject] the way to
/// make a folder a project (#1590). An entry whose feature is off
/// in [features] is left out (#1109).
List<List<RowMenuEntry>> rowMenuGroups(
  Note note, {
  required bool isQuickNote,
  bool offersNewTab = false,
  bool offersRecognize = false,
  bool offersSelect = false,
  bool offersDeselect = false,
  bool offersProject = false,
  Features features = const Features(),
}) {
  final parts = _rowMenuParts(
    note,
    isQuickNote: isQuickNote,
    offersNewTab: offersNewTab,
    offersRecognize: offersRecognize,
    features: features,
  );
  return [
    if (offersSelect)
      [
        (
          key: const Key('menu-select'),
          icon: Icons.check_box_outlined,
          label: AppStrings.selectRowAction,
          value: selectRowAction,
          destructive: false,
        ),
        if (note.isDir)
          (
            key: const Key('menu-select-all-folder'),
            icon: Icons.select_all,
            label: AppStrings.selectAllInFolderAction,
            value: selectAllInFolderAction,
            destructive: false,
          ),
        if (note.isDir && offersDeselect)
          (
            key: const Key('menu-deselect-folder'),
            icon: Icons.deselect,
            label: AppStrings.deselectInFolderAction,
            value: deselectInFolderAction,
            destructive: false,
          ),
      ],
    if (note.isDir) parts.create,
    if (offersProject)
      [
        (
          key: const Key('menu-make-project'),
          icon: Icons.account_tree_outlined,
          label: AppStrings.projectMakeFolder,
          value: makeProjectAction,
          destructive: false,
        ),
      ],
    if (parts.roles.isNotEmpty) parts.roles,
    parts.file,
    if (!note.isDir) parts.create,
    parts.destroy,
  ];
}

/// The entries of the actions on a note that every menu about a note shares
/// (#1454), in groups: what the note is, what the file is, and — alone at
/// the bottom — the one that destroys it.
///
/// The tree row's menu is this list and, besides, what makes something new
/// beside the row and a new tab; a tab's and a search hit's menus read it
/// as it is, each adding what only its place has — *Reveal in tree* and
/// *Reopen closed tab*, the ways to open a hit, *Replace in this note…* —
/// and leaving out what its place makes no sense of: nothing here opens the
/// note in a tab or beside, nor creates, for the tab *is* the open note and
/// a hit is found to be opened by its own entries.
List<List<RowMenuEntry>> noteMenuGroups(
  Note note, {
  required bool isQuickNote,
  bool offersRecognize = false,
  Features features = const Features(),
}) {
  final parts = _rowMenuParts(
    note,
    isQuickNote: isQuickNote,
    offersNewTab: false,
    offersRecognize: offersRecognize,
    features: features,
  );
  return [if (parts.roles.isNotEmpty) parts.roles, parts.file, parts.destroy];
}

/// The four lists the menus are made of: what makes something new, what the
/// note is, what the file is, and what destroys it.
typedef _RowMenuParts = ({
  List<RowMenuEntry> create,
  List<RowMenuEntry> roles,
  List<RowMenuEntry> file,
  List<RowMenuEntry> destroy,
});

_RowMenuParts _rowMenuParts(
  Note note, {
  required bool isQuickNote,
  required bool offersNewTab,
  required bool offersRecognize,
  required Features features,
}) {
  // "Here" is the folder the row is, or the folder the note sits in —
  // two different places, and on a note the word was doing the reader no
  // favours. The note's entries say which folder they mean.
  final create = <RowMenuEntry>[
    (
      key: const Key('menu-new-note'),
      icon: Icons.note_add_outlined,
      label: note.isDir ? AppStrings.newNoteHere : AppStrings.newNoteSameFolder,
      value: 'note',
      destructive: false,
    ),
    if (features.isOn(LibraryFeature.templates))
      (
        key: const Key('menu-new-from-template'),
        icon: Icons.file_copy_outlined,
        label: note.isDir
            ? AppStrings.newFromTemplateHere
            : AppStrings.newFromTemplateSameFolder,
        value: 'template',
        destructive: false,
      ),
    // The kinds whose folder is the choice, created here (#997): a voice
    // note, slides, a deck. A list note is left out — it is bound to the
    // list folder — and so are the journal and the capture, each bound to
    // a folder of its own.
    if (note.isDir)
      for (final kind in createKinds)
        if (commandFeatureOn(kind.command, features)) _kindEntry(kind, 'menu'),
    if (note.isDir)
      (
        key: const Key('menu-new-folder'),
        icon: Icons.create_new_folder_outlined,
        label: AppStrings.newFolderHere,
        value: 'folder',
        destructive: false,
      ),
  ];

  // What this note is: the roles it can be given, and its own past; and for
  // a folder, what is looked for in it.
  final roles = <RowMenuEntry>[
    if (note.isDir && features.isOn(LibraryFeature.search))
      (
        key: const Key('menu-search-folder'),
        icon: Icons.search,
        label: AppStrings.searchInFolderAction,
        value: searchInFolderAction,
        destructive: false,
      ),
    if (!note.isDir && features.isOn(LibraryFeature.quickNote))
      (
        key: const Key('menu-quick-note'),
        icon: isQuickNote ? Icons.sticky_note_2 : Icons.sticky_note_2_outlined,
        label: isQuickNote
            ? AppStrings.currentQuickNote
            : AppStrings.setAsQuickNote,
        value: 'quicknote',
        destructive: false,
      ),
    // Any note, folders excluded: the next placed note widget adopts
    // the pin (issue 6). Android's alone: an Apple widget chooses its note
    // itself, and Linux and Windows have none.
    if (!note.isDir &&
        defaultTargetPlatform == TargetPlatform.android &&
        features.isOn(LibraryFeature.widgets))
      (
        key: const Key('menu-pin-widget'),
        icon: Icons.widgets_outlined,
        label: AppStrings.pinToWidget,
        value: 'pinwidget',
        destructive: false,
      ),
    // Markdown only: the pin is a frontmatter key, and a
    // `todo.txt` has no frontmatter to put it in. An already
    // pinned row keeps the entry whatever it is, so a pin
    // written before this rule can still be taken back off.
    if (!note.isDir && (isMarkdownNote(note.name) || note.pinned))
      (
        key: const Key('menu-pin'),
        icon: note.pinned ? Icons.push_pin : Icons.push_pin_outlined,
        label: note.pinned ? AppStrings.actionUnpin : AppStrings.actionPin,
        value: 'pin',
        destructive: false,
      ),
    if (!note.isDir)
      (
        key: const Key('menu-history'),
        icon: Icons.history,
        label: AppStrings.noteHistoryTitle,
        value: 'history',
        destructive: false,
      ),
  ];

  // What the file is: what it is called, where it lives, and — on the
  // desktop — the ways out of Niman, and a tab of its own.
  final file = <RowMenuEntry>[
    // A folder, a note, a book, a web page: what Convert can make something
    // of. A picture or a PDF row has nothing to become (#1548).
    if (note.isDir || convertKindOf(note.name) != null)
      (
        key: const Key('menu-convert'),
        icon: Icons.transform_outlined,
        label: AppStrings.convertCommand,
        value: 'convert',
        destructive: false,
      ),
    // A scan or a picture: its text into a note beside it (#594).
    if (!note.isDir && offersRecognize && isRecognizableFile(note.name))
      (
        key: const Key('menu-recognize'),
        icon: Icons.document_scanner_outlined,
        label: AppStrings.ocrRecognizeAction,
        value: 'recognize',
        destructive: false,
      ),
    if (!note.isDir && offersNewTab)
      (
        key: const Key('menu-open-new-tab'),
        icon: Icons.tab_outlined,
        label: AppStrings.openInNewTab,
        value: 'newtab',
        destructive: false,
      ),
    if (!note.isDir && offersNewTab)
      (
        key: const Key('menu-open-beside'),
        icon: Icons.vertical_split_outlined,
        label: AppStrings.openBeside,
        value: 'beside',
        destructive: false,
      ),
    if (!note.isDir && isReadFile(note.name, features))
      (
        key: const Key('menu-incognito'),
        icon: incognitoIcon,
        label: AppStrings.incognitoRead,
        value: readIncognitoAction,
        destructive: false,
      ),
    // A note is also a file (issue #76), and a folder too (#1449). The file
    // manager is the desktops': Android has no file manager to select a path
    // in, so that entry stays off there rather than being shown and then
    // failing. The default app is on Android too (#1109).
    if (supportsTreeContextActions)
      (
        key: const Key('menu-open-file-manager'),
        icon: Icons.folder_open_outlined,
        label: AppStrings.openInFileManager,
        value: 'reveal',
        destructive: false,
      ),
    // A folder opens in the file manager, on the desktops only (#1453).
    if (note.isDir ? supportsOpenFolder : supportsOpenInDefaultApp)
      (
        key: const Key('menu-open-default-app'),
        icon: Icons.open_in_new,
        label: AppStrings.openInDefaultApp,
        value: 'openexternal',
        destructive: false,
      ),
    // Where the row is, to paste elsewhere (#1451): its path, and for a
    // note the wikilink that names it.
    (
      key: const Key('menu-copy-path'),
      icon: Icons.content_copy_outlined,
      label: AppStrings.copyPathAction,
      value: 'copypath',
      destructive: false,
    ),
    if (!note.isDir && isMarkdownNote(note.name))
      (
        key: const Key('menu-copy-wikilink'),
        icon: Icons.link_outlined,
        label: AppStrings.copyAsWikilinkAction,
        value: 'copywikilink',
        destructive: false,
      ),
    (
      key: const Key('menu-rename'),
      icon: Icons.edit_outlined,
      label: AppStrings.actionRename,
      value: 'rename',
      destructive: false,
    ),
    (
      key: const Key('menu-move'),
      icon: Icons.drive_folder_upload_outlined,
      label: AppStrings.actionMove,
      value: 'move',
      destructive: false,
    ),
    // A file only: a folder holds a tree of its own, and the action copies
    // one thing (#1100).
    if (!note.isDir)
      (
        key: const Key('menu-duplicate'),
        icon: Icons.copy_all_outlined,
        label: AppStrings.actionDuplicate,
        value: 'duplicate',
        destructive: false,
      ),
  ];

  final destroy = <RowMenuEntry>[
    (
      key: const Key('menu-delete'),
      icon: Icons.delete_outline,
      label: AppStrings.actionDelete,
      value: 'delete',
      destructive: true,
    ),
  ];

  return (create: create, roles: roles, file: file, destroy: destroy);
}

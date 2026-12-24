/// The library's menu, the rail's first item: the library's name and
/// path, its sync, what comes in and goes out of it, the other libraries and
/// the ways out of this one. A popover of the rail, where the library window
/// used to open: a tap on a library in it switches to it.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/db/app_database.dart';
import 'package:niman/src/sync/sync_service.dart';
import 'package:niman/src/ui/rail/known_libraries_cache.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/sync/sync_labels.dart';

/// What a row of the library menu asks for.
enum LibraryMenuAction {
  /// Syncs now.
  syncNow,

  /// Opens the sync panel, where what needs a look is.
  syncDetails,

  /// Opens the attachment manager (#1580).
  attachments,

  /// Imports a folder from outside the library.
  importFolder,

  /// Converts a book.
  convertBook,

  /// Converts a saved web page.
  convertPage,

  /// Converts the whole library.
  convertLibrary,

  /// Switches to another known library: the choice's path.
  switchTo,

  /// Opens the library window: to open a folder or create a library.
  openOrCreate,

  /// Closes the library, back to the opening screen.
  closeLibrary,
}

/// One row's choice: the action, and for a switch the path of the library.
typedef LibraryMenuChoice = ({LibraryMenuAction action, String? path});

/// What part of the menu a [LibraryMenuBody] draws: the rail's popover has
/// all of it, and the phone's More sheet asks for the two parts it holds
/// behind rows of its own.
enum LibraryMenuPart {
  /// The whole menu.
  all,

  /// The import and the conversions.
  tools,

  /// The other libraries, and the ways to open another or close this one.
  libraries,
}

/// The menu's rows, keyed `library-menu-*`.
final class LibraryMenuBody extends StatelessWidget {
  /// The menu of the library called [name] at [root]; [offered] are the
  /// import and conversion rows to show, of [part].
  const new({
    required this.name,
    required this.root,
    required this.sync,
    required this.known,
    required this.offered,
    this.part = LibraryMenuPart.all,
    super.key,
  });

  /// The rows to draw.
  final LibraryMenuPart part;

  /// The open library's name.
  final String name;

  /// Its folder, which is not listed among the others.
  final String? root;

  /// Its sync, or null without one.
  final SyncService? sync;

  /// The known libraries.
  final KnownLibrariesCache known;

  /// The import and conversion rows the library can have.
  final List<LibraryMenuAction> offered;

  static const Map<LibraryMenuAction, (IconData, String Function())> _tools = {
    LibraryMenuAction.importFolder: (Icons.folder_open_outlined, _importLabel),
    LibraryMenuAction.convertBook: (Icons.menu_book_outlined, _bookLabel),
    LibraryMenuAction.convertPage: (Icons.web_outlined, _pageLabel),
    LibraryMenuAction.convertLibrary: (Icons.sync_alt, _libraryLabel),
  };

  static String _importLabel() => AppStrings.importFolderSettingsTitle;
  static String _bookLabel() => AppStrings.convertBookCommand;
  static String _pageLabel() => AppStrings.convertPageCommand;
  static String _libraryLabel() => AppStrings.convertLibraryCommand;

  @override
  Widget build(BuildContext context) {
    final sync = this.sync;
    final all = part == LibraryMenuPart.all;
    return Column(
      key: const Key('library-menu'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (all) _header(context),
        if (all && sync != null) _SyncRows(sync: sync),
        if (all) ...[
          const Divider(height: 1),
          _row(
            key: const Key('library-menu-attachments'),
            icon: Icons.attach_file_outlined,
            label: AppStrings.attachmentsManage,
            action: LibraryMenuAction.attachments,
          ),
        ],
        if (part != LibraryMenuPart.libraries && offered.isNotEmpty) ...[
          if (all) const Divider(height: 1),
          for (final action in offered)
            _row(
              key: Key('library-menu-${action.name}'),
              icon: _tools[action]!.$1,
              label: _tools[action]!.$2(),
              action: action,
            ),
        ],
        if (part != LibraryMenuPart.tools) ...[
          if (all) const Divider(height: 1),
          _OtherLibraries(root: root, known: known, divider: all),
          _row(
            key: const Key('library-menu-open'),
            icon: Icons.create_new_folder_outlined,
            label: AppStrings.switchLibraryTitle,
            action: LibraryMenuAction.openOrCreate,
          ),
          _row(
            key: const Key('library-menu-close'),
            icon: Icons.link_off_outlined,
            label: AppStrings.closeLibraryTitle,
            action: LibraryMenuAction.closeLibrary,
          ),
        ],
      ],
    );
  }

  Widget _header(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            name,
            key: const Key('library-menu-name'),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          if (root case final root?)
            Text(
              root,
              key: const Key('library-menu-path'),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
        ],
      ),
    );
  }
}

/// A row that closes the menu with [action].
Widget _row({
  required Key key,
  required IconData icon,
  required String label,
  required LibraryMenuAction action,
  String? path,
  String? subtitle,
}) => Builder(
  builder: (context) => ListTile(
    key: key,
    dense: true,
    leading: Icon(icon),
    title: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
    subtitle: subtitle == null
        ? null
        : Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis),
    onTap: () =>
        Navigator.pop<LibraryMenuChoice>(context, (action: action, path: path)),
  ),
);

/// The sync's status and **Sync now**; nothing for a library without a
/// destination. A tick of the sync rebuilds these rows alone, and the rows
/// keep their height.
final class _SyncRows extends StatelessWidget {
  const new({required this.sync});

  final SyncService sync;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: sync,
      builder: (context, _) {
        final status = sync.status;
        if (!status.configured) return const SizedBox.shrink();
        final scheme = Theme.of(context).colorScheme;
        final attention = status.needsAttention && !status.running;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Divider(height: 1),
            ListTile(
              key: const Key('library-menu-sync'),
              dense: true,
              leading: Icon(
                syncStatusIcon(status),
                color: syncStatusColor(status, scheme),
              ),
              title: Text(
                syncStatusLine(status, DateTime.now()),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: attention
                  ? TextButton(
                      key: const Key('library-menu-sync-details'),
                      onPressed: () => Navigator.pop<LibraryMenuChoice>(
                        context,
                        (action: LibraryMenuAction.syncDetails, path: null),
                      ),
                      child: Text(
                        status.conflicts.isNotEmpty
                            ? AppStrings.syncResolveAction
                            : AppStrings.syncShowAction,
                      ),
                    )
                  : null,
            ),
            ListTile(
              key: const Key('library-menu-sync-now'),
              dense: true,
              enabled: !status.running,
              leading: const Icon(Icons.sync),
              title: Text(AppStrings.syncNowAction),
              onTap: () => Navigator.pop<LibraryMenuChoice>(context, (
                action: LibraryMenuAction.syncNow,
                path: null,
              )),
            ),
          ],
        );
      },
    );
  }
}

/// The known libraries but the open one, a row each.
final class _OtherLibraries extends StatelessWidget {
  const new({required this.root, required this.known, required this.divider});

  final String? root;
  final KnownLibrariesCache known;

  /// Whether a line closes the list, before what follows it.
  final bool divider;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: known,
      builder: (context, _) {
        final others = [
          for (final entry in known.entries)
            if (entry.path != root) entry,
        ];
        if (others.isEmpty) return const SizedBox.shrink();
        final theme = Theme.of(context);
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Text(
                AppStrings.knownLibrariesTitle,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.primary,
                ),
              ),
            ),
            for (final entry in others) _known(entry),
            if (divider) const Divider(height: 1),
          ],
        );
      },
    );
  }

  Widget _known(KnownLibrary entry) {
    final reachable = !known.missing.contains(entry.path);
    // An unreachable folder still opens on a tap, as in the library window:
    // the drive may be back, and the open path says what went wrong.
    return _row(
      key: Key('library-menu-known-${entry.path}'),
      icon: reachable ? Icons.folder_outlined : Icons.folder_off_outlined,
      label: entry.name,
      subtitle: entry.path,
      action: LibraryMenuAction.switchTo,
      path: entry.path,
    );
  }
}

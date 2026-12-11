import 'dart:async';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/import/notion.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/ui/calendar_ics_flow.dart';
import 'package:niman/src/ui/device_shape.dart';
import 'package:niman/src/ui/epub_convert_flow.dart';
import 'package:niman/src/ui/export_seams.dart';
import 'package:niman/src/ui/folder_import_flow.dart';
import 'package:niman/src/ui/html_convert_flow.dart';
import 'package:niman/src/ui/settings_area.dart';
import 'package:niman/src/ui/settings_keys.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/switch_library_screen.dart';
import 'package:niman/src/ui/unsaved_notes.dart';
import 'package:path/path.dart' as p;

/// The Maintenance group of the settings home (issue #104): the actions
/// that are not settings — reindexing, switching and closing the
/// library — sitting together under their own heading instead of
/// scattered among the settings as though they were ones.
final class SettingsMaintenanceGroup extends StatelessWidget {
  /// Creates the group for [controller]'s library session.
  const new({
    required this.controller,
    this.unsaved,
    this.onClosed,
    this.compact = false,
    this.libraryRows = true,
    super.key,
  });

  /// The session the actions act on.
  final LibrarySession controller;

  /// The open notes, saved before the library leaves (#351): the switch
  /// screen writes them before it switches. Null where none is wired.
  final UnsavedTracker? unsaved;

  /// Fired when the library closes or switches; the shell leaves the
  /// settings behind with it.
  final VoidCallback? onClosed;

  /// Whether the rows sit in the desktop's narrow left column (#172),
  /// sized like the areas above them rather than like a phone's list.
  final bool compact;

  /// Whether to offer Switch library and Close library; the library
  /// window does both where the rail is (#203).
  final bool libraryRows;

  /// Re-reads every note from disk into the index.
  Future<void> _rescan(BuildContext context) async {
    try {
      await controller.rescanNow();
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(AppStrings.reindexDone)));
      }
    } on Object catch (error) {
      const AppLogger(name: 'maintenance').error('re-scan failed: $error');
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(AppStrings.reindexFailed)));
      }
    }
  }

  /// Imports a Notion export (#25): picks the `.zip` Notion's "Markdown &
  /// CSV" export downloads, brings its pages into a new folder of the
  /// library, and says where they landed.
  ///
  /// The export goes in as it is elsewhere too — a `.zip` shared into the
  /// app, or dropped on the window — and all three routes run the same
  /// import (`importNotionZip`).
  Future<void> _importNotion(BuildContext context) async {
    final root = controller.root;
    if (root == null) return;
    final picked = await FilePicker.pickFile(
      dialogTitle: AppStrings.notionImportTitle,
      type: FileType.custom,
      allowedExtensions: const ['zip'],
    );
    final path = picked?.path;
    if (path == null || !context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final name = p.basename(path);
    try {
      final imported = await importNotionZip(source: path, libraryRoot: root);
      if (imported == null) {
        messenger.showSnackBar(
          SnackBar(content: Text(AppStrings.importFolderEmpty(name))),
        );
        return;
      }
      // Asked for now rather than waiting for the watcher: the tree is
      // where the user looks next, and the notes have just been written.
      await controller.rescanNow();
      messenger.showSnackBar(
        SnackBar(content: Text(AppStrings.importFolderDone(imported.folder))),
      );
    } on Object catch (error) {
      const AppLogger(name: 'maintenance')
          .error('Notion import failed: $error');
      messenger.showSnackBar(
        SnackBar(content: Text(AppStrings.notionImportFailed)),
      );
    }
  }

  /// Closes the library the one way out of a library does (#493): the open
  /// notes are written and awaited first, and a note that will not save
  /// keeps the library open and says why.
  Future<void> _closeLibrary(BuildContext context) async {
    final failed = await saveBeforeLeaving(unsaved);
    if (failed != null) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(AppStrings.closeSaveFailed)));
      }
      return;
    }
    await controller.close();
    onClosed?.call();
  }

  /// Opens the known-library list and switches to whatever is picked
  /// (T-ML-06).
  ///
  /// The switch tears down the shell this group is part of, so `onClosed`
  /// is the same exit "Close library" takes.
  Future<void> _switchLibrary(BuildContext context) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => SwitchLibraryScreen(
          controller: controller,
          unsaved: unsaved,
          onSwitched: () {
            Navigator.of(context).pop();
            onClosed?.call();
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // It scrolls where it is given less than its rows need (a short window,
    // the group on its own); in the settings list, which is a list already,
    // it is as tall as it is and does not.
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
            child: Text(
              AppStrings.settingsGroupMaintenance,
              style: theme.textTheme.titleSmall?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
          ),
          HighlightRow(
            key: SettingsKeys.reindex,
            child: ListTile(
              dense: compact,
              visualDensity: compact ? VisualDensity.compact : null,
              leading: const Icon(Icons.refresh_outlined),
              title: Text(AppStrings.reindexTitle),
              onTap: () => _rescan(context),
            ),
          ),
          HighlightRow(
            key: SettingsKeys.rebuildIndex,
            child: _RebuildIndexTile(controller: controller, compact: compact),
          ),
          HighlightRow(
            key: SettingsKeys.notionImport,
            child: ListTile(
              dense: compact,
              visualDensity: compact ? VisualDensity.compact : null,
              leading: const Icon(Icons.archive_outlined),
              title: Text(AppStrings.notionImportTitle),
              onTap: () => _importNotion(context),
            ),
          ),
          // The calendar's events to and from an .ics file (#1491).
          HighlightRow(
            key: SettingsKeys.icsImport,
            child: ListTile(
              dense: compact,
              visualDensity: compact ? VisualDensity.compact : null,
              leading: const Icon(Icons.event_available_outlined),
              title: Text(AppStrings.icsImportTitle),
              onTap: () =>
                  unawaited(CalendarIcsFlow(controller).import(context)),
            ),
          ),
          HighlightRow(
            key: SettingsKeys.icsExport,
            child: ListTile(
              dense: compact,
              visualDensity: compact ? VisualDensity.compact : null,
              leading: const Icon(Icons.event_outlined),
              title: Text(AppStrings.icsExportTitle),
              onTap: () =>
                  unawaited(CalendarIcsFlow(controller).export(context)),
            ),
          ),
          // A folder of Markdown files and web pages outside the library, into
          // notes (#1295): a drop on the window brings one already at hand.
          HighlightRow(
            key: SettingsKeys.importFolder,
            child: ListTile(
              dense: compact,
              visualDensity: compact ? VisualDensity.compact : null,
              leading: const Icon(Icons.folder_open_outlined),
              title: Text(AppStrings.importFolderSettingsTitle),
              onTap: () => unawaited(
                FolderImportFlow(
                  session: controller,
                  reveal: (_) {},
                ).pickAndRun(context),
              ),
            ),
          ),
          // A book outside the library, into notes (#1138): the tree's menu,
          // the reader's row and a drop convert one already at hand.
          HighlightRow(
            key: SettingsKeys.epubConvert,
            child: ListTile(
              dense: compact,
              visualDensity: compact ? VisualDensity.compact : null,
              leading: const Icon(Icons.menu_book_outlined),
              title: Text(AppStrings.epubConvertSettingsTitle),
              onTap: () => unawaited(
                EpubConvertFlow(
                  session: controller,
                  reveal: (_) {},
                  open: (_) {},
                ).pickAndRun(context),
              ),
            ),
          ),
          // A web page saved as a file, outside the library, into a note
          // (#1293): the tree's menu and a drop convert one already at hand.
          HighlightRow(
            key: SettingsKeys.htmlConvert,
            child: ListTile(
              dense: compact,
              visualDensity: compact ? VisualDensity.compact : null,
              leading: const Icon(Icons.web_outlined),
              title: Text(AppStrings.htmlConvertSettingsTitle),
              onTap: () {
                final wide = isWideShell(context);
                unawaited(
                  HtmlConvertFlow(
                    session: controller,
                    reveal: (_) {},
                    open: (_) {},
                    exports: ExportSeams.fromContainer(
                      ProviderScope.containerOf(context, listen: false),
                      wide: () => wide,
                    ),
                  ).pickAndRun(context),
                );
              },
            ),
          ),
          // Above "Close library" on purpose: switching is the common
          // move and closing is the way out of every library at once.
          if (libraryRows) ...[
            HighlightRow(
              key: SettingsKeys.switchLibrary,
              child: ListTile(
                dense: compact,
                visualDensity: compact ? VisualDensity.compact : null,
                leading: const Icon(Icons.swap_horiz_outlined),
                title: Text(AppStrings.switchLibraryTitle),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _switchLibrary(context),
              ),
            ),
            HighlightRow(
              key: SettingsKeys.closeLibrary,
              child: ListTile(
                dense: compact,
                visualDensity: compact ? VisualDensity.compact : null,
                leading: const Icon(Icons.link_off_outlined),
                title: Text(AppStrings.closeLibraryTitle),
                onTap: () => _closeLibrary(context),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// The "Rebuild index" row (#493): it carries its own busy state, so the
/// row is disabled while a rebuild runs and a second tap cannot tear down
/// and delete the fresh index the first is building.
final class _RebuildIndexTile extends StatefulWidget {
  const new({required this.controller, required this.compact});

  /// The session whose index is rebuilt.
  final LibrarySession controller;

  /// Whether the row sits in the desktop's narrow column (#172).
  final bool compact;

  @override
  State<_RebuildIndexTile> createState() => _RebuildIndexTileState();
}

final class _RebuildIndexTileState extends State<_RebuildIndexTile> {
  bool _rebuilding = false;

  /// Deletes the index file and reads every note from disk into a fresh one
  /// (#368): the repair for an index that went bad, which a re-index over the
  /// damaged file could not do. The library is not forgotten — its entry, its
  /// workspace, its settings and its sync destination all stay.
  Future<void> _rebuild() async {
    setState(() => _rebuilding = true);
    try {
      await widget.controller.rebuildIndex();
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(AppStrings.reindexDone)));
      }
    } on Object catch (error) {
      const AppLogger(name: 'maintenance')
          .error('index rebuild failed: $error');
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(AppStrings.reindexFailed)));
      }
    } finally {
      if (mounted) setState(() => _rebuilding = false);
    }
  }

  @override
  Widget build(BuildContext context) => ListTile(
    dense: widget.compact,
    visualDensity: widget.compact ? VisualDensity.compact : null,
    leading: const Icon(Icons.build_outlined),
    title: Text(AppStrings.rebuildIndexTitle),
    onTap: _rebuilding ? null : _rebuild,
  );
}

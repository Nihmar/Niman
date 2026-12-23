import 'dart:async';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/import/notion.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/ui/folder_import_flow.dart';
import 'package:niman/src/ui/settings_area.dart';
import 'package:niman/src/ui/settings_keys.dart';
import 'package:niman/src/ui/settings_rows.dart';
import 'package:niman/src/ui/settings_rows_section.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:path/path.dart' as p;

/// The Import section of Import, convert, export: what comes into the library
/// as notes.
final class SettingsImportSection extends StatelessWidget {
  /// The imports into [controller]'s library.
  const new({required this.controller, super.key});

  /// The session of the library.
  final LibrarySession controller;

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
      const AppLogger(name: 'import')
          .error('Notion import failed: $error');
      messenger.showSnackBar(
        SnackBar(content: Text(AppStrings.notionImportFailed)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return SettingsRowsSection(
      title: AppStrings.settingsSectionImport,
      rows: [
        HighlightRow(
          key: SettingsKeys.notionImport,
          child: SettingsActionRow(
            title: AppStrings.notionImportTitle,
            onTap: () => unawaited(_importNotion(context)),
          ),
        ),
        // A folder of Markdown files and web pages outside the library, into
        // notes (#1295): a drop on the window brings one already at hand.
        HighlightRow(
          key: SettingsKeys.importFolder,
          child: SettingsActionRow(
            title: AppStrings.importFolderSettingsTitle,
            onTap: () => unawaited(
              FolderImportFlow(
                session: controller,
                reveal: (_) {},
              ).pickAndRun(context),
            ),
          ),
        ),
      ],
    );
  }
}

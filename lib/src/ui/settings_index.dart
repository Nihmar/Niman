import 'package:flutter/material.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/ui/settings_area.dart';
import 'package:niman/src/ui/settings_book_search.dart';
import 'package:niman/src/ui/settings_index_row.dart';
import 'package:niman/src/ui/settings_keys.dart';
import 'package:niman/src/ui/settings_rows.dart';
import 'package:niman/src/ui/strings.dart';

/// The Index and search area of the settings: what the library's search
/// reads, and what to do when it misses a note.
final class SettingsIndexScreen extends StatelessWidget {
  /// Creates the screen for [controller]'s library session.
  const new({required this.controller, this.highlight, super.key});

  /// The session holding the settings and the index.
  final LibrarySession controller;

  /// The row the settings search landed on, flashed once.
  final Key? highlight;

  @override
  Widget build(BuildContext context) {
    return SettingsAreaShell(
      title: AppStrings.settingsAreaIndex,
      controller: controller,
      library: true,
      highlight: highlight,
      body: ListView(
        padding: const EdgeInsets.only(bottom: 16),
        children: [
          SettingsBookSearchRows(controller: controller),
          SettingsSection(AppStrings.settingsSectionSearchMisses),
          HighlightRow(
            key: SettingsKeys.reindex,
            child: SettingsIndexRow(
              controller: controller,
              row: SettingsKeys.reindex,
              icon: Icons.refresh_outlined,
              title: AppStrings.reindexTitle,
              description: AppStrings.reindexSubtitle,
              failure: 're-scan failed',
              run: controller.rescanNow,
            ),
          ),
          // Deletes the index file and reads every note from disk into a
          // fresh one (#368): the repair for an index that went bad, which a
          // re-index over the damaged file could not do. The library is not
          // forgotten — its entry, its workspace, its settings and its sync
          // destination all stay.
          HighlightRow(
            key: SettingsKeys.rebuildIndex,
            child: SettingsIndexRow(
              controller: controller,
              row: SettingsKeys.rebuildIndex,
              icon: Icons.build_outlined,
              title: AppStrings.rebuildIndexTitle,
              description: AppStrings.rebuildIndexSubtitle,
              failure: 'index rebuild failed',
              run: controller.rebuildIndex,
            ),
          ),
        ],
      ),
    );
  }
}

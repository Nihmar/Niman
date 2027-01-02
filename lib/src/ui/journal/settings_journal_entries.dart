import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/journal/journal_settings.dart';
import 'package:niman/src/library/folder_troubles.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/templates/repo.dart';
import 'package:niman/src/ui/folder_picker.dart';
import 'package:niman/src/ui/journal/journal_entry_name_dialog.dart';
import 'package:niman/src/ui/settings_area.dart';
import 'package:niman/src/ui/settings_folder_trouble.dart';
import 'package:niman/src/ui/settings_keys.dart';
import 'package:niman/src/ui/settings_rows.dart';
import 'package:niman/src/ui/settings_rows_section.dart';
import 'package:niman/src/ui/strings.dart';

/// The journal's own section of Journal and calendar (#7, mockup D): where
/// the entries go, how they are named, the template they are made from, and
/// when a new day begins.
final class SettingsJournalEntries extends StatelessWidget {
  /// The rows of [settings], which [onChanged] keeps.
  const new({
    required this.controller,
    required this.settings,
    required this.onChanged,
    required this.folders,
    required this.now,
    this.trouble,
    super.key,
  });

  /// The session of the library.
  final LibrarySession controller;

  /// The journal's settings as they are.
  final JournalSettings settings;

  /// Keeps the settings changed here.
  final Future<void> Function(JournalSettings settings) onChanged;

  /// The library's folders, by path.
  final Set<String> folders;

  /// What is wrong with the entries' folder on disk, if anything is.
  final FolderTrouble? trouble;

  /// The time "today's entry" is shown for.
  final DateTime now;

  Future<void> _pickFolder(BuildContext context) async {
    final ops = controller.ops;
    if (ops == null) return;
    final folders = await controller.tree.folders();
    if (!context.mounted) return;
    final folder = await showFolderPicker(
      context,
      title: AppStrings.journalFolderTitle,
      folders: folders,
      ops: ops,
      current: settings.folder,
    );
    if (folder == null) return;
    await onChanged(settings.copyWith(folder: cleanJournalFolder(folder)));
  }

  Future<void> _editEntryName(BuildContext context) async {
    final name = await showDialog<String>(
      context: context,
      builder: (context) => JournalEntryNameDialog(
        initial: settings.entryName,
        folder: settings.folder,
        day: settings.today(now),
      ),
    );
    if (name == null) return;
    await onChanged(settings.copyWith(entryName: name));
  }

  Future<void> _pickTemplate(BuildContext context) async {
    final source = await controller.templateSource;
    final templates = source == null
        ? const <TemplateEntry>[]
        : await source.templates();
    if (!context.mounted) return;
    // A record, so "none" can be told from a dismissed choice.
    final picked = await showSettingsChoice<({String? path})>(
      context,
      dialogKey: const Key('journal-template-picker'),
      title: AppStrings.journalTemplateTitle,
      subtitle: AppStrings.journalTemplateSubtitle,
      current: (path: settings.template),
      options: [
        SettingsOption(
          (path: null),
          AppStrings.journalTemplateNone,
          key: const Key('journal-template-none'),
        ),
        for (final template in templates)
          SettingsOption(
            (path: template.path),
            template.name,
            key: Key('journal-template-${template.path}'),
          ),
      ],
    );
    if (picked == null) return;
    await onChanged(
      picked.path == null
          ? settings.copyWith(clearTemplate: true)
          : settings.copyWith(template: picked.path),
    );
  }

  Future<void> _pickDayStart(BuildContext context) async {
    final hour = await showSettingsChoice<int>(
      context,
      dialogKey: const Key('journal-day-start-picker'),
      title: AppStrings.journalDayStartTitle,
      subtitle: AppStrings.journalDayStartSubtitle,
      current: settings.dayStartHour,
      options: [
        for (var hour = 0; hour <= maxJournalDayStartHour; hour++)
          SettingsOption(
            hour,
            _hourLabel(hour),
            key: Key('journal-day-start-$hour'),
          ),
      ],
    );
    if (hour == null) return;
    await onChanged(settings.copyWith(dayStartHour: hour));
  }

  static String _hourLabel(int hour) => '${hour.toString().padLeft(2, '0')}:00';

  @override
  Widget build(BuildContext context) {
    return SettingsRowsSection(
      title: AppStrings.paletteGroupJournal,
      intro: AppStrings.journalIntro,
      rows: [
        HighlightRow(
          key: SettingsKeys.journalFolder,
          child: SettingsValueRow(
            title: AppStrings.journalFolderTitle,
            subtitle: AppStrings.journalFolderSubtitle,
            value: settings.folder.isEmpty
                ? AppStrings.libraryRoot
                : settings.folder,
            badge: settings.folder.isEmpty || folders.contains(settings.folder)
                ? null
                : AppStrings.settingsFolderToCreate,
            warning: folderTroubleText(trouble),
            onTap: () => unawaited(_pickFolder(context)),
          ),
        ),
        HighlightRow(
          key: SettingsKeys.journalEntryName,
          child: SettingsValueRow(
            title: AppStrings.journalEntryNameTitle,
            subtitle: AppStrings.journalEntryNamePreview(
              settings.entryPath(settings.today(now)),
            ),
            value: settings.entryName,
            onTap: () => unawaited(_editEntryName(context)),
          ),
        ),
        HighlightRow(
          key: SettingsKeys.journalTemplate,
          child: SettingsValueRow(
            title: AppStrings.journalTemplateTitle,
            subtitle: AppStrings.journalTemplateSubtitle,
            value: settings.template ?? AppStrings.journalTemplateNone,
            choice: true,
            onTap: () => unawaited(_pickTemplate(context)),
          ),
        ),
        HighlightRow(
          key: SettingsKeys.journalDayStart,
          child: SettingsValueRow(
            title: AppStrings.journalDayStartTitle,
            subtitle: AppStrings.journalDayStartSubtitle,
            value: _hourLabel(settings.dayStartHour),
            choice: true,
            onTap: () => unawaited(_pickDayStart(context)),
          ),
        ),
      ],
    );
  }
}

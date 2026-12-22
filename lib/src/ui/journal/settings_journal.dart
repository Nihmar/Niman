/// Settings → Library → Journal (#7, mockup D): where the entries go,
/// how they are named, the template they are made from, and when a new
/// day begins. Library settings: they travel with the library.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/journal/journal_pattern.dart';
import 'package:niman/src/journal/journal_settings.dart';
import 'package:niman/src/library/folder_troubles.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/templates/repo.dart';
import 'package:niman/src/ui/folder_picker.dart';
import 'package:niman/src/ui/settings_area.dart';
import 'package:niman/src/ui/settings_folder_trouble.dart';
import 'package:niman/src/ui/settings_keys.dart';
import 'package:niman/src/ui/settings_rows.dart';
import 'package:niman/src/ui/strings.dart';

/// The Journal area.
final class SettingsJournalScreen extends StatefulWidget {
  /// The area for [controller]'s library; [highlight] is the row the
  /// settings search landed on. [clock] is the device's time (tests).
  const new({required this.controller, this.highlight, this.clock, super.key});

  /// The session holding the settings.
  final LibrarySession controller;

  /// The row to flash, or null.
  final Key? highlight;

  /// The time "today's entry" is shown for; now by default.
  final DateTime Function()? clock;

  @override
  State<SettingsJournalScreen> createState() => _SettingsJournalScreenState();
}

final class _SettingsJournalScreenState extends State<SettingsJournalScreen> {
  JournalSettings? _settings;
  Set<String> _folderPaths = const {};

  /// What is wrong with the entries' folder on disk, if anything is: by
  /// folder, as another may be set while the disk is looked at.
  Map<String, FolderTrouble> _troubles = const {};
  StreamSubscription<int>? _sessionEvents;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
    _sessionEvents = widget.controller.events.listen((_) => unawaited(_load()));
  }

  @override
  void dispose() {
    unawaited(_sessionEvents?.cancel());
    super.dispose();
  }

  Future<void> _load() async {
    final ops = widget.controller.ops;
    if (ops == null) return;
    final settings = await ops.journal;
    final folders = await widget.controller.tree.folders();
    if (!mounted) return;
    setState(() {
      _settings = settings;
      _folderPaths = {for (final folder in folders) folder.path};
    });
    final root = widget.controller.root;
    if (root == null) return;
    final troubles = await folderTroubles(root, [settings.folder]);
    if (mounted) setState(() => _troubles = troubles);
  }

  DateTime get _now => widget.clock?.call() ?? DateTime.now();

  Future<void> _save(JournalSettings settings) async {
    final ops = widget.controller.ops;
    if (ops == null) return;
    await ops.setJournal(settings);
    widget.controller.notify();
    if (mounted) setState(() => _settings = settings);
  }

  Future<void> _pickFolder(JournalSettings settings) async {
    final ops = widget.controller.ops;
    if (ops == null) return;
    final folders = await widget.controller.tree.folders();
    if (!mounted) return;
    final folder = await showFolderPicker(
      context,
      title: AppStrings.journalFolderTitle,
      folders: folders,
      ops: ops,
      current: settings.folder,
    );
    if (folder == null) return;
    await _save(settings.copyWith(folder: cleanJournalFolder(folder)));
  }

  Future<void> _editEntryName(JournalSettings settings) async {
    final name = await showDialog<String>(
      context: context,
      builder: (context) => _EntryNameDialog(
        initial: settings.entryName,
        folder: settings.folder,
        day: settings.today(_now),
      ),
    );
    if (name == null) return;
    await _save(settings.copyWith(entryName: name));
  }

  Future<void> _pickTemplate(JournalSettings settings) async {
    final source = await widget.controller.templateSource;
    final templates = source == null
        ? const <TemplateEntry>[]
        : await source.templates();
    if (!mounted) return;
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
    await _save(
      picked.path == null
          ? settings.copyWith(clearTemplate: true)
          : settings.copyWith(template: picked.path),
    );
  }

  Future<void> _pickDayStart(JournalSettings settings) async {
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
    await _save(settings.copyWith(dayStartHour: hour));
  }

  static String _hourLabel(int hour) => '${hour.toString().padLeft(2, '0')}:00';

  /// Picks how an event's time is read: as the file writes it, or as a
  /// clock in the reader's own zone (#730).
  Future<void> _pickEventTimes(JournalSettings settings) async {
    final clock = await showSettingsChoice<bool>(
      context,
      title: AppStrings.journalEventTimesTitle,
      subtitle: AppStrings.journalEventTimesSubtitle,
      current: settings.clockTimes,
      options: [
        for (final (value, label) in [
          (false, AppStrings.journalEventTimesWritten),
          (true, AppStrings.journalEventTimesClock),
        ])
          SettingsOption(
            value,
            label,
            key: Key('journal-event-times-${value ? 'clock' : 'written'}'),
          ),
      ],
    );
    if (clock == null) return;
    await _save(settings.copyWith(clockTimes: clock));
  }

  @override
  Widget build(BuildContext context) {
    final settings = _settings;
    return SettingsAreaShell(
      title: AppStrings.paletteGroupJournal,
      controller: widget.controller,
      library: true,
      highlight: widget.highlight,
      body: settings == null
          ? const SizedBox.shrink()
          : ListView(
              padding: const EdgeInsets.only(bottom: 16),
              children: [
                SettingsIntro(AppStrings.journalIntro),
                HighlightRow(
                  key: SettingsKeys.journalFolder,
                  child: SettingsValueRow(
                    title: AppStrings.journalFolderTitle,
                    subtitle: AppStrings.journalFolderSubtitle,
                    value: settings.folder.isEmpty
                        ? AppStrings.libraryRoot
                        : settings.folder,
                    badge:
                        settings.folder.isEmpty ||
                            _folderPaths.contains(settings.folder)
                        ? null
                        : AppStrings.settingsFolderToCreate,
                    warning: folderTroubleText(_troubles[settings.folder]),
                    onTap: () => _pickFolder(settings),
                  ),
                ),
                HighlightRow(
                  key: SettingsKeys.journalEntryName,
                  child: SettingsValueRow(
                    title: AppStrings.journalEntryNameTitle,
                    subtitle: AppStrings.journalEntryNamePreview(
                      settings.entryPath(settings.today(_now)),
                    ),
                    value: settings.entryName,
                    onTap: () => _editEntryName(settings),
                  ),
                ),
                HighlightRow(
                  key: SettingsKeys.journalTemplate,
                  child: SettingsValueRow(
                    title: AppStrings.journalTemplateTitle,
                    subtitle: AppStrings.journalTemplateSubtitle,
                    value: settings.template ?? AppStrings.journalTemplateNone,
                    onTap: () => _pickTemplate(settings),
                  ),
                ),
                HighlightRow(
                  key: SettingsKeys.journalDayStart,
                  child: SettingsValueRow(
                    title: AppStrings.journalDayStartTitle,
                    subtitle: AppStrings.journalDayStartSubtitle,
                    value: _hourLabel(settings.dayStartHour),
                    onTap: () => _pickDayStart(settings),
                  ),
                ),
                // The calendar: where a day tapped on it opens, and how the
                // events of `calendar.txt`, a second file of the library's
                // own, are read (#730).
                SettingsSection(AppStrings.journalCalendarTitle),
                HighlightRow(
                  key: SettingsKeys.journalCalendarNewTab,
                  child: SettingsSwitchRow(
                    title: AppStrings.journalCalendarNewTabTitle,
                    description: AppStrings.journalCalendarNewTabSubtitle,
                    value: settings.calendarNewTab,
                    onChanged: (on) =>
                        unawaited(_save(settings.copyWith(calendarNewTab: on))),
                  ),
                ),
                HighlightRow(
                  key: SettingsKeys.journalEventTimes,
                  child: SettingsValueRow(
                    title: AppStrings.journalEventTimesTitle,
                    subtitle: AppStrings.journalEventTimesSubtitle,
                    value: settings.clockTimes
                        ? AppStrings.journalEventTimesClock
                        : AppStrings.journalEventTimesWritten,
                    onTap: () => _pickEventTimes(settings),
                  ),
                ),
              ],
            ),
    );
  }
}

/// The entry name, typed, with today's entry shown as it is typed and a
/// name that cannot be one refused before it is saved.
final class _EntryNameDialog extends StatefulWidget {
  const new({required this.initial, required this.folder, required this.day});

  final String initial;
  final String folder;
  final DateTime day;

  @override
  State<_EntryNameDialog> createState() => _EntryNameDialogState();
}

final class _EntryNameDialogState extends State<_EntryNameDialog> {
  late final TextEditingController _field = TextEditingController(
    text: widget.initial,
  );

  @override
  void dispose() {
    _field.dispose();
    super.dispose();
  }

  JournalPattern? get _pattern => JournalPattern.tryParse(_field.text.trim());

  void _save() {
    if (_pattern == null) return;
    Navigator.pop(context, _field.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    final pattern = _pattern;
    final preview = pattern == null
        ? null
        : JournalSettings(
            folder: widget.folder,
            entryName: pattern.source,
          ).entryPath(widget.day);
    return AlertDialog(
      title: Text(AppStrings.journalEntryNameTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            key: const Key('journal-entry-name-field'),
            controller: _field,
            autofocus: true,
            style: const TextStyle(fontFamily: 'monospace'),
            decoration: InputDecoration(
              helperText: AppStrings.journalEntryNameSubtitle,
              helperMaxLines: 3,
              errorText: pattern == null
                  ? AppStrings.journalEntryNameInvalid
                  : null,
              errorMaxLines: 3,
            ),
            onChanged: (_) => setState(() {}),
            onSubmitted: (_) => _save(),
          ),
          if (preview != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(
                AppStrings.journalEntryNamePreview(preview),
                key: const Key('journal-entry-name-preview'),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(AppStrings.actionCancel),
        ),
        FilledButton(
          key: const Key('journal-entry-name-save'),
          onPressed: pattern == null ? null : _save,
          child: Text(MaterialLocalizations.of(context).saveButtonLabel),
        ),
      ],
    );
  }
}

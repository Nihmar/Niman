import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/journal/journal_settings.dart';
import 'package:niman/src/library/folder_troubles.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/ui/journal/settings_calendar.dart';
import 'package:niman/src/ui/journal/settings_journal_entries.dart';
import 'package:niman/src/ui/settings_area.dart';
import 'package:niman/src/ui/settings_folder_check.dart';
import 'package:niman/src/ui/settings_reminders.dart';
import 'package:niman/src/ui/strings.dart';

/// The Journal and calendar area of the settings: the journal's entries, the
/// calendar's events, and the reminders of both and of the tasks, each there
/// while its own feature is on. Library settings: they travel with the
/// library.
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
  late final SettingsFolderCheck _check = SettingsFolderCheck((troubles) {
    if (mounted) setState(() => _troubles = troubles);
  });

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
    await _check.look(root, [settings.folder]);
  }

  Future<void> _save(JournalSettings settings) async {
    final ops = widget.controller.ops;
    if (ops == null) return;
    await ops.setJournal(settings);
    widget.controller.notify();
    if (mounted) setState(() => _settings = settings);
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final settings = _settings;
    return SettingsAreaShell(
      title: AppStrings.settingsAreaJournal,
      controller: controller,
      library: true,
      highlight: widget.highlight,
      body: settings == null
          ? const SizedBox.shrink()
          : ListView(
              padding: const EdgeInsets.only(bottom: 16),
              children: [
                SettingsJournalEntries(
                  controller: controller,
                  settings: settings,
                  onChanged: _save,
                  folders: _folderPaths,
                  trouble: _troubles[settings.folder],
                  now: widget.clock?.call() ?? DateTime.now(),
                ),
                SettingsCalendarSection(
                  controller: controller,
                  settings: settings,
                  onChanged: _save,
                ),
                SettingsRemindersSection(controller: controller),
              ],
            ),
    );
  }
}

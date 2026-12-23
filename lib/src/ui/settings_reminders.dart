import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/ui/settings_area.dart';
import 'package:niman/src/ui/settings_keys.dart';
import 'package:niman/src/ui/settings_rows.dart';
import 'package:niman/src/ui/settings_rows_section.dart';
import 'package:niman/src/ui/strings.dart';

/// The Reminders section of Journal and calendar (issue #104): what a
/// reminder's notification carries, a task's or an event's.
///
/// Restored from the single-column settings (the split dropped the
/// section with no UI at all): a library setting with no row is a
/// setting that cannot be changed.
final class SettingsRemindersSection extends StatefulWidget {
  /// Creates the section for [controller]'s library session.
  const new({required this.controller, super.key});

  /// The session holding the settings.
  final LibrarySession controller;

  @override
  State<SettingsRemindersSection> createState() =>
      _SettingsRemindersSectionState();
}

final class _SettingsRemindersSectionState
    extends State<SettingsRemindersSection> {
  bool? _showTokens;

  /// Session events: a library setting changed somewhere else.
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
    final showTokens =
        await widget.controller.librarySettings.reminderShowTokens;
    if (!mounted) return;
    setState(() => _showTokens = showTokens);
  }

  /// Persists the reminder-markers toggle.
  ///
  /// Takes effect on the next reconciliation, which the shell triggers on
  /// the way back from here (a settings change bumps the session, and any
  /// resume resyncs), so already-scheduled alarms pick up the new text.
  Future<void> _toggleShowTokens(bool value) async {
    final controller = widget.controller;
    await controller.librarySettings.setReminderShowTokens(enabled: value);
    controller.notify();
    if (mounted) {
      setState(() => _showTokens = value);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SettingsRowsSection(
      title: AppStrings.settingsSectionReminders,
      rows: [
        HighlightRow(
          key: SettingsKeys.reminderShowTokens,
          child: SettingsSwitchRow(
            title: AppStrings.reminderShowTokensTitle,
            description: AppStrings.reminderShowTokensSubtitle,
            value: _showTokens ?? false,
            onChanged: _toggleShowTokens,
          ),
        ),
      ],
    );
  }
}

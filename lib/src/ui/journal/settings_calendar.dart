import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/journal/journal_settings.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/ui/calendar_ics_flow.dart';
import 'package:niman/src/ui/settings_area.dart';
import 'package:niman/src/ui/settings_keys.dart';
import 'package:niman/src/ui/settings_rows.dart';
import 'package:niman/src/ui/settings_rows_section.dart';
import 'package:niman/src/ui/strings.dart';

/// The Calendar section of Journal and calendar: where a day tapped on the
/// journal's calendar opens, how the events of `calendar.txt`, a second file
/// of the library's own, are read (#730), and their way in and out (#1491).
final class SettingsCalendarSection extends StatelessWidget {
  /// The rows of [settings], which [onChanged] keeps.
  const new({
    required this.controller,
    required this.settings,
    required this.onChanged,
    super.key,
  });

  /// The session of the library.
  final LibrarySession controller;

  /// The journal's settings, the calendar's among them.
  final JournalSettings settings;

  /// Keeps the settings changed here.
  final Future<void> Function(JournalSettings settings) onChanged;

  /// Picks how an event's time is read: as the file writes it, or as a
  /// clock in the reader's own zone (#730).
  Future<void> _pickEventTimes(BuildContext context) async {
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
    await onChanged(settings.copyWith(clockTimes: clock));
  }

  @override
  Widget build(BuildContext context) {
    return SettingsRowsSection(
      title: AppStrings.journalCalendarTitle,
      rows: [
        HighlightRow(
          key: SettingsKeys.journalCalendarNewTab,
          child: SettingsSwitchRow(
            title: AppStrings.journalCalendarNewTabTitle,
            description: AppStrings.journalCalendarNewTabSubtitle,
            value: settings.calendarNewTab,
            onChanged: (on) =>
                unawaited(onChanged(settings.copyWith(calendarNewTab: on))),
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
            choice: true,
            onTap: () => unawaited(_pickEventTimes(context)),
          ),
        ),
        HighlightRow(
          key: SettingsKeys.icsImport,
          child: SettingsActionRow(
            title: AppStrings.icsImportTitle,
            onTap: () => unawaited(CalendarIcsFlow(controller).import(context)),
          ),
        ),
        HighlightRow(
          key: SettingsKeys.icsExport,
          child: SettingsActionRow(
            title: AppStrings.icsExportTitle,
            onTap: () => unawaited(CalendarIcsFlow(controller).export(context)),
          ),
        ),
      ],
    );
  }
}

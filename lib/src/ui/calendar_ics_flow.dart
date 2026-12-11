/// Importing and exporting `.ics` files from the settings (#1491): the file
/// is picked or saved here, the work is `calendar/ics_files.dart`'s, and the
/// answer says what the import came to — what it wrote, what the file
/// already had and which repeating events it had to write day by day.
library;

import 'dart:async';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:niman/src/calendar/ics_files.dart';
import 'package:niman/src/calendar/ics_import.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/export/export_files.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/ui/strings.dart';

/// Imports and exports the open library's `calendar.txt` as `.ics`.
final class CalendarIcsFlow {
  /// The flow over [session]'s library.
  const new(this.session);

  /// The library.
  final LibrarySession session;

  static const AppLogger _log = AppLogger(name: 'calendar');

  /// Asks for an `.ics` file and adds its events to the calendar.
  Future<void> import(BuildContext context) async {
    final root = session.root;
    if (root == null) return;
    final picked = await FilePicker.pickFile(
      dialogTitle: AppStrings.icsImportTitle,
      type: FileType.custom,
      allowedExtensions: const ['ics', 'ical', 'ifb', 'icalendar'],
    );
    final path = picked?.path;
    if (path == null || !context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final IcsImportReport report;
    try {
      report = await importIcsFile(root: root, source: path);
    } on Object catch (error) {
      _log.error('ics import failed: $error');
      messenger.showSnackBar(
        SnackBar(content: Text(AppStrings.icsImportFailed)),
      );
      return;
    }
    // The calendar reads the file again.
    session.notify();
    if (!context.mounted) return;
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        key: const Key('ics-import-report'),
        title: Text(AppStrings.icsImportTitle),
        content: Text(importSummary(report)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(AppStrings.actionOk),
          ),
        ],
      ),
    );
  }

  /// What an import came to, a line for each thing it has to say.
  static String importSummary(IcsImportReport report) => [
    AppStrings.icsImported(report.imported),
    if (report.duplicates > 0) AppStrings.icsDuplicates(report.duplicates),
    if (report.expandedEvents > 0)
      AppStrings.icsExpanded(report.expandedEvents, report.expandedLines),
    if (report.unsupported > 0) AppStrings.icsUnsupported(report.unsupported),
    if (report.skipped > 0) AppStrings.icsSkipped(report.skipped),
  ].join('\n');

  /// Asks which events, then where to save them, and writes the `.ics`.
  Future<void> export(BuildContext context) async {
    final root = session.root;
    if (root == null) return;
    final range = await _askRange(context);
    if (range == null || !context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      final made = await exportIcsFile(
        root: root,
        from: range.from,
        to: range.to,
      );
      final place = await saveExportFileToDisk(
        name: 'calendar.ics',
        bytes: made.bytes,
        mimeType: 'text/calendar',
        dialogTitle: AppStrings.icsExportTitle,
      );
      if (place == null) return;
      messenger.showSnackBar(
        SnackBar(content: Text(AppStrings.icsExported(made.events))),
      );
    } on Object catch (error) {
      _log.error('ics export failed: $error');
      messenger.showSnackBar(
        SnackBar(content: Text(AppStrings.icsImportFailed)),
      );
    }
  }

  /// All the events (no limits), or the days the user picks; null when the
  /// question is dismissed.
  Future<({DateTime? from, DateTime? to})?> _askRange(
    BuildContext context,
  ) async {
    final choice = await showDialog<bool>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(AppStrings.icsExportQuestion),
        children: [
          SimpleDialogOption(
            key: const Key('ics-export-all'),
            onPressed: () => Navigator.pop(context, true),
            child: Text(AppStrings.icsExportAll),
          ),
          SimpleDialogOption(
            key: const Key('ics-export-range'),
            onPressed: () => Navigator.pop(context, false),
            child: Text(AppStrings.icsExportRange),
          ),
        ],
      ),
    );
    if (choice == null || !context.mounted) return null;
    if (choice) return (from: null, to: null);
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(1970),
      lastDate: DateTime(2100),
    );
    return picked == null ? null : (from: picked.start, to: picked.end);
  }
}

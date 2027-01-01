/// The Add event form for today, in a sheet: what **New** opens for an event.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/ui/journal/journal_event_editor.dart';
import 'package:niman/src/ui/shell_journal_ui.dart';

/// Shows the form over [context], writing through [journal], for the day
/// [day]: today when the caller does not say.
Future<void> showNewEventSheet(
  BuildContext context,
  ShellJournalUi journal, {
  DateTime? day,
}) {
  final now = DateTime.now();
  final on = day ?? DateTime(now.year, now.month, now.day);
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    // The sheet's head never goes under the status bar, and a keyboard that
    // leaves no room scrolls the form instead of pushing it off the screen.
    useSafeArea: true,
    builder: (sheet) => Padding(
      padding: EdgeInsets.only(
        left: 12,
        right: 12,
        bottom: MediaQuery.viewInsetsOf(sheet).bottom + 12,
      ),
      child: SingleChildScrollView(
        child: JournalEventEditor(
          sheet: true,
          day: on,
          knownTokens: journal.knownTokens(),
          calendarFile: journal.calendarFile(),
          onAddEvent: journal.writeEvent,
          onClose: () => Navigator.pop(sheet),
        ),
      ),
    ),
  );
}

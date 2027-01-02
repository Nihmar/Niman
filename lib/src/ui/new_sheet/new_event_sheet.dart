/// The Add event form for today, in a sheet or a window's panel: what **New**
/// opens for an event.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/ui/calendar_event_form.dart';
import 'package:niman/src/ui/form_popover.dart';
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
  return showFormPopover<void>(
    context,
    builder: (context, {required sheet}) => JournalEventEditor(
      place: sheet ? CalendarFormPlace.sheet : CalendarFormPlace.panel,
      day: on,
      knownTokens: journal.knownTokens(),
      calendarFile: journal.calendarFile(),
      onAddEvent: journal.writeEvent,
      onClose: () => Navigator.pop(context),
    ),
  );
}

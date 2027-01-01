/// What the day page does with its events: the actions it offers, the sheet
/// an event's tap opens, and the Add event form.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/calendar/calendar_occurrence_edits.dart';
import 'package:niman/src/calendar/calendar_store.dart';
import 'package:niman/src/ui/journal/journal_event_actions.dart';
import 'package:niman/src/ui/journal/journal_event_editor.dart';
import 'package:niman/src/ui/journal/journal_event_runner.dart';
import 'package:niman/src/ui/journal/journal_sources.dart';

/// The page's way into the event actions, over what the shell can write.
final class JournalDayActions {
  /// The actions [sources] can carry out for the page of the day [day] reads.
  const new({required this.sources, required this.day});

  /// What the shell gives the page to write with.
  final JournalSources sources;

  /// The day the page speaks for, read when an action needs it.
  final DateTime Function() day;

  /// The actions the page can carry out: a button never promises one the
  /// shell has not.
  JournalEventActions get offered => JournalEventActions(
    edit: sources.onEditEvent != null,
    skip: sources.onSkipEvent != null,
    delete: sources.onDeleteEvent != null,
    open: sources.onOpenEvent != null,
  );

  /// Whether the event sheet has anything to write with.
  bool get sheetOffered => offered.edit || offered.skip || offered.delete;

  /// What a tap or a right click on an event leads to.
  JournalEventRunner runner(BuildContext context) => JournalEventRunner(
    offered: offered,
    paneDay: day,
    onEdit: (day, entry, scope) =>
        openForm(context, day: day, editing: entry, scope: scope),
    onSkip: (entry) => sources.onSkipEvent?.call(entry),
    onDelete: (entry, scope) => sources.onDeleteEvent?.call(entry, scope),
    onOpen: (entry) => sources.onOpenEvent?.call(entry),
  );

  /// An event's tap: its sheet when there is anything to write with, else
  /// its line in the file.
  void tapEvent(BuildContext context, CalendarEntryEvent entry) {
    if (sheetOffered) {
      unawaited(runner(context).showSheet(context, entry));
    } else {
      sources.onOpenEvent?.call(entry);
    }
  }

  /// Opens the Add event form for [day] — or the edit form for [editing],
  /// for the occurrences [scope] names — in a sheet.
  void openForm(
    BuildContext context, {
    required DateTime day,
    CalendarEntryEvent? editing,
    CalendarOccurrenceScope? scope,
  }) {
    unawaited(
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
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
              day: day,
              editing: editing,
              scope: scope,
              knownTokens: sources.knownTokens(),
              calendarFile: sources.calendarFile?.call(),
              onAddEvent: sources.onAddEvent,
              onEditEvent: sources.onEditEvent,
              onClose: () => Navigator.of(sheet).maybePop(),
            ),
          ),
        ),
      ),
    );
  }
}

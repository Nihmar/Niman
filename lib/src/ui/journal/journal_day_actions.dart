/// What the day page does with its events: the actions it offers, the sheet
/// an event's tap opens, and the Add event form.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/calendar/calendar_occurrence_edits.dart';
import 'package:niman/src/calendar/calendar_store.dart';
import 'package:niman/src/ui/action_sheet.dart';
import 'package:niman/src/ui/calendar_event_form.dart';
import 'package:niman/src/ui/form_popover.dart';
import 'package:niman/src/ui/journal/journal_event_actions.dart';
import 'package:niman/src/ui/journal/journal_event_editor.dart';
import 'package:niman/src/ui/journal/journal_event_runner.dart';
import 'package:niman/src/ui/journal/journal_sources.dart';
import 'package:niman/src/ui/pointer_density.dart';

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

  /// What a tap or a right click on an event leads to; [anchor] is where a
  /// window's form for it opens.
  JournalEventRunner runner(BuildContext context, {Rect? anchor}) =>
      JournalEventRunner(
        offered: offered,
        paneDay: day,
        onEdit: (day, entry, scope) => openForm(
          context,
          day: day,
          editing: entry,
          scope: scope,
          anchor: anchor,
        ),
        onSkip: (entry) => sources.onSkipEvent?.call(entry),
        onDelete: (entry, scope) => sources.onDeleteEvent?.call(entry, scope),
        onOpen: (entry) => sources.onOpenEvent?.call(entry),
      );

  /// An event's tap on its [row]: its sheet, a menu where a pointer is, when
  /// there is anything to write with, else its line in the file.
  void tapEvent(BuildContext context, CalendarEntryEvent entry, Rect? row) {
    if (sheetOffered && row != null && pointerDense(Theme.of(context))) {
      openMenu(context, entry, row.bottomLeft);
    } else if (sheetOffered) {
      unawaited(runner(context).showSheet(context, entry));
    } else {
      sources.onOpenEvent?.call(entry);
    }
  }

  /// An event's menu at [position], a right click's or its row's.
  void openMenu(
    BuildContext context,
    CalendarEntryEvent entry,
    Offset position,
  ) {
    unawaited(
      runner(
        context,
        anchor: menuAnchorAt(position),
      ).showMenu(context, entry, position),
    );
  }

  /// Opens the Add event form for [day] — or the edit form for [editing],
  /// for the occurrences [scope] names — in a sheet on a phone, in a panel at
  /// [anchor] in a window.
  void openForm(
    BuildContext context, {
    required DateTime day,
    CalendarEntryEvent? editing,
    CalendarOccurrenceScope? scope,
    Rect? anchor,
  }) {
    unawaited(
      showFormPopover<void>(
        context,
        anchor: anchor,
        builder: (context, {required sheet}) => JournalEventEditor(
          place: sheet ? CalendarFormPlace.sheet : CalendarFormPlace.panel,
          day: day,
          editing: editing,
          scope: scope,
          knownTokens: sources.knownTokens(),
          calendarFile: sources.calendarFile?.call(),
          onAddEvent: sources.onAddEvent,
          onEditEvent: sources.onEditEvent,
          onClose: () => Navigator.of(context).maybePop(),
        ),
      ),
    );
  }
}

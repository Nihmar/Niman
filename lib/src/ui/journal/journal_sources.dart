/// What the journal's wide views read from the rest of the app besides the
/// entries: the calendar file's events and goals, the tasks due, and the ways
/// to write an event or a task.
library;

import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:niman/src/calendar/calendar_file.dart';
import 'package:niman/src/calendar/calendar_occurrence_edits.dart';
import 'package:niman/src/calendar/calendar_store.dart';
import 'package:niman/src/calendar/calendar_writer.dart';
import 'package:niman/src/calendar/parser.dart';

Set<String> _noTokens() => const <String>{};

/// The journal's column and day page read events, goals and tasks through
/// these. A part the library has off is null, and its section is not drawn.
@immutable
final class JournalSources {
  /// The sources, each of them optional: the library may have the calendar
  /// or the task list off (#1109).
  const new({
    this.eventsOn,
    this.goalsOn,
    this.eventDaysIn,
    this.calendarChanged,
    this.onOpenEvent,
    this.onEditEvent,
    this.onSkipEvent,
    this.onDeleteEvent,
    this.onAddEvent,
    this.dueOn,
    this.doneOn,
    this.tasksChanged,
    this.onOpenTasks,
    this.onAddTask,
    this.onEntryMenu,
    this.knownTokens = _noTokens,
    this.calendarFile,
    this.eventTimesClock = false,
  });

  /// The events of a day, in the order the journal shows them.
  final List<CalendarEntryEvent> Function(DateTime day)? eventsOn;

  /// The goals that apply to a day.
  final List<CalendarLine> Function(DateTime day)? goalsOn;

  /// The days from the first date to the second (inclusive) with an event.
  final Set<DateTime> Function(DateTime from, DateTime to)? eventDaysIn;

  /// Fires when the calendar file changes.
  final Listenable? calendarChanged;

  /// Opens an event's line in `calendar.txt`.
  final void Function(CalendarEntryEvent event)? onOpenEvent;

  /// Replaces an event with the draft the form handed over, for the
  /// occurrences the scope names.
  final void Function(
    CalendarEntryEvent entry,
    CalendarEventDraft event,
    CalendarOccurrenceScope scope,
  )?
  onEditEvent;

  /// Leaves the occurrence an entry shows out of its rule.
  final void Function(CalendarEntryEvent entry)? onSkipEvent;

  /// Takes an event out of the file, the occurrences of a repeating one the
  /// scope names.
  final void Function(CalendarEntryEvent entry, CalendarOccurrenceScope scope)?
  onDeleteEvent;

  /// Writes a new event on a day.
  final void Function(DateTime day, CalendarEventDraft event)? onAddEvent;

  /// The open tasks due on a day, as they read in the task list.
  final List<String> Function(DateTime day)? dueOn;

  /// The tasks completed on a day, for the weekly review.
  final List<String> Function(DateTime day)? doneOn;

  /// Fires when the tasks change.
  final Listenable? tasksChanged;

  /// Opens the task list.
  final VoidCallback? onOpenTasks;

  /// Opens the todo add with a day as its due date.
  final void Function(DateTime day)? onAddTask;

  /// Opens a recent entry's menu at a right click's global position: the
  /// tree's own menu for that note.
  final void Function(DateTime day, Offset position)? onEntryMenu;

  /// The `+`/`@`/`#` tokens the two files already use, read when the Add
  /// event form opens.
  final Set<String> Function() knownTokens;

  /// The calendar file as it is now, for the Add event form's preview.
  final CalendarFileContent? Function()? calendarFile;

  /// Whether an event's time is read as a clock rather than as the file
  /// writes it.
  final bool eventTimesClock;
}

/// The journal as the shell shows it (#7; split out of `shell.dart` for
/// #710): the calendar — the dock's pane where the window has room, the
/// Journal destination elsewhere — the strip over an entry, and what the
/// calendar reads: an entry's text, the tasks due on a day, an entry's
/// right-click menu.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/calendar/calendar_controller.dart';
import 'package:niman/src/calendar/calendar_file.dart';
import 'package:niman/src/calendar/calendar_occurrence_edits.dart';
import 'package:niman/src/calendar/calendar_store.dart';
import 'package:niman/src/calendar/calendar_writer.dart';
import 'package:niman/src/calendar/parser.dart';
import 'package:niman/src/core/settings/library_features.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/journal/journal_settings.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/todo/task_link_label.dart';
import 'package:niman/src/todo/todo_controller.dart';
import 'package:niman/src/todo/todo_store.dart';
import 'package:niman/src/ui/journal/journal_browser.dart';
import 'package:niman/src/ui/journal/journal_column.dart';
import 'package:niman/src/ui/journal/journal_controller.dart';
import 'package:niman/src/ui/journal/journal_day_page.dart';
import 'package:niman/src/ui/journal/journal_flow.dart';
import 'package:niman/src/ui/journal/journal_sources.dart';
import 'package:niman/src/ui/journal/journal_strip.dart';
import 'package:niman/src/ui/journal/journal_strip_tallies.dart';
import 'package:niman/src/ui/shell_navigation.dart';
import 'package:niman/src/ui/shell_navigation_state.dart';

/// Builds and opens the shell's journal views.
final class ShellJournalUi {
  /// Creates the views over [controller]'s library.
  new({
    required this.controller,
    required this.nav,
    required this.journal,
    required this.flow,
    required this.tasks,
    required this.calendar,
    required this.openEvent,
    required this.writeEvent,
    required this.editEvent,
    required this.skipEvent,
    required this.deleteEvent,
    required this.addTask,
    required this.knownTokens,
    required this.calendarFile,
    required this.dockRoom,
    required this.openDockJournal,
    required this.openTab,
    required this.pageOn,
    required this.openTasks,
    required this.showRowMenuAt,
  });

  /// The open library's session.
  final LibrarySession controller;

  /// Where the shell is: whether the Journal is the place, and on a day or on
  /// one of its entries.
  final ShellNavigationState nav;

  /// The journal's settings as they stand.
  final JournalSettings Function() journal;

  /// Opens and makes entries.
  final JournalFlow flow;

  /// The task list, whose due tasks the calendar shows under a day.
  final TodoController tasks;

  /// The calendar file, whose events the journal shows a day's own beside
  /// a day (#730).
  final CalendarController calendar;

  /// Opens an event's line in `calendar.txt`.
  final void Function(CalendarEntryEvent event) openEvent;

  /// Writes a new event onto a day (#730): what the Add event form saves
  /// through.
  final void Function(DateTime day, CalendarEventDraft event) writeEvent;

  /// Replaces an event with the draft the form handed over, the
  /// occurrences of a repeating one the scope names (#730, #1191).
  final void Function(
    CalendarEntryEvent entry,
    CalendarEventDraft event,
    CalendarOccurrenceScope scope,
  )
  editEvent;

  /// Leaves an occurrence of a repeating event out (#1191).
  final void Function(CalendarEntryEvent entry) skipEvent;

  /// Takes an event out of the file, the occurrences of a repeating one the
  /// scope names (#730, #1191).
  final void Function(CalendarEntryEvent entry, CalendarOccurrenceScope scope)
  deleteEvent;

  /// Opens the todo add with a day as its due date (#730).
  final void Function(DateTime day) addTask;

  /// The `+`/`@`/`#` tokens the two files already use, as they stand.
  final Set<String> Function() knownTokens;

  /// The calendar file as the shell last read it, for the form's preview.
  final CalendarFileContent? Function() calendarFile;

  /// Whether the window has room for the dock.
  final bool Function() dockRoom;

  /// Shows the dock on its journal pane.
  final VoidCallback openDockJournal;

  /// Goes to the Journal destination, as a tap on it does.
  final VoidCallback openTab;

  /// Whether the page of a place is on screen: the Journal's may stand beside
  /// the notes while another place is the tab.
  final bool Function(ShellTab place) pageOn;

  /// Opens the task list.
  final VoidCallback openTasks;

  /// Opens the tree's menu for a note at a position.
  final Future<void> Function(Note note, Offset position) showRowMenuAt;

  /// Whether the calendar file's events show under a day: the library has
  /// the calendar on (#1109).
  bool get _showsEvents =>
      controller.librarySettings.features.value.isOn(LibraryFeature.calendar);

  /// Whether the tasks due show under a day: the library has todo on.
  bool get _showsTasks =>
      controller.librarySettings.features.value.isOn(LibraryFeature.todo);

  /// What the Journal's column and day page read, besides the entries.
  JournalSources get _sources => JournalSources(
    eventsOn: _showsEvents ? _eventsOn : null,
    goalsOn: _showsEvents ? _goalsOn : null,
    eventDaysIn: _showsEvents ? _eventDaysIn : null,
    calendarChanged: _showsEvents ? calendar : null,
    onOpenEvent: _showsEvents ? openEvent : null,
    onEditEvent: _showsEvents ? editEvent : null,
    onSkipEvent: _showsEvents ? skipEvent : null,
    onDeleteEvent: _showsEvents ? deleteEvent : null,
    onAddEvent: _showsEvents ? writeEvent : null,
    calendarFile: _showsEvents ? calendarFile : null,
    dueOn: _showsTasks ? _tasksDueOn : null,
    doneOn: _showsTasks ? _tasksDoneOn : null,
    tasksChanged: _showsTasks ? tasks : null,
    onOpenTasks: _showsTasks ? openTasks : null,
    onAddTask: _showsTasks ? addTask : null,
    onEntryMenu: (day, position) => unawaited(_entryMenuAt(day, position)),
    knownTokens: knownTokens,
    eventTimesClock: journal().clockTimes,
  );

  /// The state the Journal's column and its day page share, made on first
  /// use and kept: a day chosen in the one is the other's at once.
  JournalController get _shared {
    final made = _sharedMade ??= _makeShared();
    return made
      ..today = journal().today(DateTime.now())
      ..revision = controller.revision;
  }

  JournalController? _sharedMade;

  JournalController _makeShared() {
    nav.tabListenable.addListener(_followEntry);
    return JournalController(
      entryDays: flow.entryDays,
      readEntry: _readEntry,
      today: journal().today(DateTime.now()),
      revision: controller.revision,
      isShown: _onJournal,
      shownChanges: nav.tabListenable,
    )..refresh();
  }

  /// What the Journal's column and page are drawn from besides the
  /// settings: the entries' revision and the day today is, which
  /// [_shared] hands the state each time a widget is made.
  (int, DateTime) get drawnFrom =>
      (controller.revision, journal().today(DateTime.now()));

  bool _onJournal() => nav.tab == ShellTab.journal || pageOn(ShellTab.journal);

  /// The day the Journal on screen speaks for; null when it is not on screen.
  DateTime? get dayShown => _onJournal() ? _sharedMade?.selected : null;

  /// The Journal's page is what the panes show.
  bool _onPage() => pageOn(ShellTab.journal);

  /// The day of the entry on screen is the day the Journal speaks for.
  void _followEntry() {
    final path = nav.journalEntry;
    final day = path == null ? null : journal().dayOfPath(path);
    if (day != null) _sharedMade?.select(day, showMonth: true);
  }

  /// The Journal place's column on a wide window, [headerHeight] tall at its
  /// head; [onPicked] hears a day or an entry picked in it.
  Widget column(
    BuildContext context, {
    required double headerHeight,
    required VoidCallback onPicked,
  }) => JournalColumn(
    controller: _shared,
    sources: _sources,
    headerHeight: headerHeight,
    isShown: _onJournal,
    shownChanges: nav.tabListenable,
    onPickDay: () {
      nav.showJournalPage();
      onPicked();
    },
    onOpenEntry: (day) {
      _shared.select(day);
      unawaited(flow.openFromCalendar(context, day));
      onPicked();
    },
  );

  /// The Journal place's page on a wide window: the day its column picked.
  Widget page(BuildContext context) => JournalDayPage(
    controller: _shared,
    sources: _sources,
    isShown: _onPage,
    shownChanges: nav.tabListenable,
    onOpenDay: (day, {confirmed = false}) =>
        unawaited(flow.openFromCalendar(context, day, confirmed: confirmed)),
  );

  /// Lets go of what the Journal's views share.
  void dispose() {
    nav.tabListenable.removeListener(_followEntry);
    _sharedMade?.dispose();
  }

  /// The calendar: the dock's pane, on [focusDay] when an entry is on
  /// screen, or the Journal destination's body when [large].
  Widget browser(
    BuildContext context, {
    DateTime? focusDay,
    bool large = false,
    bool shared = false,
    bool Function()? isShown,
    Listenable? shownChanges,
  }) => JournalBrowser(
    controller: shared ? _shared : null,
    large: large,
    isShown: isShown,
    shownChanges: shownChanges,
    today: journal().today(DateTime.now()),
    entryDays: flow.entryDays,
    readEntry: _readEntry,
    revision: controller.revision,
    onOpenDay: (day, {confirmed = false}) =>
        unawaited(flow.openFromCalendar(context, day, confirmed: confirmed)),
    eventsOn: _showsEvents ? _eventsOn : null,
    goalsOn: _showsEvents ? _goalsOn : null,
    eventDaysIn: _showsEvents ? _eventDaysIn : null,
    calendarChanged: _showsEvents ? calendar : null,
    onOpenEvent: _showsEvents ? openEvent : null,
    dueOn: _showsTasks ? _tasksDueOn : null,
    doneOn: _showsTasks ? _tasksDoneOn : null,
    tasksChanged: _showsTasks ? tasks : null,
    onOpenTasks: _showsTasks ? openTasks : null,
    knownTokens: knownTokens,
    eventTimesClock: journal().clockTimes,
    calendarFile: _showsEvents ? calendarFile() : null,
    onAddEvent: _showsEvents ? writeEvent : null,
    onAddTask: _showsTasks ? addTask : null,
    onEditEvent: _showsEvents ? editEvent : null,
    onSkipEvent: _showsEvents ? skipEvent : null,
    onDeleteEvent: _showsEvents ? deleteEvent : null,
    focusDay: focusDay,
    onEntryMenu: (day, position) => unawaited(_entryMenuAt(day, position)),
  );

  /// A recent journal entry's right-click menu (#619): the tree's own,
  /// for the entry's note — a new tab and beside among its actions.
  Future<void> _entryMenuAt(DateTime day, Offset position) async {
    final note = await controller.ops?.find(journal().entryPath(day));
    if (note == null) return;
    await showRowMenuAt(note, position);
  }

  /// The events of [day] as the calendar file reads them (#730).
  List<CalendarEntryEvent> _eventsOn(DateTime day) =>
      calendar.snapshot?.eventsFor(day) ?? const <CalendarEntryEvent>[];

  /// The days from [from] to [to] with events, the occurrences of the
  /// repeating ones among them: the dots of the month on screen (#1190).
  Set<DateTime> _eventDaysIn(DateTime from, DateTime to) =>
      calendar.snapshot?.eventDaysIn(from, to) ?? const <DateTime>{};

  /// The goals that apply to [day]: the week's, the month's, the year's,
  /// shown over its events (#730).
  List<CalendarLine> _goalsOn(DateTime day) => [
    for (final entry
        in calendar.snapshot?.goalsFor(day) ?? const <CalendarEntry>[])
      entry.line,
  ];

  /// The open tasks due on [day], as the task list reads them: what the
  /// journal's calendar shows under the day (#7).
  List<String> _tasksDueOn(DateTime day) => [
    for (final entry in tasks.snapshot?.todo ?? const <TodoEntry>[])
      if (!entry.task.completed && entry.task.due == day)
        taskPlainText(entry.task.description),
  ];

  /// The tasks completed on [day], from `done.txt`: what the weekly review
  /// lists (#1486).
  List<String> _tasksDoneOn(DateTime day) => [
    for (final entry in tasks.snapshot?.done ?? const <TodoEntry>[])
      if (entry.task.completionDate == day)
        taskPlainText(entry.task.description),
  ];

  /// The text of [day]'s journal entry, for the calendar's recent list.
  Future<String> _readEntry(DateTime day) async {
    final ops = controller.ops;
    if (ops == null) return '';
    return await ops.readNote(journal().entryPath(day));
  }

  /// The journal's calendar (#7): the dock's pane where the window has
  /// room for the dock, the Journal destination everywhere else.
  void showCalendar() {
    if (dockRoom()) {
      openDockJournal();
      return;
    }
    openTab();
  }

  /// The strip's day: the Journal's page while one of its entries is on
  /// screen, else the calendar.
  void _stripDay() {
    if (nav.journalEntryOpen) {
      nav.showJournalPage();
    } else {
      showCalendar();
    }
  }

  /// The journal's strip over [path] when it is an entry (#7), else null.
  Widget? header(BuildContext context, String path, {bool compact = false}) {
    // With the journal off its entries are ordinary notes (#1109).
    final features = controller.librarySettings.features.value;
    if (!features.isOn(LibraryFeature.journal)) return null;
    final settings = journal();
    final day = settings.dayOfPath(path);
    if (day == null) return null;
    return JournalStrip(
      day: day,
      today: settings.today(DateTime.now()),
      entryDays: flow.entryDays,
      onPrevious: () => unawaited(flow.openPrevious(context, day)),
      onNext: () => unawaited(flow.openNext(context, day)),
      onDay: _stripDay,
      // The phone's strip has no room for them, and its page is one tab away.
      tallies: compact
          ? null
          : JournalStripTallies(
              day: day,
              sources: _sources,
              onPressed: _stripDay,
            ),
      revision: controller.revision,
      compact: compact,
    );
  }
}

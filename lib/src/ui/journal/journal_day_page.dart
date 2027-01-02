/// The Journal place's page on a wide window: the day picked in its column,
/// with the day's entry, its events and its tasks, then what the entries say
/// of the journal — the weekly review, the streak, this day in other years.
///
/// It reads nothing and builds nothing while it is out of sight. What it
/// derives from a day — the events, the goals, the tasks due, the entry's
/// first words — is derived when the day changes, the calendar or the task
/// list does, or the entries are read, never on a build.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/calendar/calendar_store.dart';
import 'package:niman/src/calendar/parser.dart';
import 'package:niman/src/journal/journal_summary.dart';
import 'package:niman/src/ui/action_sheet.dart';
import 'package:niman/src/ui/date_text.dart';
import 'package:niman/src/ui/journal/journal_controller.dart';
import 'package:niman/src/ui/journal/journal_day_actions.dart';
import 'package:niman/src/ui/journal/journal_day_entry.dart';
import 'package:niman/src/ui/journal/journal_day_events.dart';
import 'package:niman/src/ui/journal/journal_day_section.dart';
import 'package:niman/src/ui/journal/journal_due_tasks.dart';
import 'package:niman/src/ui/journal/journal_insights.dart';
import 'package:niman/src/ui/journal/journal_sources.dart';
import 'package:niman/src/ui/pointer_density.dart';
import 'package:niman/src/ui/strings.dart';

/// The day page.
final class JournalDayPage extends StatefulWidget {
  /// The page of [controller]'s selected day.
  ///
  /// [onOpenDay] opens a day's entry, making it after asking when there is
  /// none — or without asking when the making was `confirmed` by a button.
  /// [isShown] and [shownChanges] say when the page is on screen.
  const new({
    required this.controller,
    required this.sources,
    required this.onOpenDay,
    this.isShown,
    this.shownChanges,
    super.key,
  });

  /// The width the page reads at, left aligned.
  static const double readingWidth = 660;

  /// The journal's state, shared with its column.
  final JournalController controller;

  /// What the page reads and writes besides the entries.
  final JournalSources sources;

  /// Opens a day's entry.
  final void Function(DateTime day, {bool confirmed}) onOpenDay;

  /// Whether the page is on screen; null for one that always is.
  final bool Function()? isShown;

  /// Fires when [isShown] may have changed.
  final Listenable? shownChanges;

  @override
  State<JournalDayPage> createState() => _JournalDayPageState();
}

final class _JournalDayPageState extends State<JournalDayPage> {
  DateTime? _day;
  bool _dirty = true;
  bool _stale = false;
  List<CalendarEntryEvent> _events = const [];
  List<CalendarLine> _goals = const [];
  List<String> _due = const [];

  /// The day the entry's first words were last asked for, and for which
  /// entries; the words themselves, and the day they are of.
  DateTime? _textDay;
  int _textVersion = -1;
  DateTime? _textFor;
  String? _text;

  /// What the page drew last, which stands in for it while it is hidden.
  Widget? _built;

  JournalController get _journal => widget.controller;

  bool get _shown => widget.isShown?.call() ?? true;

  @override
  void initState() {
    super.initState();
    _journal.addListener(_changed);
    widget.sources.calendarChanged?.addListener(_dataChanged);
    widget.sources.tasksChanged?.addListener(_dataChanged);
    widget.shownChanges?.addListener(_shownChanged);
  }

  @override
  void didUpdateWidget(covariant JournalDayPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_changed);
      widget.controller.addListener(_changed);
      _dirty = true;
    }
    if (oldWidget.sources.calendarChanged != widget.sources.calendarChanged) {
      oldWidget.sources.calendarChanged?.removeListener(_dataChanged);
      widget.sources.calendarChanged?.addListener(_dataChanged);
      _dirty = true;
    }
    if (oldWidget.sources.tasksChanged != widget.sources.tasksChanged) {
      oldWidget.sources.tasksChanged?.removeListener(_dataChanged);
      widget.sources.tasksChanged?.addListener(_dataChanged);
      _dirty = true;
    }
    if (oldWidget.shownChanges != widget.shownChanges) {
      oldWidget.shownChanges?.removeListener(_shownChanged);
      widget.shownChanges?.addListener(_shownChanged);
    }
  }

  @override
  void dispose() {
    _journal.removeListener(_changed);
    widget.sources.calendarChanged?.removeListener(_dataChanged);
    widget.sources.tasksChanged?.removeListener(_dataChanged);
    widget.shownChanges?.removeListener(_shownChanged);
    super.dispose();
  }

  void _changed() {
    if (_shown) {
      setState(() {});
    } else {
      _stale = true;
    }
  }

  void _dataChanged() {
    _dirty = true;
    _changed();
  }

  void _shownChanged() {
    if (!_stale || !_shown) return;
    _stale = false;
    setState(() {});
  }

  /// Derives what the page shows from the day, once per change of it.
  void _derive(DateTime day) {
    if (!_dirty && day == _day) return;
    _dirty = false;
    _day = day;
    final sources = widget.sources;
    _events = sources.eventsOn?.call(day) ?? const <CalendarEntryEvent>[];
    _goals = sources.goalsOn?.call(day) ?? const <CalendarLine>[];
    _due = sources.dueOn?.call(day) ?? const <String>[];
  }

  /// Reads the entry's first words when the day, or the entries, changed.
  void _deriveText(DateTime day) {
    if (!_journal.loaded || !_journal.daySet.contains(day)) return;
    if (_textDay == day && _textVersion == _journal.version) return;
    _textDay = day;
    _textVersion = _journal.version;
    unawaited(_readText(day));
  }

  Future<void> _readText(DateTime day) async {
    String text;
    try {
      text = journalSummary(await _journal.readEntry(day), max: 240);
    } on Object {
      text = '';
    }
    if (!mounted || _textDay != day) return;
    _text = text;
    _textFor = day;
    _changed();
  }

  @override
  Widget build(BuildContext context) {
    if (!_shown) {
      _stale = true;
      return _built ?? const SizedBox.shrink();
    }
    _stale = false;
    final day = _journal.selected;
    _derive(day);
    _deriveText(day);
    return _built = _page(context, day);
  }

  Widget _page(BuildContext context, DateTime day) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final sources = widget.sources;
    final hasEntry = _journal.daySet.contains(day);
    final heading = theme.textTheme.labelSmall?.copyWith(
      color: scheme.onSurfaceVariant,
      letterSpacing: 0.6,
    );
    final actions = JournalDayActions(sources: sources, day: () => day);
    return ListView(
      key: const Key('journal-day-page'),
      padding: const EdgeInsets.fromLTRB(28, 20, 28, 32),
      children: [
        Align(
          alignment: Alignment.topLeft,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: JournalDayPage.readingWidth,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _title(context, day),
                JournalDaySection(
                  title: AppStrings.journalDayEntry,
                  child: JournalDayEntry(
                    loaded: _journal.loaded,
                    hasEntry: hasEntry,
                    text: _textFor == day ? _text : null,
                    onPressed: () => widget.onOpenDay(day, confirmed: true),
                  ),
                ),
                if (sources.eventsOn != null)
                  JournalDaySection(
                    title: AppStrings.journalEvents,
                    action: sources.onAddEvent == null
                        ? null
                        : Builder(
                            builder: (button) => JournalSectionButton(
                              key: const Key('journal-page-add-event'),
                              icon: Icons.add,
                              label: AppStrings.calendarAddEvent,
                              onPressed: () => actions.openForm(
                                context,
                                day: day,
                                anchor: menuAnchorOf(button),
                              ),
                            ),
                          ),
                    child: JournalDayEvents(
                      headed: false,
                      goals: _goals,
                      events: _events,
                      heading: heading,
                      eventTimesClock: sources.eventTimesClock,
                      onTapEvent: (entry, row) =>
                          actions.tapEvent(context, entry, row),
                      onEventMenu: pointerDense(theme)
                          ? (entry, at) => actions.openMenu(context, entry, at)
                          : null,
                    ),
                  ),
                if (sources.dueOn != null)
                  JournalDaySection(
                    title: AppStrings.journalDayTasks,
                    action: sources.onAddTask == null
                        ? null
                        : JournalSectionButton(
                            key: const Key('journal-page-add-task'),
                            icon: Icons.add,
                            label: AppStrings.todoAddTooltip,
                            onPressed: () => sources.onAddTask!(day),
                          ),
                    child: JournalDueTasks(
                      headed: false,
                      day: day,
                      tasks: _due,
                      heading: heading,
                      onOpenTasks: sources.onOpenTasks,
                    ),
                  ),
                // Last: what depends on the entries arrives under the rest.
                if (_journal.loaded)
                  JournalInsights(
                    days: _journal.days,
                    today: _journal.today,
                    readEntry: _journal.readEntry,
                    onOpenDay: widget.onOpenDay,
                    heading: heading,
                    eventsOn: sources.eventsOn,
                    doneOn: sources.doneOn,
                    eventTimesClock: sources.eventTimesClock,
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// The day as a title, "today" beside it when it is.
  Widget _title(BuildContext context, DateTime day) {
    final theme = Theme.of(context);
    final today = _journal.today;
    final label = dateText(
      day,
      weekday: true,
      year: day.year != today.year,
      long: true,
    );
    return Wrap(
      spacing: 12,
      crossAxisAlignment: WrapCrossAlignment.end,
      children: [
        Text(
          label,
          key: const Key('journal-page-title'),
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        if (day == today)
          Padding(
            padding: const EdgeInsets.only(bottom: 3),
            child: Text(
              MaterialLocalizations.of(context).currentDateLabel,
              key: const Key('journal-page-today'),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
      ],
    );
  }
}

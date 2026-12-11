/// The journal's weekly review (#1486): the week's entries, events and tasks
/// done, a week at a time, from what the journal, the calendar file and
/// `done.txt` already hold.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/calendar/calendar_store.dart';
import 'package:niman/src/calendar/time_display.dart';
import 'package:niman/src/journal/journal_insights.dart';
import 'package:niman/src/journal/journal_summary.dart';
import 'package:niman/src/ui/line_runs.dart';
import 'package:niman/src/ui/strings.dart';

/// Opens the review on the week holding [today].
///
/// [days] are the days with an entry, [readEntry] reads one; [eventsOn] and
/// [doneOn] give a day's events and the tasks completed on it, or are null
/// where the library has the calendar or the todo list off.
Future<void> showJournalWeekReview(
  BuildContext context, {
  required DateTime today,
  required List<DateTime> days,
  required Future<String> Function(DateTime day) readEntry,
  required void Function(DateTime day) onOpenDay,
  List<CalendarEntryEvent> Function(DateTime day)? eventsOn,
  List<String> Function(DateTime day)? doneOn,
  bool eventTimesClock = false,
}) => showDialog<void>(
  context: context,
  builder: (context) => Dialog(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 480, maxHeight: 640),
      child: JournalWeekReview(
        today: today,
        days: days,
        readEntry: readEntry,
        onOpenDay: (day) {
          Navigator.of(context).pop();
          onOpenDay(day);
        },
        eventsOn: eventsOn,
        doneOn: doneOn,
        eventTimesClock: eventTimesClock,
      ),
    ),
  ),
);

/// The review's content: a week, and arrows to its neighbours.
final class JournalWeekReview extends StatefulWidget {
  /// The review of the week holding [today]; its fields are those of
  /// [showJournalWeekReview].
  const new({
    required this.today,
    required this.days,
    required this.readEntry,
    required this.onOpenDay,
    this.eventsOn,
    this.doneOn,
    this.eventTimesClock = false,
    super.key,
  });

  /// The day the first week shown holds.
  final DateTime today;

  /// The days with an entry.
  final List<DateTime> days;

  /// Reads a day's entry.
  final Future<String> Function(DateTime day) readEntry;

  /// Opens a day's entry.
  final void Function(DateTime day) onOpenDay;

  /// A day's events; null for a library without the calendar.
  final List<CalendarEntryEvent> Function(DateTime day)? eventsOn;

  /// The tasks completed on a day; null for a library without the todo list.
  final List<String> Function(DateTime day)? doneOn;

  /// Whether an event's time reads as a clock.
  final bool eventTimesClock;

  @override
  State<JournalWeekReview> createState() => _JournalWeekReviewState();
}

final class _JournalWeekReviewState extends State<JournalWeekReview> {
  DateTime? _start;
  Map<DateTime, String> _summaries = const {};

  DateTime _week(BuildContext context) =>
      _start ??
      journalWeekStart(
        widget.today,
        MaterialLocalizations.of(context).firstDayOfWeekIndex,
      );

  void _move(BuildContext context, int weeks) {
    final start = _week(context);
    setState(() {
      _start = DateTime(start.year, start.month, start.day + 7 * weeks);
      _summaries = const {};
    });
    unawaited(_read(_start!));
  }

  Future<void> _read(DateTime start) async {
    final out = <DateTime, String>{};
    for (final day in journalWeekDays(start)) {
      if (!widget.days.contains(day)) continue;
      try {
        out[day] = journalSummary(await widget.readEntry(day));
      } on Object {
        out[day] = '';
      }
    }
    if (mounted && _start == start) setState(() => _summaries = out);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_start == null) {
      final start = _week(context);
      _start = start;
      unawaited(_read(start));
    }
  }

  @override
  Widget build(BuildContext context) {
    final words = MaterialLocalizations.of(context);
    final theme = Theme.of(context);
    final start = _week(context);
    final week = journalWeekDays(start);
    final heading = theme.textTheme.labelSmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
      letterSpacing: 0.6,
    );
    final rows = <Widget>[];
    for (final day in week) {
      final events = widget.eventsOn?.call(day) ?? const <CalendarEntryEvent>[];
      final done = widget.doneOn?.call(day) ?? const <String>[];
      final entry = widget.days.contains(day);
      if (!entry && events.isEmpty && done.isEmpty) continue;
      rows.add(
        Padding(
          key: Key('journal-week-day-${day.month}-${day.day}'),
          padding: const EdgeInsets.only(top: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                words.formatMediumDate(day),
                style: theme.textTheme.titleSmall,
              ),
              if (entry)
                InkWell(
                  onTap: () => widget.onOpenDay(day),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Text(
                      _summaries[day]?.isNotEmpty ?? false
                          ? _summaries[day]!
                          : words.formatShortDate(day),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              for (final event in events)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 56,
                      child: Text(
                        calendarTimeText(
                          event.event.time,
                          asClock: widget.eventTimesClock,
                          day: event.day,
                        ),
                        style: theme.textTheme.bodySmall,
                      ),
                    ),
                    Expanded(child: calendarEventText(context, event.event)),
                  ],
                ),
              if (done.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(AppStrings.journalTasksDone.toUpperCase(), style: heading),
                for (final task in done)
                  Row(
                    children: [
                      const Icon(Icons.check_box_outlined, size: 16),
                      const SizedBox(width: 6),
                      Expanded(child: Text(task)),
                    ],
                  ),
              ],
            ],
          ),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            AppStrings.journalWeeklyReview,
            style: theme.textTheme.titleMedium,
          ),
          Row(
            children: [
              IconButton(
                key: const Key('journal-week-previous'),
                tooltip: AppStrings.journalPrevious,
                icon: const Icon(Icons.chevron_left),
                onPressed: () => _move(context, -1),
              ),
              Expanded(
                child: Text(
                  '${words.formatShortDate(week.first)} – '
                  '${words.formatShortDate(week.last)}',
                  key: const Key('journal-week-range'),
                  textAlign: TextAlign.center,
                ),
              ),
              IconButton(
                key: const Key('journal-week-next'),
                tooltip: AppStrings.journalNext,
                icon: const Icon(Icons.chevron_right),
                onPressed: () => _move(context, 1),
              ),
            ],
          ),
          Flexible(
            child: rows.isEmpty
                ? Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Text(
                      AppStrings.journalWeekEmpty,
                      key: const Key('journal-week-empty'),
                      textAlign: TextAlign.center,
                    ),
                  )
                : ListView(shrinkWrap: true, children: rows),
          ),
        ],
      ),
    );
  }
}

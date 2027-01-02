/// The goals and the events of the day the journal browser speaks for
/// (#730): the goals over the events, each event with its time, its text
/// and its reminder.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/calendar/calendar_store.dart';
import 'package:niman/src/calendar/parser.dart';
import 'package:niman/src/calendar/time_display.dart';
import 'package:niman/src/core/theme_tokens.dart';
import 'package:niman/src/ui/action_sheet.dart';
import 'package:niman/src/ui/journal/journal_goal_label.dart';
import 'package:niman/src/ui/line_runs.dart';
import 'package:niman/src/ui/repeat_label.dart';
import 'package:niman/src/ui/strings.dart';

/// A day's goals and events, or nothing when it has neither.
final class JournalDayEvents extends StatelessWidget {
  /// The [goals] and [events] of one day, under labels in [heading].
  ///
  /// [onTapEvent] is an event's tap, null for none; [onEventMenu], when
  /// given, opens an event's menu at a right click or a long press.
  const new({
    required this.goals,
    required this.events,
    required this.heading,
    this.eventTimesClock = false,
    this.headed = true,
    this.onTapEvent,
    this.onEventMenu,
    super.key,
  });

  /// The goals that apply to the day, shown over its events.
  final List<CalendarLine> goals;

  /// The day's events, in the order the journal shows them.
  final List<CalendarEntryEvent> events;

  /// The style of the section's labels.
  final TextStyle? heading;

  /// Whether an event's time is read as a clock (`09:00–12:00`) rather
  /// than as the file writes it (`9-12`) (#730).
  final bool eventTimesClock;

  /// Whether the list carries its own label and room above it. A page that
  /// heads the section itself says no.
  final bool headed;

  /// An event's tap, with the row's rectangle on screen; null leaves the
  /// rows without one.
  final void Function(CalendarEntryEvent entry, Rect? row)? onTapEvent;

  /// Opens an event's menu at a global position; null offers none.
  final void Function(CalendarEntryEvent entry, Offset position)? onEventMenu;

  @override
  Widget build(BuildContext context) {
    if (goals.isEmpty && events.isEmpty) {
      return const SizedBox.shrink();
    }
    final timeWidth = _timeWidth(context);
    return Column(
      key: const Key('journal-events'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (headed) const SizedBox(height: 12),
        for (final goal in goals) _goalRow(context, goal, heading),
        if (events.isNotEmpty) ...[
          if (headed) ...[
            const SizedBox(height: 8),
            Text(AppStrings.journalEvents.toUpperCase(), style: heading),
          ],
          for (final event in events) _eventRow(context, event, timeWidth),
        ],
      ],
    );
  }

  /// One of the day's goals (#730): what it covers, and what it says. The
  /// goal's own tokens wear the editor's colours, so a line reads the same
  /// in both places.
  Widget _goalRow(BuildContext context, CalendarLine goal, TextStyle? style) {
    final text = goal.goalText;
    if (text == null) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final goalStyle = style?.copyWith(
      color:
          theme.extension<SyntaxColors>()?.calendarGoal ??
          theme.colorScheme.tertiary,
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 64,
            child: Text(
              journalGoalLabel(goal),
              style: goalStyle,
              textAlign: TextAlign.end,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: lineText(context, text, calendarLineRuns(goal.tokens)),
          ),
        ],
      ),
    );
  }

  String _timeOf(CalendarEntryEvent entry) => calendarTimeText(
    entry.event.time,
    asClock: eventTimesClock,
    day: entry.day,
  );

  TextStyle? _timeStyle(ThemeData theme) => theme.textTheme.bodySmall?.copyWith(
    color:
        theme.extension<SyntaxColors>()?.calendarTime ??
        theme.colorScheme.tertiary,
    fontFeatures: const [FontFeature.tabularFigures()],
  );

  /// The width of the times' column: the day's longest time on one line, so
  /// the events' texts start under each other. Never so wide that a time
  /// written by hand, or a text scaled up, leaves the events no room.
  double _timeWidth(BuildContext context) {
    final bold = MediaQuery.boldTextOf(context)
        ? const TextStyle(fontWeight: FontWeight.bold)
        : null;
    final style = _timeStyle(Theme.of(context))?.merge(bold);
    var widest = 56.0;
    for (final event in events) {
      final width = TextPainter.computeWidth(
        text: TextSpan(text: _timeOf(event), style: style),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
      );
      if (width > widest) widest = width;
    }
    return widest.ceilToDouble().clamp(56, 160);
  }

  /// An event's row (#730): its time as written, then its text with the
  /// tokens coloured and an aside dimmed, and a bell for its reminder.
  Widget _eventRow(
    BuildContext context,
    CalendarEntryEvent entry,
    double timeWidth,
  ) {
    final theme = Theme.of(context);
    final event = entry.event;
    final onTap = onTapEvent;
    final tile = Builder(
      builder: (row) => ListTile(
        key: Key('journal-event-${entry.lineIndex}-${event.start}'),
        dense: true,
        contentPadding: EdgeInsets.zero,
        leading: SizedBox(
          width: timeWidth,
          child: Text(
            _timeOf(entry),
            textAlign: TextAlign.end,
            style: _timeStyle(theme),
          ),
        ),
        title: calendarEventText(context, event),
        // An event that repeats says by what, on every day it shows (#1190).
        subtitle: entry.recurrence == null
            ? null
            : RepeatLabel(
                key: Key(
                  'journal-event-repeat-${entry.lineIndex}-${event.start}',
                ),
                rule: entry.recurrence!.rule,
              ),
        trailing: event.reminder == null
            ? null
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.notifications_outlined,
                    size: 14,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 2),
                  Text(event.reminder!, style: theme.textTheme.bodySmall),
                ],
              ),
        onTap: onTap == null ? null : () => onTap(entry, menuAnchorOf(row)),
      ),
    );
    // The dock has no sheet: a right click, or a long press on a touch
    // screen that has the dock, opens the event's menu (#1191).
    final menu = onEventMenu;
    if (menu == null) return tile;
    return GestureDetector(
      onSecondaryTapUp: (details) => menu(entry, details.globalPosition),
      onLongPressStart: (details) => menu(entry, details.globalPosition),
      child: tile,
    );
  }
}

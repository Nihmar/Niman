/// The Home's events tile (#730): the day's goals over its events, read
/// from `calendar.txt` — the same file, and the same parse, as the
/// journal's own section.
library;

import 'dart:math';

import 'package:flutter/material.dart';
import 'package:niman/src/calendar/calendar_store.dart';
import 'package:niman/src/calendar/time_display.dart';
import 'package:niman/src/core/theme_tokens.dart';
import 'package:niman/src/ui/home/home_host.dart';
import 'package:niman/src/ui/home/home_tile_frame.dart';
import 'package:niman/src/ui/home/home_tile_room.dart';
import 'package:niman/src/ui/journal/journal_goal_label.dart';
import 'package:niman/src/ui/line_runs.dart';
import 'package:niman/src/ui/repeat_label.dart';
import 'package:niman/src/ui/strings.dart';

/// Today's events.
final class EventsTodayTile extends StatelessWidget {
  /// The tile over [host]'s calendar file.
  const new({required this.host, super.key});

  /// The shell's side of the Home.
  final HomeHost host;

  /// How many events the tile lists: what a short tile has room for.
  static const int limit = 4;

  static const double _rowHeight = 28;

  /// How many letters of a time the narrow column holds.
  static const int _shortTime = 7;

  String _timeOf(CalendarEntryEvent event) => calendarTimeText(
    event.event.time,
    asClock: host.clockEventTimes(),
    day: event.day,
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListenableBuilder(
      listenable: host.calendar,
      builder: (context, _) {
        final snapshot = host.calendar.snapshot;
        final today = DateTime.now();
        final goals = snapshot?.goalsFor(today) ?? const <CalendarEntry>[];
        final events =
            snapshot?.eventsFor(today) ?? const <CalendarEntryEvent>[];
        if (goals.isEmpty && events.isEmpty) {
          return HomeTileEmpty(AppStrings.homeEventsEmpty);
        }
        final time = theme.extension<SyntaxColors>()?.calendarTime;
        // A goal is its label in the goal's green, then what it says in
        // the tile's own muted body, its tokens in the editor's colours
        // (#730).
        final muted = theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        );
        final goalColour =
            theme.extension<SyntaxColors>()?.calendarGoal ??
            theme.colorScheme.tertiary;
        return InkWell(
          key: const Key('home-events-open'),
          onTap: host.openJournal,
          borderRadius: BorderRadius.circular(6),
          child: LayoutBuilder(
            builder: (context, box) {
              final scaler = MediaQuery.textScalerOf(context);
              // A short tile keeps a row for an event under the goals.
              final goalLines =
                  (box.maxHeight - (events.isEmpty ? 0 : _rowHeight)) ~/
                  scaler.scale(
                    (muted?.fontSize ?? 12) * (muted?.height ?? 1.4),
                  );
              // `14:30-15:30` asks for more than `9-12`, and has it where the
              // event beside it keeps its room.
              final long = events
                  .take(limit)
                  .any((e) => _timeOf(e).length > _shortTime);
              final timeWidth = min(
                scaler.scale(long ? 72 : 48),
                box.maxWidth * 0.4,
              );
              final repeats = homeTileHolds(context, box.maxWidth, 220);
              // Not scrollable: a tile shows what its height holds.
              return ListView(
                padding: EdgeInsets.zero,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  for (final goal in goals.take(max(0, goalLines)))
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: '${journalGoalLabel(goal.line)} · ',
                            style: muted?.copyWith(color: goalColour),
                          ),
                          ...lineSpans(
                            context,
                            goal.line.goalText ?? '',
                            calendarLineRuns(goal.line.tokens),
                            base: muted,
                          ),
                        ],
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  for (final event in events.take(limit))
                    SizedBox(
                      height: _rowHeight,
                      child: InkWell(
                        key: Key(
                          'home-event-${event.lineIndex}-${event.event.start}',
                        ),
                        onTap: () => host.openEvent(event),
                        borderRadius: BorderRadius.circular(4),
                        child: Row(
                          children: [
                            SizedBox(
                              width: timeWidth,
                              // A long time shrinks: cut, it is another hour.
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerRight,
                                child: Text(
                                  _timeOf(event),
                                  maxLines: 1,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: time ?? theme.colorScheme.tertiary,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              flex: 3,
                              child: Text(
                                event.event.text,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            // A repeating event says by what (#1190).
                            if (event.recurrence case final recurrence?
                                when repeats) ...[
                              const SizedBox(width: 8),
                              Flexible(
                                flex: 2,
                                child: RepeatLabel(
                                  key: Key(
                                    'home-event-repeat-${event.lineIndex}-'
                                    '${event.event.start}',
                                  ),
                                  rule: recurrence.rule,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        );
      },
    );
  }
}

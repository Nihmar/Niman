/// What the journal browser says of the entries (#1486): the streak of days
/// written, the entries of this date in earlier years, and the way to the
/// weekly review.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/calendar/calendar_store.dart';
import 'package:niman/src/journal/journal_insights.dart';
import 'package:niman/src/journal/journal_summary.dart';
import 'package:niman/src/ui/journal/journal_week_review.dart';
import 'package:niman/src/ui/strings.dart';

/// The streak, **On this day** and **Weekly review**, nothing where the
/// journal has no entry to say them of.
final class JournalInsights extends StatefulWidget {
  /// The insights of [days], the days with an entry, on [today].
  ///
  /// [readEntry] reads an entry for its first words, [onOpenDay] opens it;
  /// [heading] styles the section's label. [eventsOn] and [doneOn] feed
  /// the weekly review.
  const new({
    required this.days,
    required this.today,
    required this.readEntry,
    required this.onOpenDay,
    required this.heading,
    this.eventsOn,
    this.doneOn,
    this.eventTimesClock = false,
    super.key,
  });

  /// The days with an entry, oldest first.
  final List<DateTime> days;

  /// The journal's day now.
  final DateTime today;

  /// Reads a day's entry.
  final Future<String> Function(DateTime day) readEntry;

  /// Opens a day's entry.
  final void Function(DateTime day) onOpenDay;

  /// The style of the section's label.
  final TextStyle? heading;

  /// A day's events, for the review.
  final List<CalendarEntryEvent> Function(DateTime day)? eventsOn;

  /// The tasks completed on a day, for the review.
  final List<String> Function(DateTime day)? doneOn;

  /// Whether an event's time reads as a clock.
  final bool eventTimesClock;

  @override
  State<JournalInsights> createState() => _JournalInsightsState();
}

final class _JournalInsightsState extends State<JournalInsights> {
  Map<DateTime, String> _summaries = const {};

  @override
  void initState() {
    super.initState();
    unawaited(_read());
  }

  @override
  void didUpdateWidget(covariant JournalInsights oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.days != widget.days || oldWidget.today != widget.today) {
      unawaited(_read());
    }
  }

  Future<void> _read() async {
    final out = <DateTime, String>{};
    for (final day in journalOnThisDay(widget.days, widget.today)) {
      try {
        out[day] = journalSummary(await widget.readEntry(day));
      } on Object {
        out[day] = '';
      }
    }
    if (mounted) setState(() => _summaries = out);
  }

  @override
  Widget build(BuildContext context) {
    final streak = journalStreak(widget.days, widget.today);
    final before = journalOnThisDay(widget.days, widget.today);
    final words = MaterialLocalizations.of(context);
    return Column(
      key: const Key('journal-insights'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (streak > 0)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.local_fire_department_outlined, size: 18),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      AppStrings.journalStreak(streak),
                      key: const Key('journal-streak'),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            TextButton.icon(
              key: const Key('journal-weekly-review'),
              onPressed: () => unawaited(
                showJournalWeekReview(
                  context,
                  today: widget.today,
                  days: widget.days,
                  readEntry: widget.readEntry,
                  onOpenDay: widget.onOpenDay,
                  eventsOn: widget.eventsOn,
                  doneOn: widget.doneOn,
                  eventTimesClock: widget.eventTimesClock,
                ),
              ),
              icon: const Icon(Icons.view_week_outlined, size: 18),
              label: Text(AppStrings.journalWeeklyReview),
            ),
          ],
        ),
        if (before.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            AppStrings.journalOnThisDay.toUpperCase(),
            style: widget.heading,
          ),
          for (final day in before)
            ListTile(
              key: Key('journal-on-this-day-${day.year}'),
              dense: true,
              contentPadding: EdgeInsets.zero,
              leading: SizedBox(
                width: 48,
                child: Text('${day.year}', textAlign: TextAlign.center),
              ),
              title: Text(
                _summaries[day]?.isNotEmpty ?? false
                    ? _summaries[day]!
                    : words.formatShortDate(day),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              onTap: () => widget.onOpenDay(day),
            ),
        ],
      ],
    );
  }
}

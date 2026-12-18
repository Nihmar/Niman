/// The Journal place's left column: the month — its name and arrows at the
/// height of the panes' tab row — the days with an entry marked, a way back
/// to today, and the latest entries.
///
/// A tap on a day picks it for the page beside the column; a row opens that
/// entry. The weekly review, the streak and this day in other years are the
/// page's, under the day.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/ui/column_header.dart';
import 'package:niman/src/ui/journal/journal_calendar.dart';
import 'package:niman/src/ui/journal/journal_column_row.dart';
import 'package:niman/src/ui/journal/journal_controller.dart';
import 'package:niman/src/ui/journal/journal_month.dart';
import 'package:niman/src/ui/journal/journal_sources.dart';
import 'package:niman/src/ui/pointer_density.dart';
import 'package:niman/src/ui/strings.dart';

/// The column of the Journal place.
final class JournalColumn extends StatelessWidget {
  /// The column over [controller], under a header [headerHeight] tall — the
  /// panes' tab row's, so the two rules meet.
  ///
  /// [onPickDay] hears a day picked, or today asked for: the page beside the
  /// column shows it. [onOpenEntry] opens a day's entry. [isShown] and
  /// [shownChanges] say when the column is on screen.
  const new({
    required this.controller,
    required this.sources,
    required this.headerHeight,
    required this.onPickDay,
    required this.onOpenEntry,
    this.isShown,
    this.shownChanges,
    super.key,
  });

  /// The journal's state, shared with its page.
  final JournalController controller;

  /// What the column reads besides the entries: the days with an event, and
  /// a row's menu.
  final JournalSources sources;

  /// The header's height.
  final double headerHeight;

  /// Called after a day was picked in the column.
  final VoidCallback onPickDay;

  /// Opens a day's entry.
  final void Function(DateTime day) onOpenEntry;

  /// Whether the column is on screen; null for one that always is.
  final bool Function()? isShown;

  /// Fires when [isShown] may have changed.
  final Listenable? shownChanges;

  void _pick(DateTime day) {
    controller.select(day);
    onPickDay();
  }

  void _today() {
    controller.toToday();
    onPickDay();
  }

  @override
  Widget build(BuildContext context) {
    final words = MaterialLocalizations.of(context);
    return Column(
      children: [
        ListenableBuilder(
          listenable: controller,
          builder: (context, _) => ColumnHeader(
            name: 'journal',
            title: words.formatMonthYear(controller.month),
            height: headerHeight,
            tools: JournalMonthButtons(
              month: controller.month,
              onMonth: controller.showMonth,
            ),
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: ListView(
            key: const Key('journal-column-list'),
            padding: const EdgeInsets.fromLTRB(6, 8, 6, 12),
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: JournalMonth(
                  controller: controller,
                  onDay: _pick,
                  eventDaysIn: sources.eventDaysIn,
                  calendarChanged: sources.calendarChanged,
                  isShown: isShown,
                  shownChanges: shownChanges,
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(2, 4, 0, 0),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    key: const Key('journal-column-today'),
                    onPressed: _today,
                    icon: const Icon(Icons.today_outlined, size: 18),
                    label: Text(words.currentDateLabel),
                  ),
                ),
              ),
              ListenableBuilder(
                listenable: controller,
                builder: (context, _) => _recent(context),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// The latest entries, under their heading: nothing before the entries
  /// are read, so that what the column shows first never moves.
  Widget _recent(BuildContext context) {
    final latest = controller.latest;
    if (!controller.loaded || latest.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final height = thumbDense(theme) ? 48.0 : 34.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          key: const Key('journal-column-recent'),
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
          child: Text(
            AppStrings.journalRecent,
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        for (final day in latest)
          JournalColumnRow(
            key: Key(
              'journal-column-recent-${day.year}-${day.month}-${day.day}',
            ),
            day: day,
            summary: controller.summaryOf(day),
            height: height,
            selected: day == controller.selected,
            onPressed: () => onOpenEntry(day),
            onMenu: switch (sources.onEntryMenu) {
              final menu? => (position) => menu(day, position),
              null => null,
            },
          ),
      ],
    );
  }
}

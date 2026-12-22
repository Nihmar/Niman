/// A month of the journal (#7, mockups B and 5): the days in a grid, a
/// dot under each day with an entry, today ringed, one day selected.
///
/// Presentation only: which days have an entry, which one is selected
/// and what a tap does are the caller's.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

/// A 4 px dot under a day.
Widget _dot({required Key key, required Color color}) => Container(
  key: key,
  width: 4,
  height: 4,
  decoration: BoxDecoration(shape: BoxShape.circle, color: color),
);

/// The arrows to the month before and the month after [month].
final class JournalMonthButtons extends StatelessWidget {
  /// The arrows of [month]; [onMonth] hears the first day of the one picked.
  const new({required this.month, required this.onMonth, super.key});

  /// A day of the month shown.
  final DateTime month;

  /// Called with the first day of the month to show instead.
  final ValueChanged<DateTime> onMonth;

  @override
  Widget build(BuildContext context) {
    final words = MaterialLocalizations.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          key: const Key('journal-month-previous'),
          tooltip: words.previousMonthTooltip,
          visualDensity: VisualDensity.compact,
          icon: const Icon(Icons.chevron_left),
          onPressed: () => onMonth(DateTime(month.year, month.month - 1)),
        ),
        IconButton(
          key: const Key('journal-month-next'),
          tooltip: words.nextMonthTooltip,
          visualDensity: VisualDensity.compact,
          icon: const Icon(Icons.chevron_right),
          onPressed: () => onMonth(DateTime(month.year, month.month + 1)),
        ),
      ],
    );
  }
}

/// One month's grid.
final class JournalCalendar extends StatelessWidget {
  /// [month] (any day in it), with [entries] dotted, [today] ringed and
  /// [selected] filled; [onDay] hears a tap, [onMonth] a move to another
  /// month. [cell] is a day's side, in logical pixels.
  const new({
    required this.month,
    required this.entries,
    required this.today,
    required this.onDay,
    required this.onMonth,
    this.selected,
    this.cell = 34,
    this.header = true,
    this.fixedRows = false,
    this.daysWithEvents = const <DateTime>{},
    this.eventColour,
    super.key,
  });

  /// The month shown.
  final DateTime month;

  /// The days with an entry.
  final Set<DateTime> entries;

  /// The journal's day now.
  final DateTime today;

  /// The day shown selected, or null.
  final DateTime? selected;

  /// Called with the day tapped.
  final ValueChanged<DateTime> onDay;

  /// Called with the first day of the month to show instead.
  final ValueChanged<DateTime> onMonth;

  /// The days with at least one event (#730): beside the entry's dot, an
  /// amber one says "events here".
  final Set<DateTime> daysWithEvents;

  /// The colour of the events dot; the caller passes the theme's
  /// `calendarTime`, so the dot and the times read as one.
  final Color? eventColour;

  /// A day's side, as wide as the grid is given room for: a narrower
  /// space — the right dock's pane, beside its rail (#1450) — shrinks the
  /// days so that seven of them still fit.
  final double cell;

  /// Whether the grid carries its own month name and arrows. A column that
  /// heads itself with them says no.
  final bool header;

  /// Whether every month is six rows tall, so what is under the grid stays
  /// where it is from one month to the next.
  final bool fixedRows;

  /// The empty days before the first of [month], and with it how many weeks
  /// the grid takes, where a week begins on [firstWeekday] (0 for Sunday).
  static ({int lead, int weeks}) shapeOf(DateTime month, int firstWeekday) {
    final lead =
        (DateTime(month.year, month.month).weekday % 7 - firstWeekday) % 7;
    final length = DateTime(month.year, month.month + 1, 0).day;
    return (lead: lead, weeks: ((lead + length) / 7).ceil());
  }

  /// How tall what stands over the days is with a [header]: the month's
  /// name and arrows, and the weekdays.
  static double headHeight(BuildContext context) {
    final theme = Theme.of(context);
    double line(TextStyle? style) =>
        MediaQuery.textScalerOf(context).scale(style?.fontSize ?? 14) *
        (style?.height ?? 1.4);
    final density = VisualDensity.compact.baseSizeAdjustment.dy;
    return math.max(
          kMinInteractiveDimension + density,
          line(theme.textTheme.titleSmall),
        ) +
        4 +
        line(theme.textTheme.labelSmall) +
        2;
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => _grid(
      context,
      constraints.hasBoundedWidth
          ? math.min(cell, constraints.maxWidth / 7)
          : cell,
    ),
  );

  Widget _grid(BuildContext context, double cell) {
    final words = MaterialLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final first = DateTime(month.year, month.month);
    final length = DateTime(month.year, month.month + 1, 0).day;
    // Monday is 1 in DateTime, index 1 in the localizations' list.
    final firstWeekday = words.firstDayOfWeekIndex;
    final lead = shapeOf(month, firstWeekday).lead;
    final headers = [
      for (var i = 0; i < 7; i++) words.narrowWeekdays[(firstWeekday + i) % 7],
    ];
    final days = <DateTime?>[
      for (var i = 0; i < lead; i++) null,
      for (var d = 1; d <= length; d++) DateTime(month.year, month.month, d),
    ];
    while (days.length % 7 != 0 || (fixedRows && days.length < 42)) {
      days.add(null);
    }
    Widget day(DateTime? date) {
      if (date == null) return SizedBox(width: cell, height: cell);
      final isSelected = date == selected;
      final isToday = date == today;
      final hasEntry = entries.contains(date);
      final hasEvents = daysWithEvents.contains(date);
      final future = date.isAfter(today);
      final ink = isSelected
          ? scheme.onPrimary
          : future
          ? scheme.onSurfaceVariant
          : scheme.onSurface;
      return SizedBox(
        width: cell,
        height: cell,
        child: Material(
          type: MaterialType.transparency,
          child: InkResponse(
            key: Key('journal-day-${date.day}'),
            radius: cell / 2,
            onTap: () => onDay(date),
            child: Semantics(
              button: true,
              selected: isSelected,
              label: words.formatFullDate(date),
              excludeSemantics: true,
              child: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isSelected ? scheme.primary : null,
                  border: isToday && !isSelected
                      ? Border.all(color: scheme.primary, width: 1.5)
                      : null,
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Large text in a small cell shrinks to it: a day cut
                    // to its first digit is another day.
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        '${date.day}',
                        maxLines: 1,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: ink,
                          fontWeight: isToday ? FontWeight.w700 : null,
                        ),
                      ),
                    ),
                    if (hasEntry || hasEvents)
                      Positioned(
                        bottom: cell * 0.12,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (hasEntry)
                              _dot(
                                key: Key('journal-dot-${date.day}'),
                                color: isSelected
                                    ? scheme.onPrimary
                                    : scheme.tertiary,
                              ),
                            if (hasEntry && hasEvents) const SizedBox(width: 2),
                            if (hasEvents)
                              _dot(
                                key: Key('journal-events-dot-${date.day}'),
                                color: isSelected
                                    ? scheme.onPrimary
                                    : (eventColour ?? scheme.tertiary),
                              ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (header) ...[
          Row(
            children: [
              Expanded(
                child: Text(
                  words.formatMonthYear(first),
                  key: const Key('journal-month'),
                  style: theme.textTheme.titleSmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              JournalMonthButtons(month: month, onMonth: onMonth),
            ],
          ),
          const SizedBox(height: 4),
        ],
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (final header in headers)
              SizedBox(
                width: cell,
                child: Text(
                  header,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 2),
        for (var row = 0; row < days.length; row += 7)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (final date in days.sublist(row, row + 7)) day(date),
            ],
          ),
      ],
    );
  }
}

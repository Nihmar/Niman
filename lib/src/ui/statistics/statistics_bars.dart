import 'dart:math';

import 'package:flutter/material.dart';
import 'package:niman/src/activity/activity_history.dart';
import 'package:niman/src/activity/statistic.dart';
import 'package:niman/src/activity/statistics_period.dart';
import 'package:niman/src/ui/statistics/statistics_labels.dart';

/// The bars of every number a stretch has anything of: a year's by month, a
/// month's by week, a week's by day.
final class StatisticsBars extends StatelessWidget {
  /// The bars of [shown] over [period], up to [today].
  const new({
    required this.history,
    required this.period,
    required this.shown,
    required this.since,
    required this.today,
    super.key,
  });

  /// What is counted.
  final ActivityHistory history;

  /// The stretch shown.
  final StatisticsPeriod period;

  /// The numbers of the page.
  final Set<Statistic> shown;

  /// The day a recorded number counts from.
  final Map<Statistic, DateTime> since;

  /// The day it is.
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    // What has not come yet has no bar, not an empty one.
    final parts = [
      for (final part in period.parts)
        if (!part.start.isAfter(today)) part,
    ];
    final cards = [
      for (final statistic in shown)
        if (history.total(statistic, period.start, period.end) > 0)
          _Card(
            key: Key('statistics-bars-${statistic.name}'),
            statistic: statistic,
            bars: [
              for (final part in parts)
                (
                  partLabel(period.span, part),
                  // Before a number was recorded there is no saying: none is
                  // not zero.
                  switch (history.total(statistic, part.start, part.end)) {
                    0 when !part.end.isAfter(since[statistic] ?? part.start) =>
                      null,
                    final count => count,
                  },
                ),
            ],
          ),
    ];
    const gap = 16.0;
    return LayoutBuilder(
      builder: (context, box) {
        final columns = box.maxWidth >= 700 ? 2 : 1;
        final width = (box.maxWidth - gap * (columns - 1)) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final card in cards)
              SizedBox(width: width.floorToDouble(), child: card),
          ],
        );
      },
    );
  }
}

final class _Card extends StatelessWidget {
  const new({required this.statistic, required this.bars, super.key});

  final Statistic statistic;

  /// Each bar's name and how much it is, null for what nobody counted.
  final List<(String, int?)> bars;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final small = theme.textTheme.bodySmall;
    String value(int? count) =>
        count == null ? '–' : statisticValue(context, statistic, count);
    final peak = bars.fold(1, (most, bar) => max(most, bar.$2 ?? 0));
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(statisticLabel(statistic), style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            Table(
              defaultVerticalAlignment: TableCellVerticalAlignment.middle,
              columnWidths: const {
                0: IntrinsicColumnWidth(),
                1: FlexColumnWidth(),
                2: IntrinsicColumnWidth(),
              },
              children: [
                for (final (label, count) in bars)
                  TableRow(
                    children: [
                      ExcludeSemantics(
                        child: Text(
                          label,
                          style: small?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        child: _bar(theme, (count ?? 0) / peak),
                      ),
                      Text(
                        value(count),
                        semanticsLabel: '$label: ${value(count)}',
                        textAlign: TextAlign.end,
                        style: small,
                      ),
                    ],
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _bar(ThemeData theme, double part) => FractionallySizedBox(
    alignment: AlignmentDirectional.centerStart,
    widthFactor: part,
    child: SizedBox(
      height: 12,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: theme.colorScheme.primary,
          borderRadius: const BorderRadiusDirectional.horizontal(
            end: Radius.circular(4),
          ),
        ),
      ),
    ),
  );
}

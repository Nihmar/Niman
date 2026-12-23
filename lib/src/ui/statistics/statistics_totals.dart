import 'package:flutter/material.dart';
import 'package:niman/src/activity/statistic.dart';
import 'package:niman/src/ui/statistics/statistics_labels.dart';
import 'package:niman/src/ui/strings.dart';

/// The totals of a stretch, side by side, each recorded one with the day it
/// is counted from.
final class StatisticsTotals extends StatelessWidget {
  /// The [totals], in the order of their numbers, and since when each counts.
  const new({required this.totals, required this.since, super.key});

  /// How much of each number.
  final Map<Statistic, int> totals;

  /// The day a recorded number counts from.
  final Map<Statistic, DateTime> since;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      // Every feature it counts is off, and nothing is recorded.
      if (totals.isEmpty) return const SizedBox.shrink();
      final room = MediaQuery.textScalerOf(context).scale(170);
      final columns = (box.maxWidth ~/ room).clamp(1, totals.length);
      return Wrap(
        runSpacing: 20,
        children: [
          for (final MapEntry(key: statistic, value: total) in totals.entries)
            SizedBox(
              // Rounded down, so that a row's worth fits the row.
              width: (box.maxWidth / columns).floorToDouble(),
              child: _Total(statistic, total, since[statistic]),
            ),
        ],
      );
    },
  );
}

final class _Total extends StatelessWidget {
  const new(this.statistic, this.total, this.since);

  final Statistic statistic;
  final int total;
  final DateTime? since;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsetsDirectional.only(end: 12),
        child: Column(
          key: Key('statistics-total-${statistic.name}'),
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              statisticValue(context, statistic, total),
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(statisticLabel(statistic), style: muted),
            if (since case final since?)
              Text(
                AppStrings.statisticsSince(
                  MaterialLocalizations.of(context).formatShortDate(since),
                ),
                style: muted,
              ),
          ],
        ),
      ),
    );
  }
}

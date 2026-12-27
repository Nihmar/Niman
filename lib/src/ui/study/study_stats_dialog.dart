import 'package:flutter/material.dart';
import 'package:niman/src/flashcards/study_stats.dart';
import 'package:niman/src/ui/strings.dart';

/// The Study screen's statistics (#1483): the streak, how many cards are
/// remembered, the cards due in the days ahead and those reviewed in the
/// days behind, from the synced review state and the activity record.
Future<void> showStudyStats(BuildContext context, StudyStats stats) =>
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        key: const Key('study-stats'),
        title: Text(AppStrings.studyStatsTitle),
        content: SizedBox(
          width: 420,
          child: SingleChildScrollView(child: _StatsBody(stats: stats)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(AppStrings.actionOk),
          ),
        ],
      ),
    );

final class _StatsBody extends StatelessWidget {
  const new({required this.stats});

  final StudyStats stats;

  @override
  Widget build(BuildContext context) {
    final retention = stats.retention;
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.studyStatsStreak(stats.streak),
          key: const Key('study-stats-streak'),
          style: theme.textTheme.titleMedium,
        ),
        if (retention != null)
          Text(
            AppStrings.studyStatsRetention(retention),
            key: const Key('study-stats-retention'),
          ),
        Text(AppStrings.flashcardsCardCount(stats.cards)),
        const SizedBox(height: 16),
        Text(AppStrings.studyStatsForecast, style: theme.textTheme.labelLarge),
        const SizedBox(height: 8),
        _Bars(
          key: const Key('study-stats-forecast'),
          values: stats.forecast,
          colour: theme.colorScheme.primary,
        ),
        const SizedBox(height: 16),
        Text(
          stats.fromRecord
              ? AppStrings.studyStatsRecorded
              : AppStrings.studyStatsReviewed,
          style: theme.textTheme.labelLarge,
        ),
        const SizedBox(height: 8),
        _Bars(
          key: const Key('study-stats-history'),
          // The oldest day first, today at the right.
          values: stats.history.reversed.toList(growable: false),
          colour: theme.colorScheme.tertiary,
          todayAtEnd: true,
        ),
      ],
    );
  }
}

/// One bar per day, its count above it, the day's own caption under the
/// first and the last.
final class _Bars extends StatelessWidget {
  const new({
    required this.values,
    required this.colour,
    this.todayAtEnd = false,
    super.key,
  });

  final List<int> values;
  final Color colour;
  final bool todayAtEnd;

  static const double _height = 72;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final peak = values.fold(1, (a, b) => a > b ? a : b);
    final small = theme.textTheme.labelSmall;
    return Column(
      children: [
        SizedBox(
          height: _height + 16,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (final value in values)
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      if (value > 0) Text('$value', style: small),
                      Container(
                        height: value == 0 ? 1 : _height * value / peak,
                        margin: const EdgeInsets.symmetric(horizontal: 1.5),
                        color: value == 0
                            ? theme.colorScheme.outlineVariant
                            : colour,
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(todayAtEnd ? '-${values.length - 1}' : '0', style: small),
            Text(
              todayAtEnd ? AppStrings.studyStatsToday : '+${values.length - 1}',
              style: small,
            ),
          ],
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:niman/src/activity/statistics_period.dart';
import 'package:niman/src/ui/statistics/statistics_labels.dart';
import 'package:niman/src/ui/strings.dart';

/// The top of the Statistics page: how long a stretch is shown, which one,
/// and the way to what is recorded.
final class StatisticsHeader extends StatelessWidget {
  /// The header of [period]; [title] where no app bar says it.
  const new({
    required this.title,
    required this.period,
    required this.onSpan,
    required this.onPrevious,
    required this.onNext,
    required this.onGoals,
    required this.onRecorded,
    super.key,
  });

  /// Whether the page's name is written here.
  final bool title;

  /// The stretch shown.
  final StatisticsPeriod period;

  /// Shows a week, a month or a year.
  final ValueChanged<StatisticsSpan> onSpan;

  /// Goes to the stretch before; null with nothing there.
  final VoidCallback? onPrevious;

  /// Goes to the one after; null when it has not begun.
  final VoidCallback? onNext;

  /// Opens the goals (#1578); null with no library to have them.
  final VoidCallback? onGoals;

  /// Opens the switches of the recording; null with no library to ask.
  final VoidCallback? onRecorded;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spans = SegmentedButton<StatisticsSpan>(
      key: const Key('statistics-span'),
      showSelectedIcon: false,
      segments: [
        for (final (span, label) in [
          (StatisticsSpan.week, AppStrings.statisticsWeek),
          (StatisticsSpan.month, AppStrings.statisticsMonth),
          (StatisticsSpan.year, AppStrings.statisticsYear),
        ])
          ButtonSegment(value: span, label: Text(label)),
      ],
      selected: {period.span},
      onSelectionChanged: (picked) => onSpan(picked.single),
    );
    final previous = IconButton(
      key: const Key('statistics-previous'),
      tooltip: AppStrings.statisticsPrevious,
      onPressed: onPrevious,
      icon: const Icon(Icons.chevron_left),
    );
    final next = IconButton(
      key: const Key('statistics-next'),
      tooltip: AppStrings.statisticsNext,
      onPressed: onNext,
      icon: const Icon(Icons.chevron_right),
    );
    final name = Text(
      periodLabel(context, period),
      key: const Key('statistics-period'),
      textAlign: TextAlign.center,
      style: theme.textTheme.titleMedium,
    );
    final goals = IconButton(
      key: const Key('statistics-goals'),
      tooltip: AppStrings.statisticsGoals,
      onPressed: onGoals,
      icon: const Icon(Icons.flag_outlined),
    );
    final recorded = IconButton(
      key: const Key('statistics-recorded'),
      tooltip: AppStrings.statisticsRecorded,
      onPressed: onRecorded,
      icon: const Icon(Icons.tune),
    );
    return LayoutBuilder(
      builder: (context, box) {
        if (box.maxWidth < 760) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (title) ...[_title(theme), const SizedBox(height: 12)],
              spans,
              const SizedBox(height: 8),
              Row(
                children: [
                  previous,
                  Expanded(child: name),
                  next,
                  goals,
                  recorded,
                ],
              ),
            ],
          );
        }
        return Row(
          children: [
            if (title) Expanded(child: _title(theme)) else const Spacer(),
            spans,
            const SizedBox(width: 16),
            previous,
            // As wide for every stretch: the arrows stay under the pointer.
            SizedBox(width: 210, child: name),
            next,
            const SizedBox(width: 8),
            goals,
            recorded,
          ],
        );
      },
    );
  }

  Widget _title(ThemeData theme) => Text(
    AppStrings.studyStatsTitle,
    style: theme.textTheme.headlineSmall,
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
  );
}

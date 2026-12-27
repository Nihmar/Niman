/// The Home's Activity tile (#1577): the week's tasks, reading and journal
/// days, the goals set (#1578) under them, a tap opening Statistics.
library;

import 'dart:math';

import 'package:flutter/material.dart';
import 'package:niman/src/activity/activity_history.dart';
import 'package:niman/src/activity/activity_rules.dart';
import 'package:niman/src/activity/activity_totals.dart';
import 'package:niman/src/activity/file_activity.dart';
import 'package:niman/src/activity/library_activity.dart';
import 'package:niman/src/activity/statistic.dart';
import 'package:niman/src/activity/statistics_period.dart';
import 'package:niman/src/core/week_start.dart';
import 'package:niman/src/journal/journal_settings.dart';
import 'package:niman/src/ui/home/home_host.dart';
import 'package:niman/src/ui/home/home_tile_frame.dart';
import 'package:niman/src/ui/home/home_tile_loader.dart';
import 'package:niman/src/ui/home/home_tile_room.dart';
import 'package:niman/src/ui/statistics/activity_goals_view.dart';
import 'package:niman/src/ui/statistics/statistics_labels.dart';
import 'package:niman/src/ui/strings.dart';

/// The week so far.
final class ActivityTile extends StatefulWidget {
  /// The tile over [host]'s library, counted again on [revision].
  const new({
    required this.host,
    required this.revision,
    this.now = DateTime.now,
    super.key,
  });

  /// The shell's side of the Home.
  final HomeHost host;

  /// Moves when the library changed, or the Home is come back to.
  final int revision;

  /// The clock.
  final DateTime Function() now;

  @override
  State<ActivityTile> createState() => _ActivityTileState();
}

final class _ActivityTileState extends State<ActivityTile> {
  late final LibraryActivity? _activity =
      widget.host.controller.librarySettings.activity;

  /// What changes the numbers and moves no note of the library: a task done,
  /// a switch of the recording, the day the week starts on.
  late final Listenable _others = Listenable.merge([
    widget.host.todo,
    _activity?.rules,
    AppWeekStart.revision,
  ]);
  int _changes = 0;

  ActivityRules get _rules => _activity?.rules.value ?? const ActivityRules();

  @override
  void initState() {
    super.initState();
    _others.addListener(_changed);
  }

  @override
  void dispose() {
    _others.removeListener(_changed);
    super.dispose();
  }

  void _changed() => setState(() => _changes++);

  Future<ActivityHistory> _load() async {
    final session = widget.host.controller;
    final (files, recorded) = await (
      FileActivity.read(session, session.librarySettings.features.value),
      _activity?.days() ?? Future.value(const <DateTime, ActivityTotals>{}),
    ).wait;
    return ActivityHistory.of(files, recorded);
  }

  @override
  Widget build(BuildContext context) => InkWell(
    key: const Key('home-activity'),
    borderRadius: BorderRadius.circular(6),
    onTap: widget.host.openStatistics,
    child: HomeTileLoader<ActivityHistory>(
      revision: widget.revision + _changes,
      load: _load,
      builder: _counted,
    ),
  );

  Widget _counted(BuildContext context, ActivityHistory history) {
    final rules = _rules;
    final today = JournalSettings(dayStartHour: rules.dayStartHour)
        .today(widget.now());
    final week = StatisticsPeriod.of(
      StatisticsSpan.week,
      today,
      firstDayIndex: AppWeekStart.firstDayIndex,
    );
    final shown = shownStatistics(
      widget.host.controller.librarySettings.features.value,
      rules,
      history,
    );
    final three = shown.intersection(const {
      Statistic.tasks,
      Statistic.reading,
      Statistic.journal,
    });
    // With none of the three on, whatever else is counted.
    final numbers = three.isEmpty ? shown.take(3) : three;
    // Nothing is, so far: Statistics asks what may be.
    if (numbers.isEmpty) return HomeTileEmpty(AppStrings.statisticsAskTitle);
    return _Week(
      {
        for (final statistic in numbers)
          statistic: history.total(statistic, week.start, week.end),
      },
      goals: [
        for (final goal in goalsOf(
          StatisticsPeriod.of(
            StatisticsSpan.year,
            today,
            firstDayIndex: AppWeekStart.firstDayIndex,
          ),
          rules: rules,
          history: history,
          shown: shown,
          today: today,
        ))
          GoalBar(goal, day: today),
      ],
    );
  }
}

/// The week's [totals]: side by side, or one a row in a narrow tile. The
/// [goals] take the height that is left, as many as it holds whole.
final class _Week extends StatelessWidget {
  const new(this.totals, {required this.goals});

  final Map<Statistic, int> totals;
  final List<GoalBar> goals;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return LayoutBuilder(
      builder: (context, box) {
        final wide = homeTileHolds(context, box.maxWidth, 230);
        final numbers = [
          for (final MapEntry(key: statistic, value: total) in totals.entries)
            // Smaller where it does not fit, in width or in height: a number
            // cut in half says another one.
            Flexible(
              fit: wide ? FlexFit.tight : FlexFit.loose,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.topStart,
                child: _number(context, statistic, total, muted, wide: wide),
              ),
            ),
        ];
        final scaler = MediaQuery.textScalerOf(context);
        final left =
            box.maxHeight - scaler.scale(wide ? 56 : 26.0 * totals.length);
        // A goal's words, on two lines in a narrow tile, its bar, and the gap.
        final room = max(0, left ~/ (scaler.scale(wide ? 18 : 36) + 20));
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (wide)
              Flexible(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 8,
                  children: numbers,
                ),
              )
            else
              ...numbers,
            for (final goal in goals.take(room)) ...[
              const SizedBox(height: 12),
              goal,
            ],
          ],
        );
      },
    );
  }

  Widget _number(
    BuildContext context,
    Statistic statistic,
    int total,
    TextStyle? muted, {
    required bool wide,
  }) {
    final value = statisticValue(context, statistic, total);
    final key = Key('home-activity-${statistic.name}');
    final label = statisticLabel(statistic);
    final text = Theme.of(context).textTheme;
    return MergeSemantics(
      child: wide
          ? Column(
              key: key,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: text.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(label, style: muted),
              ],
            )
          : Row(
              key: key,
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  value,
                  style: text.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(width: 6),
                Text(label, style: muted),
              ],
            ),
    );
  }
}

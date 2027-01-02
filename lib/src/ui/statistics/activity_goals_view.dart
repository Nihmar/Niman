/// The library's goals (#1578): how far along each is, on the Statistics page
/// and on the Home's Activity tile, and the rows that set them.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/activity/activity_choice.dart';
import 'package:niman/src/activity/activity_goals.dart';
import 'package:niman/src/activity/activity_history.dart';
import 'package:niman/src/activity/activity_rules.dart';
import 'package:niman/src/activity/library_activity.dart';
import 'package:niman/src/activity/statistic.dart';
import 'package:niman/src/activity/statistics_period.dart';
import 'package:niman/src/core/settings/features.dart';
import 'package:niman/src/core/settings/library_features.dart';
import 'package:niman/src/ui/feature_off.dart';
import 'package:niman/src/ui/settings_area.dart';
import 'package:niman/src/ui/settings_keys.dart';
import 'package:niman/src/ui/settings_rows.dart';
import 'package:niman/src/ui/strings.dart';

/// How far along a goal is.
typedef GoalProgress = ({Statistic statistic, int done, int goal});

/// The goals a page of [period] shows, among the numbers [shown]: the books
/// of a year, and what was read today where today is.
List<GoalProgress> goalsOf(
  StatisticsPeriod period, {
  required ActivityRules rules,
  required ActivityHistory history,
  required Set<Statistic> shown,
  required DateTime today,
}) => [
  if (rules.goals.books case final goal?
      when period.span == StatisticsSpan.year &&
          shown.contains(Statistic.books))
    (
      statistic: Statistic.books,
      done: history.total(Statistic.books, period.start, period.end),
      goal: goal,
    ),
  if (rules.goals.minutes case final goal?
      when period.holds(today) &&
          shown.contains(Statistic.reading) &&
          rules.records(ActivityKind.reading))
    (
      statistic: Statistic.reading,
      done: history.on(today, Statistic.reading),
      goal: goal,
    ),
];

/// One goal: what of, how much of it is done, and a bar.
final class GoalBar extends StatelessWidget {
  /// The bar of [progress], in the year of [day].
  const new(this.progress, {required this.day, super.key});

  /// How far along it is.
  final GoalProgress progress;

  /// A day of the year the books are counted in.
  final DateTime day;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final words = MaterialLocalizations.of(context);
    final (:statistic, :done, :goal) = progress;
    final books = statistic == Statistic.books;
    final small = theme.textTheme.bodySmall;
    return MergeSemantics(
      child: Column(
        key: Key('goal-${statistic.name}'),
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 4,
        children: [
          // One under the other where a narrow tile does not hold both.
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 8,
            children: [
              Text(
                books
                    ? AppStrings.statisticsBooksIn(words.formatYear(day))
                    : AppStrings.statisticsReadToday,
                style: small?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  AppStrings.statisticsOf(
                    words.formatDecimal(done),
                    books
                        ? words.formatDecimal(goal)
                        : AppStrings.flashcardsMinutes(goal),
                  ),
                  style: small?.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          ExcludeSemantics(
            child: LinearProgressIndicator(
              value: (done / goal).clamp(0, 1),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ],
      ),
    );
  }
}

/// The rows that set the goals of [activity]'s library.
final class GoalRows extends StatelessWidget {
  /// The rows, a goal of a feature off in [features] out of reach.
  const new({required this.activity, required this.features, super.key});

  /// The library's record, which its goals go with.
  final LibraryActivity activity;

  /// The library's features.
  final Features features;

  /// The numbers offered; one written by hand in the file joins them.
  static const List<int> _books = [5, 10, 12, 15, 20, 25, 30, 40, 50, 75, 100];
  static const List<int> _minutes = [5, 10, 15, 20, 30, 45, 60, 90, 120];

  Future<void> _choose(
    BuildContext context,
    String title,
    List<int> offered,
    int? current,
    String Function(int goal) text,
    ActivityGoals Function(ActivityGoals goals, int? goal) set,
  ) async {
    // Zero stands for none: a null is a choice put away.
    final goal = await showSettingsChoice<int>(
      context,
      title: title,
      current: current ?? 0,
      options: [
        SettingsOption(0, AppStrings.settingsToggleOff),
        for (final goal in {...offered, ?current}.toList()..sort())
          SettingsOption(goal, text(goal)),
      ],
    );
    if (goal == null) return;
    await activity.setGoals(
      set(activity.rules.value.goals, goal == 0 ? null : goal),
    );
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: activity.rules,
    builder: (context, rules, _) {
      final ActivityGoals(:books, :minutes) = rules.goals;
      final readers = features.isOn(LibraryFeature.readers)
          ? null
          : featureOffSentence(LibraryFeature.readers);
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          HighlightRow(
            key: SettingsKeys.goalBooks,
            child: SettingsValueRow(
              title: AppStrings.statisticsGoalBooks,
              value: books == null ? AppStrings.settingsToggleOff : '$books',
              disabledNote: readers,
              choice: true,
              onTap: () => unawaited(
                _choose(
                  context,
                  AppStrings.statisticsGoalBooks,
                  _books,
                  books,
                  (goal) => '$goal',
                  (goals, goal) =>
                      ActivityGoals(books: goal, minutes: goals.minutes),
                ),
              ),
            ),
          ),
          HighlightRow(
            key: SettingsKeys.goalMinutes,
            child: SettingsValueRow(
              title: AppStrings.statisticsGoalMinutes,
              value: minutes == null
                  ? AppStrings.settingsToggleOff
                  : AppStrings.flashcardsMinutes(minutes),
              disabledNote:
                  readers ??
                  (rules.records(ActivityKind.reading)
                      ? null
                      : AppStrings.statisticsGoalNeedsReading),
              choice: true,
              onTap: () => unawaited(
                _choose(
                  context,
                  AppStrings.statisticsGoalMinutes,
                  _minutes,
                  minutes,
                  AppStrings.flashcardsMinutes,
                  (goals, goal) =>
                      ActivityGoals(books: goals.books, minutes: goal),
                ),
              ),
            ),
          ),
        ],
      );
    },
  );
}

/// Sets the goals from the page.
Future<void> showGoals(
  BuildContext context, {
  required LibraryActivity activity,
  required Features features,
}) => showDialog(
  context: context,
  builder: (context) => AlertDialog(
    key: const Key('statistics-goals-dialog'),
    title: Text(AppStrings.statisticsGoals),
    contentPadding: const EdgeInsets.symmetric(vertical: 16),
    content: SizedBox(
      width: 420,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GoalRows(activity: activity, features: features),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
              child: Text(
                AppStrings.statisticsGoalsHint,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text(AppStrings.actionOk),
      ),
    ],
  ),
);

import 'package:flutter/foundation.dart';
import 'package:niman/src/activity/activity_choice.dart';
import 'package:niman/src/activity/activity_goals.dart';
import 'package:niman/src/activity/activity_rules.dart';
import 'package:niman/src/activity/activity_totals.dart';
import 'package:niman/src/activity/library_activity.dart';

/// An activity record that is a map, its answer in a notifier.
final class FakeLibraryActivity implements LibraryActivity {
  /// A record holding [recorded], in a library that answered [choice]; null
  /// for one never asked. What is turned on counts from [today].
  new({
    ActivityChoice? choice,
    ActivityGoals goals = const ActivityGoals(),
    this.recorded = const {},
    DateTime? today,
  }) : today = today ?? DateTime(2026, 12, 23),
       rules = ValueNotifier(
         ActivityRules(choice: choice, goals: goals, enabled: true),
       );

  @override
  final ValueNotifier<ActivityRules> rules;

  /// The day it is.
  final DateTime today;

  /// The days so far.
  Map<DateTime, ActivityTotals> recorded;

  @override
  Future<void> choose(Set<ActivityKind> kinds) async {
    rules.value = ActivityRules(
      choice: (rules.value.choice ?? const ActivityChoice()).recording(
        kinds,
        today,
      ),
      goals: rules.value.goals,
      enabled: true,
    );
  }

  @override
  Future<void> setGoals(ActivityGoals goals) async {
    rules.value = ActivityRules(
      choice: rules.value.choice,
      goals: goals,
      enabled: true,
    );
  }

  @override
  Future<Map<DateTime, ActivityTotals>> days() async => {...recorded};
}

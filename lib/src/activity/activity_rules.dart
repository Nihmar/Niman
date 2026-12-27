import 'package:flutter/foundation.dart';
import 'package:niman/src/activity/activity_choice.dart';
import 'package:niman/src/activity/activity_goals.dart';

/// What the library's settings say of the recording (#1576).
@immutable
final class ActivityRules {
  /// The [choice] made, with the feature [enabled] and a day that starts at
  /// [dayStartHour], and its [goals].
  const new({
    this.choice,
    this.goals = const ActivityGoals(),
    this.enabled = false,
    this.dayStartHour = 0,
  });

  /// The user's answer; null until the library was asked.
  final ActivityChoice? choice;

  /// The goals set (#1578).
  final ActivityGoals goals;

  /// Whether the Statistics feature is on.
  final bool enabled;

  /// The hour a new day starts at, the journal's and Study's.
  final int dayStartHour;

  /// Whether [kind] is recorded.
  bool records(ActivityKind kind) =>
      enabled && (choice?.on.contains(kind) ?? false);

  @override
  bool operator ==(Object other) =>
      other is ActivityRules &&
      choice == other.choice &&
      goals == other.goals &&
      enabled == other.enabled &&
      dayStartHour == other.dayStartHour;

  @override
  int get hashCode => Object.hash(choice, goals, enabled, dayStartHour);
}

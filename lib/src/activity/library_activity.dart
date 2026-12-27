import 'package:flutter/foundation.dart';
import 'package:niman/src/activity/activity_choice.dart';
import 'package:niman/src/activity/activity_goals.dart';
import 'package:niman/src/activity/activity_rules.dart';
import 'package:niman/src/activity/activity_totals.dart';

/// The activity record of the open library (#1576), as the Statistics page
/// and the settings see it.
abstract interface class LibraryActivity {
  /// What the library lets be recorded, as its settings say it now.
  ValueListenable<ActivityRules> get rules;

  /// Answers the question, or changes the answer: exactly [kinds] are
  /// recorded from now on. Nothing recorded before is touched.
  Future<void> choose(Set<ActivityKind> kinds);

  /// Sets the library's goals (#1578), and takes away the ones [goals] lacks.
  Future<void> setGoals(ActivityGoals goals);

  /// The totals of every day recorded, by day at midnight, all the library's
  /// devices together.
  Future<Map<DateTime, ActivityTotals>> days();
}

/// What the Study screen's statistics say (#1483): the cards due in the days
/// ahead, the cards reviewed in the days behind, how many are remembered
/// and the streak of days studied, counted from the review state alone.
///
/// The state keeps each card's last review only (`ReviewState.at`), not a
/// log: a card counts for the day it was last reviewed, so the days behind
/// are a lower bound (a card reviewed twice, on two days, counts for the
/// later). The activity record has the cards of each day since it was turned
/// on (#1577), and a day it holds is as it says. The streak is read off the
/// same days. Pure: no read.
library;

import 'dart:math';

import 'package:meta/meta.dart';
import 'package:niman/src/activity/activity_totals.dart';
import 'package:niman/src/flashcards/deck_catalog.dart';
import 'package:niman/src/flashcards/review_state.dart';
import 'package:niman/src/flashcards/study_day.dart';

/// The statistics of a library's decks on one study day.
@immutable
final class StudyStats {
  /// Statistics with the given numbers; see [StudyStats.of].
  const new({
    required this.forecast,
    required this.history,
    required this.cards,
    required this.graded,
    required this.remembered,
    required this.streak,
    this.fromRecord = false,
  });

  /// The statistics of the decks of [snapshot] on the study day [today], a
  /// date at midnight, with [dayStartHour] the hour a day begins at.
  ///
  /// Only the cards a deck has are counted: a state whose card is gone from
  /// its note (an orphan) says nothing.
  ///
  /// [recorded] is the activity record, by day; empty for none. A day of it
  /// that says less than the state does was not recorded whole: the state's
  /// count stands.
  factory of(
    DeckSnapshot snapshot,
    DateTime today,
    int dayStartHour, {
    Map<DateTime, ActivityTotals> recorded = const {},
  }) {
    final forecast = List<int>.filled(forecastDays, 0);
    final history = List<int>.filled(historyDays, 0);
    final reviewDays = <int>{};
    var cards = 0;
    var graded = 0;
    var remembered = 0;
    for (final deck in snapshot.decks) {
      final states = snapshot.states[deck.path];
      cards += deck.keys.length;
      if (states == null) continue;
      for (final key in deck.keys) {
        final state = states[key];
        // A card held before its first review was never reviewed.
        if (state == null || state.ungraded) continue;
        graded++;
        if (state.reps > 0) remembered++;
        // A suspended card comes back only when resumed: not forecast.
        final ahead = state.daysUntilDue(today);
        if (!state.suspended && ahead < forecastDays) {
          forecast[ahead < 0 ? 0 : ahead]++;
        }
        final day = studyToday(state.at.toLocal(), dayStartHour);
        final behind = ReviewState.daysBetween(day, today);
        if (behind < 0) continue;
        reviewDays.add(behind);
        if (behind < historyDays) history[behind]++;
      }
    }
    var fromRecord = false;
    for (final MapEntry(key: day, value: totals) in recorded.entries) {
      final cards = totals[ActivityNumber.cards];
      final behind = ReviewState.daysBetween(day, today);
      if (cards == 0 || behind < 0) continue;
      reviewDays.add(behind);
      if (behind >= historyDays) continue;
      fromRecord = true;
      history[behind] = max(history[behind], cards);
    }
    // A streak holds while yesterday was studied, though today is not yet.
    var streak = 0;
    for (var day = reviewDays.contains(0) ? 0 : 1; ; day++) {
      if (!reviewDays.contains(day)) break;
      streak++;
    }
    return StudyStats(
      forecast: List.unmodifiable(forecast),
      history: List.unmodifiable(history),
      cards: cards,
      graded: graded,
      remembered: remembered,
      streak: streak,
      fromRecord: fromRecord,
    );
  }

  /// How many days ahead the forecast looks, today included.
  static const int forecastDays = 14;

  /// How many days behind the history looks, today included.
  static const int historyDays = 14;

  /// The cards due on each day from today: the first is every card due
  /// today or overdue.
  final List<int> forecast;

  /// The cards reviewed on each day, today first: what the record says, or
  /// how many were last reviewed then.
  final List<int> history;

  /// The cards of all the decks.
  final int cards;

  /// The cards reviewed at least once.
  final int graded;

  /// Of those, the cards whose last review was not Again.
  final int remembered;

  /// The days in a row, ending today or yesterday, with a review.
  final int streak;

  /// Whether a day of [history] is from the activity record.
  final bool fromRecord;

  /// The share of the reviewed cards remembered, 0 to 100; null before
  /// any card was reviewed.
  int? get retention =>
      graded == 0 ? null : (remembered * 100 / graded).round();
}

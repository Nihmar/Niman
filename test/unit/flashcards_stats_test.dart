// The Study statistics (#1483), counted from the review state.
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/activity/activity_totals.dart';
import 'package:niman/src/flashcards/deck_catalog.dart';
import 'package:niman/src/flashcards/deck_meta.dart';
import 'package:niman/src/flashcards/deck_summary.dart';
import 'package:niman/src/flashcards/review_state.dart';
import 'package:niman/src/flashcards/study_stats.dart';

final DateTime today = DateTime(2026, 11, 10);

/// A state due [dueIn] days from [today], last reviewed [reviewedAgo] days
/// before it at [hour] o'clock, with [reps] correct reviews in a row.
ReviewState state({
  int dueIn = 3,
  int reviewedAgo = 0,
  int hour = 12,
  int reps = 2,
}) => ReviewState(
  ef: 2.5,
  interval: 3,
  reps: reps,
  due: DateTime(today.year, today.month, today.day + dueIn),
  at: DateTime(today.year, today.month, today.day - reviewedAgo, hour).toUtc(),
);

DeckSnapshot snapshot(Map<String, ReviewState> states, {int cards = 0}) {
  final keys = [...states.keys, for (var i = 0; i < cards; i++) 'new $i'];
  return DeckSnapshot(
    decks: [
      DeckInfo(
        path: 'a.md',
        modified: DateTime(2026),
        meta: const DeckMeta(),
        keys: keys,
      ),
    ],
    states: {'a.md': states},
  );
}

void main() {
  test('no review: nothing counted, no retention, no streak', () {
    final stats = StudyStats.of(snapshot({}, cards: 4), today, 0);
    expect(stats.cards, 4);
    expect(stats.graded, 0);
    expect(stats.retention, isNull);
    expect(stats.streak, 0);
    expect(stats.forecast.every((n) => n == 0), isTrue);
    expect(stats.history.every((n) => n == 0), isTrue);
  });

  test('the forecast counts overdue cards today and stops at its end', () {
    final stats = StudyStats.of(
      snapshot({
        'late': state(dueIn: -5),
        'today': state(dueIn: 0),
        'tomorrow': state(dueIn: 1),
        'last': state(dueIn: StudyStats.forecastDays - 1),
        'beyond': state(dueIn: StudyStats.forecastDays),
      }),
      today,
      0,
    );
    expect(stats.forecast[0], 2);
    expect(stats.forecast[1], 1);
    expect(stats.forecast[StudyStats.forecastDays - 1], 1);
    expect(stats.forecast.fold(0, (a, b) => a + b), 4);
  });

  test('cards reviewed per day behind, and a streak ending today', () {
    final stats = StudyStats.of(
      snapshot({
        'a': state(),
        'b': state(),
        'c': state(reviewedAgo: 1),
        'd': state(reviewedAgo: 2),
        'e': state(reviewedAgo: 4),
      }),
      today,
      0,
    );
    expect(stats.history.take(5), [2, 1, 1, 0, 1]);
    expect(stats.streak, 3);
  });

  test('a streak holds while yesterday was studied and today is not yet', () {
    final stats = StudyStats.of(
      snapshot({'a': state(reviewedAgo: 1), 'b': state(reviewedAgo: 2)}),
      today,
      0,
    );
    expect(stats.streak, 2);
    final broken = StudyStats.of(
      snapshot({'a': state(reviewedAgo: 2)}),
      today,
      0,
    );
    expect(broken.streak, 0);
  });

  test('a review before the day starts counts for the day before', () {
    final stats = StudyStats.of(snapshot({'a': state(hour: 2)}), today, 4);
    expect(stats.history[0], 0);
    expect(stats.history[1], 1);
  });

  test('retention is the share of reviewed cards not last graded Again', () {
    final stats = StudyStats.of(
      snapshot({'a': state(), 'b': state(), 'c': state(), 'd': state(reps: 0)}),
      today,
      0,
    );
    expect(stats.graded, 4);
    expect(stats.retention, 75);
  });

  test('a state whose card is gone from the deck is not counted', () {
    final stats = StudyStats.of(
      DeckSnapshot(
        decks: [
          DeckInfo(
            path: 'a.md',
            modified: DateTime(2026),
            meta: const DeckMeta(),
            keys: const ['kept'],
          ),
        ],
        states: {
          'a.md': {'kept': state(), 'orphan': state()},
          'gone.md': {'x': state()},
        },
      ),
      today,
      0,
    );
    expect(stats.graded, 1);
    expect(stats.history[0], 1);
  });

  test('a day of the activity record is as it says (#1577)', () {
    DateTime ago(int days) =>
        DateTime(today.year, today.month, today.day - days);
    ActivityTotals cards(int count) =>
        ActivityTotals({ActivityNumber.cards: count});
    final stats = StudyStats.of(
      // Reviewed again today, both: the state says nothing of yesterday.
      snapshot({'a': state(), 'b': state()}),
      today,
      0,
      recorded: {
        // Recording was turned on halfway through today.
        ago(0): cards(1),
        ago(1): cards(35),
        ago(2): cards(4),
        // A day with reading only is no day of study.
        ago(3): const ActivityTotals({ActivityNumber.read: 40}),
        ago(4): cards(9),
        ago(StudyStats.historyDays + 3): cards(50),
      },
    );
    expect(stats.history.take(5), [2, 35, 4, 0, 9]);
    expect(stats.history.reduce((a, b) => a + b), 50);
    expect(stats.streak, 3);
    expect(stats.fromRecord, isTrue);
  });

  test('a record older than the days shown leaves the caption as it is', () {
    final stats = StudyStats.of(
      snapshot({'a': state()}),
      today,
      0,
      recorded: {
        DateTime(today.year - 1): const ActivityTotals({
          ActivityNumber.cards: 9,
        }),
      },
    );
    expect(stats.fromRecord, isFalse);
  });
}

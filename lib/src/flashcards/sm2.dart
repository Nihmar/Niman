/// The scheduler (#533, `docs/records/flashcards.md`, "Scheduling"): SM-2
/// with four grades.
///
/// | Grade | q | Effect |
/// |---|---|---|
/// | Again | 1 | reps 0, interval 0, due today: the session asks it again |
/// | Hard | 3 | interval x 1.2, at least a day more (1 day at 0 reps) |
/// | Good | 4 | 1 day, then 6, then round(interval x ef), a day more at least |
/// | Easy | 5 | as Good, x 1.3, at least a day more than Good |
///
/// The ease moves by SM-2's formula for every grade, never under 1.3, and
/// the interval is computed from the ease the card had *before* the
/// review. All dates are calendar days: `today` is a date at midnight
/// (`studyToday`), and a due date is `today + interval` days on the
/// calendar.
library;

import 'package:niman/src/flashcards/grade.dart';
import 'package:niman/src/flashcards/review_state.dart';

/// The state [state] — null for a card never reviewed — becomes when it is
/// graded [grade] on the day [today], at [now] (the moment, default the
/// current one).
///
/// An Again after correct reviews is a lapse, and the one that reaches
/// [ReviewState.leechLapses] makes the card a leech (#1484); with
/// [suspendLeeches] the new leech is suspended too. A hold the card has is
/// kept.
ReviewState gradeCard(
  ReviewState? state,
  Grade grade,
  DateTime today, {
  DateTime? now,
  bool suspendLeeches = false,
}) {
  final moment = (now ?? DateTime.now()).toUtc();
  // A state that only holds a card never graded has no review to go on.
  final before = state != null && state.ungraded ? null : state;
  final ef = _easeAfter(before?.ef ?? ReviewState.startEase, grade);
  final reps = grade == Grade.again ? 0 : (before?.reps ?? 0) + 1;
  final interval = intervalAfter(before, grade);
  final lapsed = grade == Grade.again && (before?.reps ?? 0) > 0;
  final lapses = (before?.lapses ?? 0) + (lapsed ? 1 : 0);
  final leech = (state?.leech ?? false) || lapses >= ReviewState.leechLapses;
  final newLeech = leech && !(state?.leech ?? false);
  final suspend = newLeech && suspendLeeches;
  return ReviewState(
    ef: ef,
    interval: interval,
    reps: reps,
    due: DateTime(today.year, today.month, today.day + interval),
    at: moment,
    // The day of the first grade stays with the card for good.
    first: before == null
        ? DateTime(today.year, today.month, today.day)
        : before.first,
    lapses: lapses,
    leech: leech,
    suspended: (state?.suspended ?? false) || suspend,
    buried: state?.buried,
    held: suspend ? moment : state?.held,
  );
}

/// The interval, in days, [state] would have after [grade]: what a grade
/// button shows. 0 for Again, which comes back in the session.
int intervalAfter(ReviewState? state, Grade grade) {
  final interval = state?.interval ?? 0;
  final reps = state?.reps ?? 0;
  final ef = state?.ef ?? ReviewState.startEase;
  final good = switch (reps) {
    0 => 1,
    1 => 6,
    _ => _atLeast(interval + 1, (interval * ef).round()),
  };
  return switch (grade) {
    Grade.again => 0,
    Grade.hard => _atLeast(interval + 1, (interval * 1.2).round()),
    Grade.good => good,
    Grade.easy => _atLeast(good + 1, (good * 1.3).round()),
  };
}

/// The interval of each grade for [state], for the four buttons.
Map<Grade, int> intervalPreviews(ReviewState? state) => {
  for (final grade in Grade.values) grade: intervalAfter(state, grade),
};

/// SM-2's ease after a review of quality q: `ef + (0.1 - (5-q) * (0.08 +
/// (5-q) * 0.02))`, kept at 1.3 or over.
double _easeAfter(double ef, Grade grade) {
  final miss = 5 - grade.quality;
  final next = ef + (0.1 - miss * (0.08 + miss * 0.02));
  return next < ReviewState.minEase ? ReviewState.minEase : next;
}

int _atLeast(int least, int value) => value < least ? least : value;

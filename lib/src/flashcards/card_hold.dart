/// Holding a card out of study (#1484): what the review state becomes when
/// a card is suspended, resumed or buried.
library;

import 'package:niman/src/flashcards/review_state.dart';

/// What can be done to a card to keep it out of study, or to bring it back.
enum CardHold {
  /// Out of study until it is resumed.
  suspend,

  /// Back in study; a burial is lifted too.
  resume,

  /// Out of study for the rest of the study day.
  bury,
}

/// The state of a card whose state is [state] — null for a card never
/// graded — after [hold], on the study day [today] (a date at midnight), as
/// of [now].
///
/// A card never graded that is suspended or buried gets a state of its own,
/// one that says it is still new; resuming it keeps that state, with no hold
/// left, so the merge of two devices needs no deletion to tell.
ReviewState heldCard(
  ReviewState? state,
  CardHold hold, {
  required DateTime today,
  required DateTime now,
}) => switch (hold) {
  CardHold.suspend =>
    state?.withSuspended(on: true, now: now) ??
        ReviewState.unreviewed(today: today, now: now, suspended: true),
  CardHold.resume =>
    state?.withSuspended(on: false, now: now) ??
        ReviewState.unreviewed(
          today: today,
          now: now,
          suspended: true,
        ).withSuspended(on: false, now: now),
  CardHold.bury =>
    state?.withBuried(today: today, now: now) ??
        ReviewState.unreviewed(today: today, now: now),
};

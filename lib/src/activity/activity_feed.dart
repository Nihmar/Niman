/// What the app tells the activity record (#1576) as it happens: a reader
/// moved, a card was graded, a word was written. The panes say it here and
/// know nothing of the record; the library's `ActivityRecorder` listens, and
/// with nothing recorded nobody does.
library;

import 'dart:async';

/// Something done in the library at [root].
sealed class ActivityEvent {
  const new(this.root);

  /// The library's absolute path.
  final String root;
}

/// A book, a PDF or a comic moved under its reader, or a voice went on
/// reading it.
final class ReaderMoved extends ActivityEvent {
  /// A move; [aloud] when it is the voice's.
  const new(super.root, {this.aloud = false});

  /// Whether a voice is reading: it goes on with the screen off.
  final bool aloud;
}

/// A book, a PDF or a comic was closed.
final class ReaderLeft extends ActivityEvent {
  /// The document closed.
  const new(super.root);
}

/// A study began, or something was done in it.
final class StudyMoved extends ActivityEvent {
  /// A step of the study.
  const new(super.root);
}

/// A study ended.
final class StudyLeft extends ActivityEvent {
  /// The end of the study.
  const new(super.root);
}

/// Cards were reviewed, or a review was taken back.
final class CardsReviewed extends ActivityEvent {
  /// [cards] more, below zero for fewer.
  const new(super.root, this.cards);

  /// How many cards more.
  final int cards;
}

/// The words the user wrote in a note changed.
final class WordsWritten extends ActivityEvent {
  /// [words] more, below zero for fewer.
  const new(super.root, this.words);

  /// How many words more.
  final int words;
}

/// The user made a note.
final class NoteMade extends ActivityEvent {
  /// A note made by hand.
  const new(super.root);
}

/// Where the events pass.
abstract final class ActivityFeed {
  // Told at once: an event stands for the moment it happened, and the last
  // ones come as the library closes.
  static final StreamController<ActivityEvent> _events =
      StreamController<ActivityEvent>.broadcast(sync: true);

  /// The events of every library, as they happen.
  static Stream<ActivityEvent> get events => _events.stream;

  /// Tells that a note was made by hand in the library at [root]; none is
  /// open when it is null.
  static void noteMade(String? root) {
    if (root != null) tell(NoteMade(root));
  }

  /// Tells [event].
  static void tell(ActivityEvent event) => _events.add(event);
}

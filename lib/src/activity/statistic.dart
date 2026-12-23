import 'package:niman/src/activity/activity_choice.dart';
import 'package:niman/src/activity/activity_totals.dart';

/// A number the Statistics page shows (#1576).
enum Statistic {
  /// Tasks done, from `done.txt`.
  tasks(null),

  /// Days with a journal entry.
  journal(null),

  /// Books, PDFs and comics finished, from their companion notes.
  books(null),

  /// Minutes read.
  reading(ActivityNumber.read),

  /// Minutes studied.
  study(ActivityNumber.study),

  /// Cards reviewed.
  cards(ActivityNumber.cards),

  /// Words written.
  words(ActivityNumber.words),

  /// Notes created.
  notes(ActivityNumber.notes);

  new(this.number);

  /// The number of the activity record it is; null for one the library's own
  /// files are counted for, as far back as they go.
  final ActivityNumber? number;

  /// The answer it waits on, null for one that needs none.
  ActivityKind? get kind => switch (number) {
    final number? => ActivityKind.of(number),
    null => null,
  };

  /// Whether it is minutes.
  bool get isTime => this == reading || this == study;
}

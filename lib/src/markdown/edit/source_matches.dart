import 'package:flutter/widgets.dart';

/// The matches a view paints, line by line.
abstract interface class SourceMatches implements Listenable {
  /// Whether the bar is open: the caret it moves is followed as the writer's
  /// is.
  bool get visible;

  /// The matches overlapping `[start, end)` of the note, clipped to it and
  /// made local to [start], each with whether it is the current one.
  Iterable<(int, int, bool)> within(int start, int end);

  /// The range the search is held to — *find in selection* — cut to
  /// `[start, end)` and made local to [start]; null when it holds nothing
  /// there, or the search is not held to one.
  (int, int)? scopeWithin(int start, int end);

  /// Whether a match starts in `[start, end)`, and whether the current one
  /// does: what the overview ruler asks of each pixel row of its track
  /// (#1402), a binary search whatever the number of matches.
  ({bool any, bool current}) startingWithin(int start, int end);
}

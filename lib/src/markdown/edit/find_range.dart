/// The stretch of a note a find bar is held to (#1394): *find in selection*.
library;

import 'package:flutter/foundation.dart';

/// `[start, end)` of a note, and how an edit moves it.
@immutable
final class FindRange {
  /// The range from [start] to [end].
  const new(this.start, this.end);

  /// Where the range starts.
  final int start;

  /// Where the range ends.
  final int end;

  /// Whether the range holds nothing.
  bool get isEmpty => end <= start;

  /// This range once [removed] code units at [at] have been replaced by
  /// [inserted] — the text a writer types at either edge of it, or a match in
  /// it that is replaced, stays inside it; an edit wholly before it moves it,
  /// one wholly after it leaves it, and one across an edge takes the edge to
  /// where the edit starts (or, for the end, where what it wrote ends).
  FindRange through(int at, int removed, int inserted) {
    final delta = inserted - removed;
    final cutEnd = at + removed;
    final int from;
    if (start <= at) {
      from = start;
    } else if (start >= cutEnd) {
      from = start + delta;
    } else {
      from = at;
    }
    final int to;
    if (end < at || (end == at && removed > 0)) {
      to = end;
    } else if (end >= cutEnd) {
      to = end + delta;
    } else {
      to = at + inserted;
    }
    return FindRange(from, to < from ? from : to);
  }

  /// This range cut to a note [length] long.
  FindRange clampTo(int length) =>
      FindRange(start.clamp(0, length), end.clamp(0, length));

  @override
  bool operator ==(Object other) =>
      other is FindRange && start == other.start && end == other.end;

  @override
  int get hashCode => Object.hash(start, end);

  @override
  String toString() => 'FindRange($start, $end)';
}

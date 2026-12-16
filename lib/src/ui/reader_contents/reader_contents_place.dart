/// Where a list of contents is scrolled to have one of its rows in view,
/// worked out from the rows around that one alone: contents of ten thousand
/// entries open at their middle as fast as at their start.
library;

import 'dart:math' as math;

/// The row a list starts being laid out from, and how far past its top the
/// view is.
typedef ReaderContentsPlace = ({int first, double offset});

/// The place that puts [row], of [count], about a third of the way down a
/// view [viewport] high — nearer an edge where the list ends before, so that
/// it never opens on empty room it could have filled. [heightOf] measures a
/// row; only the rows that can be in view are measured.
ReaderContentsPlace readerContentsPlace({
  required int count,
  required int row,
  required double viewport,
  required double Function(int row) heightOf,
}) {
  if (count == 0 || viewport <= 0) return (first: 0, offset: 0);
  var first = row.clamp(0, count - 1);
  final lead = (viewport - heightOf(first)) / 3;
  var above = 0.0;
  while (first > 0) {
    final height = heightOf(first - 1);
    if (above + height > lead) break;
    above += height;
    first--;
  }
  var filled = 0.0;
  for (var at = first; at < count && filled < viewport; at++) {
    filled += heightOf(at);
  }
  if (filled >= viewport) return (first: first, offset: 0);
  // The list ends in the view: its last row sits on the view's bottom.
  while (first > 0 && filled < viewport) {
    first--;
    filled += heightOf(first);
  }
  return (first: first, offset: math.max(0, filled - viewport));
}

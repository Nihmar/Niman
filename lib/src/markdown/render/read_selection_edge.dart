/// An end of the read view's selection, in the note's own terms.
library;

import 'package:meta/meta.dart';

/// Where an edge stands to the block on its line.
enum ReadEdgeSide {
  /// Over the block, which is after the edge.
  before,

  /// Among the block's characters, which the block itself keeps.
  inside,

  /// Under the block, which is before the edge.
  after,
}

/// Where a selection starts, or ends: the blocks are known by their first
/// line, so an edge holds while the ones around it come and go.
@immutable
final class ReadSelectionEdge implements Comparable<ReadSelectionEdge> {
  /// An edge on [side] of the block on [line].
  const new(this.line, this.side);

  /// Over everything from [line] on.
  const new before(this.line) : side = ReadEdgeSide.before;

  /// Under everything up to [line].
  const new after(this.line) : side = ReadEdgeSide.after;

  /// The line it stands by: a block's first, for one inside it.
  final int line;

  /// Which side of it.
  final ReadEdgeSide side;

  /// Where the block starting on line [block] is: before the edge (-1), after
  /// it (1), or with the edge in it (0).
  int placeOf(int block) => switch (side) {
    ReadEdgeSide.before => block < line ? -1 : 1,
    ReadEdgeSide.inside => block.compareTo(line),
    ReadEdgeSide.after => block > line ? 1 : -1,
  };

  @override
  int compareTo(ReadSelectionEdge other) => line != other.line
      ? line.compareTo(other.line)
      : side.index.compareTo(other.side.index);

  @override
  bool operator ==(Object other) =>
      other is ReadSelectionEdge && other.line == line && other.side == side;

  @override
  int get hashCode => Object.hash(line, side);
}

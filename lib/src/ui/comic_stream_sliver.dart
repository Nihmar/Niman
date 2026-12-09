/// The pages of a comic read as a stream, laid out where the stream's
/// geometry puts them (#1420).
///
/// Flutter's list of pages of varied heights (`SliverVariedExtentList`)
/// adds up the heights of every page above the one it places, for each page
/// it places and on every frame of a scroll, and it takes its length from
/// the mean height of the pages it holds at the moment times the pages left.
/// With pages of different heights, as a webtoon's slices are, that length
/// changed whenever a page came into its reach, and a change of length
/// restarts a fling, whose first frame does not move. The geometry has
/// where each page starts and the column's whole height already: this
/// sliver asks it, so a frame costs as much at the last page as at the
/// first, and the length is the column's from the first frame on.
library;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:niman/src/ui/comic_stream_geometry.dart';

/// The pages [delegate] builds, one under the other where [stream] puts
/// them.
final class ComicStreamSliver extends SliverMultiBoxAdaptorWidget {
  /// Lays the pages [delegate] builds out by [stream].
  const new({required super.delegate, required this.stream, super.key});

  /// Where each page starts, and how high the column is.
  final ComicStreamGeometry stream;

  @override
  RenderComicStreamSliver createRenderObject(BuildContext context) =>
      RenderComicStreamSliver(
        childManager: context as SliverMultiBoxAdaptorElement,
        stream: stream,
      );

  @override
  void updateRenderObject(
    BuildContext context,
    RenderComicStreamSliver renderObject,
  ) {
    renderObject.stream = stream;
  }
}

/// The render object of a [ComicStreamSliver].
final class RenderComicStreamSliver extends RenderSliverFixedExtentBoxAdaptor {
  /// Lays the children [childManager] gives out by [_stream].
  new({required super.childManager, required this._stream});

  ComicStreamGeometry _stream;

  /// Where each page starts, and how high the column is.
  ComicStreamGeometry get stream => _stream;
  set stream(ComicStreamGeometry value) {
    if (identical(value, _stream) || value == _stream) return;
    _stream = value;
    markNeedsLayout();
  }

  @override
  double? get itemExtent => null;

  @override
  ItemExtentBuilder get itemExtentBuilder => _extentOf;

  double? _extentOf(int index, SliverLayoutDimensions dimensions) =>
      index >= 0 && index < _stream.pageCount ? _stream.extentOf(index) : null;

  @override
  double indexToLayoutOffset(double itemExtent, int index) =>
      _stream.startOf(index.clamp(0, _stream.pageCount));

  @override
  int getMinChildIndexForScrollOffset(double scrollOffset, double itemExtent) =>
      _stream.lastStartingBefore(scrollOffset);

  @override
  int getMaxChildIndexForScrollOffset(double scrollOffset, double itemExtent) =>
      _stream.lastStartingBefore(scrollOffset);

  @override
  double computeMaxScrollOffset(
    SliverConstraints constraints,
    double itemExtent,
  ) => _stream.total;

  @override
  double estimateMaxScrollOffset(
    SliverConstraints constraints, {
    int? firstIndex,
    int? lastIndex,
    double? leadingScrollOffset,
    double? trailingScrollOffset,
  }) => _stream.total;
}

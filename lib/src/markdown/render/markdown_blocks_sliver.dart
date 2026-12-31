/// A sliver that places its children from a height map and measures the ones it
/// draws (#251).
///
/// The read view's first sliver **forced** an extent on every child
/// (`SliverVariedExtentList`), which clipped every block taller than its
/// estimate (#250); the second **measured** every child (`SliverList`), which
/// draws a long note correctly and makes a far jump cost the note — 2 772 ms
/// and 3 156 of 7 530 blocks built on the geometry note, because a list cannot
/// place a child it has not laid out. This one does both halves of the job the
/// way §8.4.4 says they belong together: **positions come from the map, heights
/// from the layout**.
///
/// So a jump lays out the blocks the viewport shows and nothing else, and a
/// block the map mis-estimated is drawn at its own height — the one thing the
/// forcing sliver could not do. The price is what the map does not know: a jump
/// into a region no frame has reached lands where the *estimates* say it is,
/// and the frame that lands there corrects the map.
///
/// **What is on screen stays there while the map is corrected.** A block
/// measured above the viewport moves the offset of everything below it, so the
/// scroll offset is moved with it, in the same layout: a paragraph estimated
/// at one line and drawn at twenty put another page under a reader going back
/// in a book, at every step. One block is *held* — one the reader is looking
/// at — the ones above it are measured from it upwards, and what they add or
/// take is the sliver's `scrollOffsetCorrection` (§8.4.3). The number of the
/// offset changes; nothing on the screen does.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart' show precisionErrorTolerance;
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:niman/src/markdown/render/block_heights.dart';
import 'package:niman/src/markdown/render/kept_alive_place.dart';
import 'package:niman/src/markdown/render/read_pages.dart';

/// The read view's sliver: children placed by [heights], measured as they are
/// laid out.
final class SliverMarkdownBlocks extends SliverMultiBoxAdaptorWidget {
  /// Creates the sliver; [delegate] builds the blocks lazily.
  const new({
    required super.delegate,
    required this.heights,
    this.segment = false,
    this.inColumns = false,
    this.reading = false,
    this.pages,
    super.key,
  });

  /// The heights: the positions this sliver places its children at, and where
  /// the heights it measures go.
  final BlockHeights heights;

  /// Whether the sliver is one run of a note cut at its side-by-side
  /// `columns` blocks (#729), which lays out nothing while it is wholly
  /// outside the cache area.
  final bool segment;

  /// Whether the sliver is a part of a side-by-side block, beside or among
  /// others: a correction is the whole block's to make (`SliverColumns`),
  /// since the columns of a row scroll as one.
  final bool inColumns;

  /// Whether the blocks are only read. A block cut by the viewport's top that
  /// changes height — a picture decoded — then grows upwards, out of the way
  /// of the text under it. One being written grows downwards: its first rows,
  /// and the caret in them, stay where they are.
  final bool reading;

  /// The pages the blocks are shown in, when they are turned rather than
  /// scrolled: what is under the page's end is not drawn.
  final ReadPages? pages;

  // A child whose key says it moved goes to its new place, and the place it
  // left is built: with a hole there the children would not be a run.
  @override
  SliverMultiBoxAdaptorElement createElement() =>
      SliverMultiBoxAdaptorElement(this, replaceMovedChildren: true);

  @override
  RenderSliverMarkdownBlocks createRenderObject(BuildContext context) {
    return RenderSliverMarkdownBlocks(
        childManager: context as SliverMultiBoxAdaptorElement,
        heights: heights,
      )
      ..generation = heights.generation
      ..segment = segment
      ..inColumns = inColumns
      ..reading = reading
      ..pages = pages;
  }

  @override
  void updateRenderObject(
    BuildContext context,
    RenderSliverMarkdownBlocks renderObject,
  ) {
    // The same map spliced (a line added or removed) is a layout out of date
    // just as much as a new map is.
    renderObject
      ..segment = segment
      ..inColumns = inColumns
      ..reading = reading
      ..pages = pages;
    if (renderObject.heights == heights &&
        renderObject.generation == heights.generation) {
      return;
    }
    renderObject
      ..heights = heights
      ..generation = heights.generation
      ..markNeedsLayout();
  }
}

/// What a layout keeps where it is on screen: block `index`, or the end of the
/// run when it is one past the last, placed at `offset` by the layout before.
typedef _Held = ({int index, double offset});

/// The render object behind [SliverMarkdownBlocks].
final class RenderSliverMarkdownBlocks extends RenderSliverMultiBoxAdaptor
    with KeptAlivePlace {
  /// Creates the render object.
  new({required super.childManager, required this.heights});

  /// Less of a block than this on screen is none of it: a sum of heights is
  /// not exact to the last digit, and a block that ends at the viewport's top
  /// is not the one being read.
  static const double _hair = 0.5;

  /// The heights this layout places its children by, and the record of what it
  /// measured — set from [SliverMarkdownBlocks.updateRenderObject], which also
  /// asks for the layout that reads it.
  BlockHeights heights;

  /// The map's generation this render object last laid out against.
  int generation = 0;

  /// [SliverMarkdownBlocks.segment].
  bool segment = false;

  /// [SliverMarkdownBlocks.inColumns].
  bool inColumns = false;

  /// [SliverMarkdownBlocks.reading].
  bool reading = false;

  /// The heights, and their generation, the children were last placed by:
  /// while they are the same, child `i` is the same block it was.
  BlockHeights? _placedBy;
  int _placedGeneration = 0;

  /// Where the last child ended, as it was placed.
  double _placedEnd = 0;

  @override
  void performLayout() {
    childManager
      ..didStartLayout()
      ..setDidUnderflow(false);
    geometry = heights.length == 0 ? SliverGeometry.zero : _layOut();
    _placedBy = heights;
    _placedGeneration = heights.generation;
    childManager.didFinishLayout();
    _pages?.laidOut();
  }

  /// The pages the blocks are turned in; null when they are scrolled.
  ReadPages? get pages => _pages;
  ReadPages? _pages;
  set pages(ReadPages? value) {
    if (identical(value, _pages)) return;
    _pages?.dropped(this);
    _pages = value?..sliver = this;
    markNeedsLayout();
  }

  @override
  void dispose() {
    _pages?.dropped(this);
    super.dispose();
  }

  /// How much of the sliver, from the top of what shows, is the page.
  double _pageExtent(ReadPages pages) {
    final start = constraints.scrollOffset;
    return math.min(pages.endOf(start) - start, geometry!.paintExtent);
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final pages = _pages;
    if (pages == null || firstChild == null) {
      super.paint(context, offset);
      return;
    }
    context.pushClipRect(
      needsCompositing,
      offset,
      // The sides stay open: a ribbon, a hyphen are drawn in the margin.
      Rect.fromLTRB(
        -constraints.crossAxisExtent,
        0,
        2 * constraints.crossAxisExtent,
        _pageExtent(pages),
      ),
      super.paint,
    );
  }

  @override
  bool hitTestChildren(
    SliverHitTestResult result, {
    required double mainAxisPosition,
    required double crossAxisPosition,
  }) {
    final pages = _pages;
    if (pages != null && mainAxisPosition >= _pageExtent(pages)) return false;
    return super.hitTestChildren(
      result,
      mainAxisPosition: mainAxisPosition,
      crossAxisPosition: crossAxisPosition,
    );
  }

  SliverGeometry _layOut() {
    final constraints = this.constraints;
    final count = heights.length;
    final childConstraints = constraints.asBoxConstraints();
    // The cache area, not the viewport: a block that starts above the viewport
    // is laid out from its own top, so a partially visible paragraph shows its
    // beginning rather than its middle.
    final rangeStart = constraints.scrollOffset + constraints.cacheOrigin;
    // `cacheOrigin` is negative or zero, and the cache extent is counted from
    // it — the framework's own list adds it the same way, and leaving it out
    // laid out a cache extent more than the frame needed.
    final rangeEnd =
        constraints.scrollOffset +
        constraints.cacheOrigin +
        constraints.remainingCacheExtent;

    // A run of blocks between two side-by-side `columns` blocks (#729),
    // wholly outside the cache area: nothing is laid out, and the run is as
    // tall as its map says. `indexAt` falls back to the last block past
    // the end, which was one layout a frame for every such run. A whole
    // note's sliver keeps laying out its last block there, as it always
    // has: past its end is where a shrinking map leaves the scroll.
    final extent = heights.totalExtent;
    if (segment &&
        (constraints.remainingCacheExtent <= 0 || rangeStart >= extent)) {
      if (firstChild != null) collectGarbage(childCount, 0);
      return SliverGeometry(scrollExtent: extent, maxPaintExtent: extent);
    }

    _dropPastHole();
    final held = _held(rangeEnd);
    if (!_attach(math.min(held.index, count - 1), rangeStart, rangeEnd)) {
      return SliverGeometry.zero;
    }

    // Upwards from the held block, each measured: what the cache area shows
    // above it is laid out by its real heights, not by what the map thought.
    var first = held.index;
    var top = held.offset;
    var firstLaidOut = first < count ? _childAt(first) : null;
    if (firstLaidOut != null) _measure(firstLaidOut, first, childConstraints);
    bool wanted() =>
        first == count ||
        top > rangeStart ||
        // In a side-by-side block the offset may not follow: the cache area
        // is covered where the blocks now are, too.
        (inColumns && heights.offsetOf(first) > rangeStart);
    while (first > 0 && wanted()) {
      final above = firstLaidOut == null
          ? _childAt(count - 1)
          : childBefore(firstLaidOut) ??
                insertAndLayoutLeadingChild(
                  childConstraints,
                  parentUsesSize: true,
                );
      if (above == null) break;
      top -= _measure(above, --first, childConstraints);
      firstLaidOut = above;
    }

    // What the held block moved by, and the offset with it — not past the
    // start of the scroll view, where a note drawn shorter than estimated
    // ends up.
    final moved = heights.offsetOf(held.index) - held.offset;
    if (!inColumns && moved.abs() > precisionErrorTolerance) {
      _place();
      return SliverGeometry(
        scrollOffsetCorrection: math.max(
          moved,
          -(constraints.scrollOffset + constraints.precedingScrollExtent),
        ),
      );
    }

    // The walk down: every block from the held one to the range's end, each
    // placed where the map says and measured where the layout puts it.
    var lastLaidOut = count - 1;
    var endOffset = heights.offsetOf(held.index);
    final until = math.max(rangeEnd, rangeEnd + moved);
    var child = held.index < count ? _childAt(held.index) : null;
    for (var index = held.index; child != null; index++) {
      endOffset =
          heights.offsetOf(index) + _measure(child, index, childConstraints);
      lastLaidOut = index;
      if (endOffset >= until || index + 1 >= count) break;
      child =
          childAfter(child) ??
          insertAndLayoutChild(
            childConstraints,
            after: child,
            parentUsesSize: true,
          );
    }

    _keepRange(first, lastLaidOut);
    _place();

    // A sliver can never paint more than its own maximum, and an estimate is
    // allowed to be wrong in both directions — so what this frame really laid
    // out is the floor. At the note's end it is the truth, and the estimate
    // steps aside entirely (the framework's list does the same, which is why
    // `maxScrollExtent` stops creeping once the reader has been to the end).
    final total = lastLaidOut == count - 1
        ? endOffset
        : math.max(heights.totalExtent, endOffset);
    final firstTop = heights.offsetOf(first);
    if (lastLaidOut == count - 1) childManager.setDidUnderflow(true);
    return SliverGeometry(
      // The note's estimated height: a scrollbar and `maxScrollExtent` need a
      // number for the part no frame has reached, and the estimates are what
      // there is. It converges on the truth as the reader scrolls.
      scrollExtent: total,
      paintExtent: calculatePaintOffset(
        constraints,
        from: firstTop,
        to: endOffset,
      ),
      cacheExtent: calculateCacheOffset(
        constraints,
        from: firstTop,
        to: endOffset,
      ),
      maxPaintExtent: total,
      // Conservative, as the framework's own list is: flickering a clip away
      // mid-scroll shows a block outside the viewport for a frame.
      hasVisualOverflow:
          endOffset >
              constraints.scrollOffset + constraints.remainingPaintExtent ||
          constraints.scrollOffset > 0,
    );
  }

  /// What this layout keeps where it is on screen.
  ///
  /// A block the layout before placed, when there is one at the viewport's
  /// top or under it: where it was placed, not where the map says now, which
  /// an estimate worked out since (a chunk of the map first asked) may have
  /// moved. With none — a first layout, other blocks, a jump away from all
  /// of them — the block the map has at the viewport's top, by its top: the
  /// place a jump asked for.
  _Held _held(double rangeEnd) {
    final viewTop = constraints.scrollOffset;
    if (viewTop <= 0) return (index: 0, offset: 0);
    if (heldChild(viewTop, constraints.remainingPaintExtent, rangeEnd)
        case (:final child, :final offset)?) {
      return (index: indexOf(child), offset: offset);
    }
    final count = heights.length;
    final last = lastChild;
    if (_sameBlocks && last != null && indexOf(last) == count - 1) {
      // The whole run is above the viewport's top: what is read is under it.
      if (_placedEnd <= viewTop + _hair) {
        return (index: count, offset: _placedEnd);
      }
    }
    final index = heights.indexAt(viewTop + _hair) ?? count;
    return (index: index, offset: heights.offsetOf(index));
  }

  /// Whether the children are the blocks they were when they were placed.
  bool get _sameBlocks =>
      _placedBy == heights && _placedGeneration == heights.generation;

  /// The child the last layout placed that a reader with the viewport's top
  /// at [viewTop], [viewport] of it left, is looking at, and where it was
  /// placed; null when there is none before [rangeEnd].
  ///
  /// The block across the viewport's top, or — when that one may grow upwards
  /// ([reading]) — the first that starts inside the viewport, if any does.
  ({RenderBox child, double offset})? heldChild(
    double viewTop,
    double viewport,
    double rangeEnd,
  ) {
    if (!_sameBlocks) return null;
    ({RenderBox child, double offset})? across;
    RenderBox? next;
    for (var child = firstChild; child != null; child = next) {
      next = childAfter(child);
      final offset = childScrollOffset(child);
      final end = next == null ? _placedEnd : childScrollOffset(next);
      // Moved to another index since: no layout has placed it there yet.
      if (offset == null || end == null) return null;
      if (end <= viewTop + _hair) continue;
      if (offset >= rangeEnd) break;
      final here = (child: child, offset: offset);
      if (offset >= viewTop - _hair) {
        return across != null && offset >= viewTop + viewport ? across : here;
      }
      if (!reading) return here;
      across = here;
    }
    return across;
  }

  /// Lays [child], block [index], out and records its height, which is
  /// returned: the blocks placed after it already follow the height this one
  /// really has.
  double _measure(RenderBox child, int index, BoxConstraints constraints) {
    child.layout(constraints, parentUsesSize: true);
    final height = child.size.height;
    heights.measured(index, height);
    return height;
  }

  /// Places every child where the map now says it starts.
  void _place() {
    for (var child = firstChild; child != null; child = childAfter(child)) {
      (child.parentData! as SliverMultiBoxAdaptorParentData).layoutOffset =
          heights.offsetOf(indexOf(child));
    }
    final last = lastChild;
    if (last != null) _placedEnd = heights.offsetOf(indexOf(last) + 1);
  }

  /// The child that is block [index], which is among them.
  RenderBox? _childAt(int index) {
    var child = firstChild;
    while (child != null && indexOf(child) < index) {
      child = childAfter(child);
    }
    return child;
  }

  /// Sees to it that block [index], in the range from [rangeStart] to
  /// [rangeEnd], is among the children; false when it cannot be built.
  ///
  /// Whatever is outside the range is not this frame's business, and dropping
  /// it first is what makes a jump cheap in *both* directions: a sliver that
  /// walks to the target pays for every block it passes (the 2 772 ms above),
  /// and one that only grows at its ends pays for the blocks between here and
  /// there.
  bool _attach(int index, double rangeStart, double rangeEnd) {
    final last = heights.length - 1;
    _keepRange(
      math.min(index, heights.indexAt(math.max(0, rangeStart)) ?? last),
      math.max(index, heights.indexAt(rangeEnd) ?? last),
    );
    if (firstChild == null) {
      return addInitialChild(
        index: index,
        layoutOffset: heights.offsetOf(index),
      );
    }
    // Anything missing between what survived and the block: created one at a
    // time, which the range bounds — not the note.
    final childConstraints = constraints.asBoxConstraints();
    while (indexOf(firstChild!) > index) {
      final above = insertAndLayoutLeadingChild(
        childConstraints,
        parentUsesSize: true,
      );
      if (above == null) return false;
    }
    while (indexOf(lastChild!) < index) {
      final below = insertAndLayoutChild(
        childConstraints,
        after: lastChild,
        parentUsesSize: true,
      );
      if (below == null) return false;
    }
    return true;
  }

  /// Drops the children past the first index none of them has: lines pasted
  /// among them, more than there were, moved the ones below out of reach. The
  /// layout takes its children for a run, and builds what it misses.
  void _dropPastHole() {
    var run = 0;
    for (var child = firstChild; child != null; child = childAfter(child)) {
      if (indexOf(child) != indexOf(firstChild!) + run) {
        collectGarbage(0, childCount - run);
        return;
      }
      run++;
    }
  }

  /// Keeps only the children in `[first, last]`, and drops the rest.
  ///
  /// `collectGarbage` counts from the two ends, which is exactly where the
  /// stale children are: the range is contiguous, so anything below `first` is
  /// at the front and anything above `last` is at the back.
  void _keepRange(int first, int last) {
    var leading = 0;
    for (var child = firstChild; child != null; child = childAfter(child)) {
      if (indexOf(child) < first) {
        leading++;
      } else {
        break;
      }
    }
    var trailing = 0;
    for (var child = lastChild; child != null; child = childBefore(child)) {
      if (indexOf(child) > last) {
        trailing++;
      } else {
        break;
      }
    }
    if (leading > 0 || trailing > 0) collectGarbage(leading, trailing);
  }

  @override
  double? childScrollOffset(RenderObject child) {
    final parentData = child.parentData! as SliverMultiBoxAdaptorParentData;
    // No layout places a child kept alive out of sight: the map has where it
    // is now, not where it was when it left.
    if (parentData.keptAlive) {
      return heights.offsetOf(math.min(parentData.index!, heights.length));
    }
    return parentData.layoutOffset;
  }
}

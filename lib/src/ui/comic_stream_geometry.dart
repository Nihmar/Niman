/// Where each page of a comic read as a stream sits (#1420): one column of
/// pages at one width, no gaps, each as high as its shape makes it.
library;

import 'package:flutter/foundation.dart';
import 'package:niman/src/comic/picture_size.dart';

/// The height over the width of a page whose shape is not known yet and has
/// no known page before it: a portrait 3:2.
const double comicFallbackRatio = 1.5;

/// A place in the stream: the page at the top of the view and how far down
/// it the top is.
typedef ComicStreamPlace = ({int page, double fraction});

/// The extents of the pages of a stream and where each starts.
@immutable
final class ComicStreamGeometry {
  /// The geometry of [pageCount] pages that are [width] wide, given what is
  /// known of their [sizes].
  ///
  /// A page whose size is not known takes the shape of the last page known
  /// before it, so a strip of one width is laid out as it will be while the
  /// rest is still being measured, and the pages that turn out to differ
  /// move the ones below them by as little as they can.
  factory of(int pageCount, List<PictureSize?> sizes, double width) {
    final starts = List<double>.filled(pageCount + 1, 0);
    var ratio = comicFallbackRatio;
    for (var page = 0; page < pageCount; page++) {
      final size = page < sizes.length ? sizes[page] : null;
      if (size != null && size.width > 0) ratio = size.height / size.width;
      starts[page + 1] = starts[page] + width * ratio;
    }
    return ComicStreamGeometry._(starts, width);
  }

  const new _(this._starts, this.width);

  final List<double> _starts;

  /// The width every page is drawn at.
  final double width;

  /// How many pages there are.
  int get pageCount => _starts.length - 1;

  /// The height of the whole column.
  double get total => _starts.last;

  /// Whether the column has no height — a pane with no width — so that every
  /// page starts at 0 and none is further down than another: the first is
  /// the one in view, the rest are nowhere (#1439).
  bool get isFlat => total <= 0;

  /// Where page [page] starts, counted from the top of the column.
  double startOf(int page) => _starts[page];

  /// The height page [page] is drawn at.
  double extentOf(int page) => _starts[page + 1] - _starts[page];

  /// The page at [offset] from the top of the column, and how far down it
  /// that is: the first page above 0, the last below the end.
  ComicStreamPlace placeAt(double offset) {
    if (pageCount == 0 || isFlat) return (page: 0, fraction: 0);
    var low = 0;
    var high = pageCount - 1;
    while (low < high) {
      final middle = (low + high + 1) ~/ 2;
      if (_starts[middle] <= offset) {
        low = middle;
      } else {
        high = middle - 1;
      }
    }
    final extent = extentOf(low);
    final fraction = extent <= 0 ? 0.0 : (offset - _starts[low]) / extent;
    return (page: low, fraction: fraction.clamp(0, 1).toDouble());
  }

  /// The last page that starts above [offset], counted from the top of the
  /// column: the page [offset] falls in, or the one that ends right at it.
  /// The first page at or above the top, the last below the end.
  int lastStartingBefore(double offset) {
    if (pageCount == 0 || isFlat || offset <= 0) return 0;
    var low = 0;
    var high = pageCount - 1;
    while (low < high) {
      final middle = (low + high + 1) ~/ 2;
      if (_starts[middle] < offset) {
        low = middle;
      } else {
        high = middle - 1;
      }
    }
    return low;
  }

  /// The offset of [place] from the top of the column.
  double offsetOf(ComicStreamPlace place) {
    final page = place.page.clamp(0, pageCount - 1);
    return _starts[page] + extentOf(page) * place.fraction.clamp(0, 1);
  }

  @override
  bool operator ==(Object other) =>
      other is ComicStreamGeometry &&
      other.width == width &&
      listEquals(other._starts, _starts);

  @override
  int get hashCode => Object.hash(width, _starts.length, total);
}

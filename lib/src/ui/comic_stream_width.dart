/// How the column of a comic read as a stream takes its width: what Control
/// and the wheel make of it, and the width its pages are decoded at while it
/// is being changed.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:niman/src/comic/comic_width.dart';
import 'package:niman/src/preview/decode_bound.dart';

/// The most the column widens to, as a multiple of its own width.
const double comicStreamMaxZoom = 4;

/// What a turn of the wheel makes of a column: the width to keep, null for
/// the one it has, the zoom over it, and how wide it is drawn.
typedef ComicWheeled = ({ComicWidth? width, double zoom, double drawn});

/// A column whose width is [column], drawn [drawn] wide in a window of
/// [viewport], after the wheel asked for [factor] times as much.
///
/// Up to the window's width it is the column's width that changes, for good;
/// past it the column is zoomed, for as long as it is open. A column wider
/// than the window already keeps its width, which another window has room
/// for. A zoom on its way back rests at the window's width, so that it does
/// not end in a narrower column than it began with.
ComicWheeled comicWheeled({
  required double column,
  required double drawn,
  required double viewport,
  required double factor,
}) {
  final target = drawn * factor;
  if (target >= viewport || drawn > viewport) {
    final zoom = (target / viewport).clamp(1, comicStreamMaxZoom).toDouble();
    return (
      width: column >= viewport ? null : ComicWidth.window,
      zoom: zoom,
      drawn: viewport * zoom,
    );
  }
  // A window with no room for a narrower column keeps the one it has.
  if (viewport <= minComicWidth) return (width: null, zoom: 1, drawn: viewport);
  final width = math.max(minComicWidth, target);
  return (width: ComicWidth.custom(width), zoom: 1, drawn: width);
}

/// The width the pages of a column are decoded at: the column's, once it has
/// rested. A slider dragged, a wheel turned or a window resized crosses many
/// widths, and each would have every page in reach decoded again, and one
/// read from a catalog fetched again.
final class ComicDecodeWidth {
  /// Calls [onSettled] when the width to decode at changes by itself.
  new(this.onSettled);

  /// How long a width stays before the pages are decoded at it.
  static const Duration rest = Duration(milliseconds: 200);

  /// The pages are to be decoded at another width.
  final void Function() onSettled;

  double? _settled;
  double _asked = 0;
  Timer? _timer;

  /// The width to decode at for a column drawn [width] wide on a screen of
  /// [ratio] device pixels each.
  double of(double width, double ratio) {
    final settled = _settled;
    if (settled == null ||
        decodeBound(settled, ratio) == decodeBound(width, ratio)) {
      _timer?.cancel();
      _timer = null;
      return _asked = _settled = width;
    }
    if (width != _asked || _timer == null) {
      _asked = width;
      _timer?.cancel();
      _timer = Timer(rest, () {
        _timer = null;
        _settled = _asked;
        onSettled();
      });
    }
    return settled;
  }

  /// Lets the width waited for go.
  void dispose() => _timer?.cancel();
}

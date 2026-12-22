/// Where the phone's column puts each tile: two columns, filled in the
/// tiles' order.
///
/// A half tile goes to the column that is free higher up, the left one when
/// both are free at the same height; a full one starts under both. No tile
/// ever starts above one before it, so the Home reads top to bottom, left
/// to right, in the order it is kept in. What a lone half tile leaves beside
/// it stays empty.
library;

import 'dart:math';

import 'package:niman/src/home/home_tile.dart';

/// A tile to place: how many columns it takes and how tall it is drawn.
typedef HomeColumnBox = ({int columns, double height});

/// Where a tile stands: 0 for the left column, 1 for the right one.
typedef HomeColumnPlace = ({int column, double top});

/// Places [boxes] in order, [gap] apart.
({List<HomeColumnPlace> places, double height}) placeHomeColumn(
  List<HomeColumnBox> boxes, {
  required double gap,
}) {
  // The first free height of each column, the gap over it counted.
  var left = 0.0;
  var right = 0.0;
  final places = <HomeColumnPlace>[];
  for (final box in boxes) {
    if (box.columns >= HomeTile.phoneColumnCount) {
      final top = max(left, right);
      places.add((column: 0, top: top));
      left = right = top + box.height + gap;
    } else if (right < left - _sameHeight) {
      places.add((column: 1, top: right));
      right += box.height + gap;
    } else {
      places.add((column: 0, top: left));
      left += box.height + gap;
    }
  }
  return (places: places, height: max(0, max(left, right) - gap));
}

/// Two heights closer than this are the same: sums of the same rows, added
/// in another order.
const double _sameHeight = 0.5;

/// The place among [others] where [moved], held with its corner at
/// ([left], [top]) of a column [width] wide, would stand closest to it: how
/// many of them come before it. [from] is the place it was taken from, kept
/// when another is no closer.
///
/// Asked of where every place would put the tile, and not of what is under
/// the finger: the others make room while it is dragged, and an answer that
/// depended on them would swing back and forth.
int nearestHomePlace(
  List<HomeColumnBox> others,
  HomeColumnBox moved, {
  required double left,
  required double top,
  required double width,
  required double gap,
  required int from,
}) {
  final step = (width - gap) / HomeTile.phoneColumnCount + gap;
  var nearest = from;
  var least = double.infinity;
  // ponytail: O(n²) over the shown tiles, a dozen at most.
  for (final at in [
    from,
    for (var i = 0; i <= others.length; i++)
      if (i != from) i,
  ]) {
    final place = placeHomeColumn([
      ...others.take(at),
      moved,
      ...others.skip(at),
    ], gap: gap).places[at];
    final x = place.column * step - left;
    final y = place.top - top;
    final far = x * x + y * y;
    if (far < least - _sameHeight) {
      nearest = at;
      least = far;
    }
  }
  return nearest;
}

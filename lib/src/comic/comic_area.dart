/// An area of a comic's page (#1420), as a reader draws it and as a link names
/// it: a rectangle of fractions of the page while it is drawn, `PageArea`
/// percents once it is kept.
library;

import 'dart:ui';

import 'package:niman/src/reading/book_location.dart' show PageArea;

/// The least an area spans, as a fraction of the page, on either side: a
/// drag smaller than that is a slip of the hand, not an area.
const double comicMinArea = 0.02;

/// The whole page, as fractions.
const Rect comicWholePage = Rect.fromLTRB(0, 0, 1, 1);

/// The corner of an area a handle holds.
enum ComicCorner {
  /// The left and top edges meet.
  topLeft,

  /// The right and top edges meet.
  topRight,

  /// The left and bottom edges meet.
  bottomLeft,

  /// The right and bottom edges meet.
  bottomRight;

  /// This corner of [rect].
  Offset of(Rect rect) => switch (this) {
    ComicCorner.topLeft => rect.topLeft,
    ComicCorner.topRight => rect.topRight,
    ComicCorner.bottomLeft => rect.bottomLeft,
    ComicCorner.bottomRight => rect.bottomRight,
  };

  /// The corner across [rect]: the one that stays put while this one is
  /// dragged.
  Offset oppositeOf(Rect rect) => switch (this) {
    ComicCorner.topLeft => rect.bottomRight,
    ComicCorner.topRight => rect.bottomLeft,
    ComicCorner.bottomLeft => rect.topRight,
    ComicCorner.bottomRight => rect.topLeft,
  };
}

/// [point], held inside the page.
Offset clampToPage(Offset point) =>
    Offset(point.dx.clamp(0, 1).toDouble(), point.dy.clamp(0, 1).toDouble());

/// The area between [from] and [to], both fractions of the page: held inside
/// it, whichever way the drag went.
Rect areaBetween(Offset from, Offset to) =>
    Rect.fromPoints(clampToPage(from), clampToPage(to));

/// Whether [area] spans enough of the page to be one.
bool isUsableArea(Rect area) =>
    area.width >= comicMinArea && area.height >= comicMinArea;

/// [area], fractions of the page, as the percents a link carries, to one
/// decimal; null when rounding leaves it with no width or no height.
PageArea? pageAreaOf(Rect area) {
  double percent(double fraction) => (fraction.clamp(0, 1) * 1000).round() / 10;
  final left = percent(area.left);
  final top = percent(area.top);
  final right = percent(area.right);
  final bottom = percent(area.bottom);
  if (right <= left || bottom <= top) return null;
  return (left: left, top: top, right: right, bottom: bottom);
}

/// [area] as fractions of the page.
Rect unitRectOf(PageArea area) => Rect.fromLTRB(
  area.left / 100,
  area.top / 100,
  area.right / 100,
  area.bottom / 100,
);

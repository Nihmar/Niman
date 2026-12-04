/// The choices a comic is read with (#1420): the mode, the axis the pages
/// turn along, the direction of reading, and when two pages share a view.
library;

/// How the pages are laid out.
enum ComicMode {
  /// One view at a time, turned to the next.
  pages,

  /// One long column the reader scrolls: a webtoon.
  stream;

  /// The mode with this [name]; anything unknown is [pages].
  static ComicMode fromName(Object? name) => tryName(name) ?? ComicMode.pages;

  /// The mode with this [name], or null.
  static ComicMode? tryName(Object? name) {
    for (final mode in values) {
      if (mode.name == name) return mode;
    }
    return null;
  }
}

/// The axis the pages turn along.
enum ComicAxis {
  /// Side to side, as a book.
  horizontal,

  /// Up and down.
  vertical;

  /// The axis with this [name]; anything unknown is [horizontal].
  static ComicAxis fromName(Object? name) =>
      tryName(name) ?? ComicAxis.horizontal;

  /// The axis with this [name], or null.
  static ComicAxis? tryName(Object? name) {
    for (final axis in values) {
      if (axis.name == name) return axis;
    }
    return null;
  }
}

/// The direction a comic is read in.
enum ComicDirection {
  /// Left to right, the west's.
  leftToRight,

  /// Right to left, a manga's.
  rightToLeft;

  /// The direction with this [name]; anything unknown is [leftToRight].
  static ComicDirection fromName(Object? name) =>
      tryName(name) ?? ComicDirection.leftToRight;

  /// The direction with this [name], or null.
  static ComicDirection? tryName(Object? name) {
    for (final direction in values) {
      if (direction.name == name) return direction;
    }
    return null;
  }
}

/// When two pages share a view, as the two halves of an open book.
enum ComicSpreads {
  /// Never: one page to a view.
  never,

  /// When the screen is wide.
  wide,

  /// Whatever the screen.
  always;

  /// The setting with this [name]; anything unknown is [wide].
  static ComicSpreads fromName(Object? name) =>
      tryName(name) ?? ComicSpreads.wide;

  /// The setting with this [name], or null.
  static ComicSpreads? tryName(Object? name) {
    for (final spreads in values) {
      if (spreads.name == name) return spreads;
    }
    return null;
  }
}

/// How a comic is laid out (#1420): the look's settings, over which what the
/// comic says of itself and what the reader chose for it have their say.
library;

import 'package:meta/meta.dart';
import 'package:niman/src/comic/comic_choice.dart';
import 'package:niman/src/comic/comic_hints.dart';
import 'package:niman/src/comic/comic_look.dart';
import 'package:niman/src/comic/comic_options.dart';
import 'package:niman/src/comic/comic_width.dart';

/// The mode, the axis, the direction, the spreads, the cover and the width as
/// one comic is read with.
@immutable
final class ComicLayout {
  /// A layout, every field given.
  const new({
    required this.mode,
    required this.axis,
    required this.direction,
    required this.spreads,
    required this.coverAlone,
    required this.width,
  });

  /// The layout of a comic that says [hints] of itself, for which the reader
  /// chose [choice], under [look].
  ///
  /// Each field takes the first of three: the choice, which is the reader's
  /// word for this comic; the hint, which is the comic's own (the direction
  /// and the stream); the look, the library's. The hints only speak where
  /// they say something, and the axis, the spreads, the cover and the
  /// width are no hint's business.
  factory resolve(ComicLook look, ComicHints hints, ComicChoice choice) {
    final stream = hints.stream;
    final rightToLeft = hints.rightToLeft;
    return ComicLayout(
      mode:
          choice.mode ??
          (stream == null
              ? look.mode
              : stream
              ? ComicMode.stream
              : ComicMode.pages),
      axis: choice.axis ?? look.axis,
      direction:
          choice.direction ??
          (rightToLeft == null
              ? look.direction
              : rightToLeft
              ? ComicDirection.rightToLeft
              : ComicDirection.leftToRight),
      spreads: choice.spreads ?? look.spreads,
      coverAlone: choice.coverAlone ?? look.coverAlone,
      width: choice.width ?? look.width,
    );
  }

  /// Pages turned one view at a time, or one column scrolled.
  final ComicMode mode;

  /// The axis the pages turn along; a stream scrolls up and down whatever
  /// it says.
  final ComicAxis axis;

  /// The direction read in.
  final ComicDirection direction;

  /// When two pages share a view; only in [ComicMode.pages].
  final ComicSpreads spreads;

  /// Whether the cover stands on its own when pages are paired.
  final bool coverAlone;

  /// How wide the pages are; only in [ComicMode.stream].
  final ComicWidth width;

  /// Whether the comic is read from right to left.
  bool get rightToLeft => direction == ComicDirection.rightToLeft;

  @override
  bool operator ==(Object other) =>
      other is ComicLayout &&
      other.mode == mode &&
      other.axis == axis &&
      other.direction == direction &&
      other.spreads == spreads &&
      other.coverAlone == coverAlone &&
      other.width == width;

  @override
  int get hashCode =>
      Object.hash(mode, axis, direction, spreads, coverAlone, width);

  @override
  String toString() =>
      'ComicLayout($mode, $axis, $direction, $spreads, $coverAlone, $width)';
}

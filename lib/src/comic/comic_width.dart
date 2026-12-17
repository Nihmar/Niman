/// How wide a comic's pages are where they are read as one column: the width
/// the comics have by themselves, one the reader set, or the whole window.
///
/// A width set is in logical pixels, never a share of the window: it is kept
/// with the comic's place and synced, and the share that suits a desktop is a
/// sliver on a phone. A screen narrower than it is filled.
library;

import 'dart:math' as math;

import 'package:meta/meta.dart';

/// The narrowest width that can be set.
const double minComicWidth = 400;

/// The widest the slider sets; Control and the wheel go on to the window's.
const double maxComicWidth = 1600;

/// The step of the slider.
const double comicWidthStep = 20;

/// Which of the three a width is.
enum ComicWidthKind {
  /// The column the comics are read in unless told otherwise: the notes' in
  /// a library, a fresh library's outside any.
  automatic,

  /// A width the reader set.
  custom,

  /// The whole window.
  window,
}

/// The width of a comic's column.
@immutable
final class ComicWidth {
  /// A column [pixels] wide, in whole logical pixels, never narrower than
  /// [minComicWidth].
  new custom(double pixels)
    : kind = ComicWidthKind.custom,
      pixels = math.max(minComicWidth, pixels).roundToDouble();

  const new _(this.kind) : pixels = null;

  /// Reads a width: a number of pixels, or the name of one of the others.
  /// Null for what is neither.
  static ComicWidth? tryJson(Object? json) => switch (json) {
    final num pixels when pixels.isFinite && pixels > 0 => ComicWidth.custom(
      pixels.toDouble(),
    ),
    'automatic' => automatic,
    'window' => window,
    _ => null,
  };

  /// The comics' own column.
  static const ComicWidth automatic = ComicWidth._(ComicWidthKind.automatic);

  /// The whole window.
  static const ComicWidth window = ComicWidth._(ComicWidthKind.window);

  /// Which of the three this is.
  final ComicWidthKind kind;

  /// The width set, or null when none is.
  final double? pixels;

  /// How wide the column is in a window of [viewport], where [automatic] is
  /// the width of the comics' own column, null for none: the window is filled
  /// when it is narrower.
  double within(double viewport, {required double? automatic}) {
    final width = switch (kind) {
      ComicWidthKind.automatic => automatic,
      ComicWidthKind.custom => pixels,
      ComicWidthKind.window => null,
    };
    return width == null ? viewport : math.min(viewport, width);
  }

  /// What [tryJson] reads back.
  Object toJson() => pixels?.round() ?? kind.name;

  @override
  bool operator ==(Object other) =>
      other is ComicWidth && other.kind == kind && other.pixels == pixels;

  @override
  int get hashCode => Object.hash(kind, pixels);

  @override
  String toString() => 'ComicWidth(${toJson()})';
}

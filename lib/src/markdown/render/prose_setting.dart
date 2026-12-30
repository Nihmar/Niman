/// How the prose of a surface is spaced and set, where it is not as the notes
/// are: a book, as its reader asked.
///
/// A [ThemeExtension] of the surface's own theme, read by `markdownThemeOf`:
/// a theme without one draws the notes as they always were.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:niman/src/markdown/hyphenation/hyphenator.dart';

/// The setting of a surface's prose.
@immutable
final class ProseSetting extends ThemeExtension<ProseSetting> {
  /// A setting; the notes' own by default.
  const new({
    this.lineHeight = 1.5,
    this.blankLines = 1,
    this.letterSpacing = 0,
    this.wordSpacing = 0,
    this.justify = false,
    this.weight = 400,
    this.indent = 0,
    this.hyphenator,
  });

  /// The height of a line of prose, as a multiple of its size.
  final double lineHeight;

  /// How tall the blank line between two blocks is, in lines.
  final double blankLines;

  /// What is added between two letters, as a share of the text's size.
  final double letterSpacing;

  /// What is added between two words, as a share of the text's size.
  final double wordSpacing;

  /// Whether a paragraph's lines end together.
  final bool justify;

  /// How far in a paragraph's first line starts, in sizes of its text.
  final double indent;

  /// What divides the words at the end of a line; null leaves them whole.
  final Hyphenator? hyphenator;

  /// How heavy the text is.
  final int weight;

  /// How heavy what is [own] in a regular text is in this one: as much
  /// heavier as the text itself is, so that a bold word still stands out.
  FontWeight heavier(FontWeight own) =>
      weight <= 400 ? own : FontWeight(math.min(900, own.value + weight - 400));

  /// [style], whose text is read at [scaler], with the room between its
  /// letters and words: a style counts it in pixels, and a scaler leaves it
  /// as it is.
  TextStyle spaced(TextStyle style, TextScaler scaler) {
    if (letterSpacing == 0 && wordSpacing == 0) return style;
    final size = scaler.scale(style.fontSize!);
    return style.copyWith(
      letterSpacing: (style.letterSpacing ?? 0) + size * letterSpacing,
      wordSpacing: (style.wordSpacing ?? 0) + size * wordSpacing,
    );
  }

  @override
  ProseSetting copyWith() => this;

  /// One setting or the other: a text half way between two is neither's.
  @override
  ProseSetting lerp(ThemeExtension<ProseSetting>? other, double t) =>
      t < 0.5 || other is! ProseSetting ? this : other;

  @override
  bool operator ==(Object other) =>
      other is ProseSetting &&
      other.lineHeight == lineHeight &&
      other.blankLines == blankLines &&
      other.letterSpacing == letterSpacing &&
      other.wordSpacing == wordSpacing &&
      other.justify == justify &&
      other.weight == weight &&
      other.indent == indent &&
      identical(other.hyphenator, hyphenator);

  @override
  int get hashCode => Object.hash(
    lineHeight,
    blankLines,
    letterSpacing,
    wordSpacing,
    justify,
    weight,
    indent,
    hyphenator,
  );
}

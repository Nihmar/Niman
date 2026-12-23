/// The colours the builder offers (#1584): eight ready ones, and one made
/// from any fill.
library;

import 'dart:ui';

/// A fill with the border and the text that go with it, as `#rrggbb`: read
/// the same on a light page and a dark one, here and in another Mermaid.
typedef ColourSet = ({String fill, String stroke, String text});

/// A ready colour.
enum DraftColour {
  /// Grey.
  grey('#f3f4f6', '#4b5563', '#111827'),

  /// Red.
  red('#fee2e2', '#b91c1c', '#7f1d1d'),

  /// Orange.
  orange('#ffedd5', '#c2410c', '#7c2d12'),

  /// Yellow.
  yellow('#fef9c3', '#a16207', '#713f12'),

  /// Green.
  green('#dcfce7', '#15803d', '#14532d'),

  /// Teal.
  teal('#ccfbf1', '#0f766e', '#134e4a'),

  /// Blue.
  blue('#dbeafe', '#1d4ed8', '#1e3a8a'),

  /// Purple.
  purple('#f3e8ff', '#7e22ce', '#581c87');

  new(this.fill, this.stroke, this.text);

  /// What a box is filled with.
  final String fill;

  /// What it is outlined with.
  final String stroke;

  /// What its text is written in.
  final String text;

  /// The three together.
  ColourSet get set => (fill: fill, stroke: stroke, text: text);

  /// The fill as a colour.
  Color get color =>
      Color(0xFF000000 | int.parse(fill.substring(1), radix: 16));
}

/// The set round a [fill] of the person's own: a darker shade of it for the
/// border, and black or white, whichever is read better on it, for the text.
ColourSet colourSetOf(Color fill) => (
  fill: _hex(fill),
  stroke: _hex(Color.lerp(fill, const Color(0xFF000000), 0.4)!),
  text: fill.computeLuminance() > 0.179 ? '#000000' : '#ffffff',
);

/// [color] as a sequence diagram writes it: `rgb(219, 234, 254)`, since a
/// `#` starts a comment there.
String rgbText(Color color) {
  final value = color.toARGB32();
  return 'rgb(${value >> 16 & 0xFF}, ${value >> 8 & 0xFF}, ${value & 0xFF})';
}

String _hex(Color color) =>
    '#${(color.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';

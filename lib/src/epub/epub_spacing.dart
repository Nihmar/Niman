/// How a book's text is spaced and set, beside its font and size: the room
/// around it and between its lines, paragraphs, words and letters.
///
/// Each value is a measure on a slider's grid ([EpubMeasure]) or a yes or no
/// ([EpubToggle]). Only what is not the default is kept, so a fresh library's
/// books are the ones the app always drew.
library;

import 'package:flutter/foundation.dart';
import 'package:niman/src/core/settings/library_config.dart';
import 'package:niman/src/epub/epub_hyphens.dart';

/// A measure of the text, in steps between two ends.
enum EpubMeasure {
  /// How heavy the text is, 400 being regular; only a face that has the
  /// weights shows it.
  weight('epubWeight', min: 300, max: 700, step: 50, standard: 400),

  /// Between the letters, as a share of the text's size.
  letters('epubLetterSpacing', min: 0, max: 0.1, step: 0.01, standard: 0),

  /// Between the words, as a share of the text's size.
  words('epubWordSpacing', min: 0, max: 0.5, step: 0.05, standard: 0),

  /// The height of a line, as a multiple of the text's size.
  lines('epubLineSpacing', min: 1.2, max: 2.2, step: 0.1, standard: 1.5),

  /// Between two paragraphs, in lines.
  paragraphs('epubParagraphSpacing', min: 0, max: 2, step: 0.25, standard: 1),

  /// Before the first line of a paragraph, in sizes of its text.
  indent('epubIndent', min: 0, max: 3, step: 0.5, standard: 0),

  /// At the sides of the text, in logical pixels.
  margin('epubMargin', min: 16, max: 96, step: 8, standard: 16),

  /// The widest the text gets, in logical pixels; by itself, as wide as the
  /// notes.
  column(
    'epubColumnWidth',
    min: minNoteColumnWidth,
    max: maxNoteColumnWidth,
    step: 35,
    standard: null,
  );

  new(
    this.key, {
    required this.min,
    required this.max,
    required this.step,
    required this.standard,
  });

  /// The settings key.
  final String key;

  /// The least it is set to.
  final double min;

  /// The most it is set to.
  final double max;

  /// What a slider moves it by.
  final double step;

  /// What it is until it is set; null for what the notes have.
  final double? standard;

  /// How many steps there are from [min] to [max].
  int get divisions => ((max - min) / step).round();

  /// [raw] on the grid, the nearest end when it is out of it, or null when it
  /// is no number.
  double? normalize(Object? raw) {
    if (raw is! num || !raw.toDouble().isFinite) return null;
    final steps = ((raw.clamp(min, max) - min) / step).round();
    // The grid's own number, not the sum of its roundings: 1.7, never
    // 1.7000000000000002.
    return double.parse((min + steps * step).toStringAsFixed(2));
  }
}

/// A yes or no about the text.
enum EpubToggle {
  /// Whether the paragraphs end together on the right.
  justify('epubJustify', standard: false),

  /// Whether a word may be divided at the end of a line, where its language
  /// has the rules for it ([EpubHyphens]).
  hyphenate('epubHyphenate', standard: false),

  /// The book is turned a page at a time rather than scrolled.
  pages('epubPages', standard: false),

  /// Two pages turned are shown side by side, where there is room for them.
  twoPages('epubTwoPages', standard: true);

  new(this.key, {required this.standard});

  /// The settings key.
  final String key;

  /// What it is until it is set.
  final bool standard;
}

/// How a book's text is spaced and set.
@immutable
final class EpubSpacing {
  /// The spacing the app draws a book in unless told otherwise.
  const new() : _measures = const {}, _toggles = const {};

  const new _(this._measures, this._toggles);

  /// Reads the keys out of the library's settings: a value missing or of the
  /// wrong type reads as the default, a measure out of range as the nearest
  /// end of it.
  factory fromJson(Map<String, Object?> json) {
    var spacing = const EpubSpacing();
    for (final measure in EpubMeasure.values) {
      spacing = spacing.withMeasure(
        measure,
        measure.normalize(json[measure.key]),
      );
    }
    for (final toggle in EpubToggle.values) {
      final on = json[toggle.key];
      if (on is bool) spacing = spacing.withToggle(toggle, on: on);
    }
    return spacing;
  }

  /// Every key, for the settings' known and device key lists.
  /// Written out, since those lists are constants.
  static const Set<String> keys = {
    'epubWeight',
    'epubLetterSpacing',
    'epubWordSpacing',
    'epubLineSpacing',
    'epubParagraphSpacing',
    'epubIndent',
    'epubMargin',
    'epubColumnWidth',
    'epubJustify',
    'epubHyphenate',
    'epubPages',
    'epubTwoPages',
  };

  /// What is not the default.
  final Map<EpubMeasure, double> _measures;
  final Map<EpubToggle, bool> _toggles;

  /// What [measure] is; null only for the one that has no default of its own
  /// ([EpubMeasure.column]).
  double? operator [](EpubMeasure measure) =>
      _measures[measure] ?? measure.standard;

  /// What [measure], one with a default of its own, is.
  double of(EpubMeasure measure) => this[measure]!;

  /// Whether [toggle] is on.
  bool isOn(EpubToggle toggle) => _toggles[toggle] ?? toggle.standard;

  /// A copy with [measure] set to [value], or, for null, to its default.
  EpubSpacing withMeasure(EpubMeasure measure, double? value) {
    final set = measure.normalize(value);
    return EpubSpacing._({
      for (final entry in _measures.entries)
        if (entry.key != measure) entry.key: entry.value,
      if (set != null && set != measure.standard) measure: set,
    }, _toggles);
  }

  /// A copy with [toggle] [on] or off.
  EpubSpacing withToggle(EpubToggle toggle, {required bool on}) =>
      EpubSpacing._(_measures, {
        for (final entry in _toggles.entries)
          if (entry.key != toggle) entry.key: entry.value,
        if (on != toggle.standard) toggle: on,
      });

  /// The keys as the settings hold them; the defaults are left out.
  Map<String, Object?> toJson() => {
    for (final measure in EpubMeasure.values) measure.key: ?_measures[measure],
    for (final toggle in EpubToggle.values) toggle.key: ?_toggles[toggle],
  };

  /// Every value by its key, the standard ones too.
  Map<String, Object?> get values => {
    for (final measure in EpubMeasure.values) measure.key: this[measure],
    for (final toggle in EpubToggle.values) toggle.key: isOn(toggle),
  };

  @override
  bool operator ==(Object other) =>
      other is EpubSpacing &&
      mapEquals(other._measures, _measures) &&
      mapEquals(other._toggles, _toggles);

  @override
  int get hashCode => Object.hash(
    Object.hashAllUnordered(
      _measures.entries.map((entry) => Object.hash(entry.key, entry.value)),
    ),
    Object.hashAllUnordered(
      _toggles.entries.map((entry) => Object.hash(entry.key, entry.value)),
    ),
  );
}

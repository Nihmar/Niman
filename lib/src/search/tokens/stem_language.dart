/// The languages a word can be stemmed in, and the tags that name them.
library;

import 'package:niman/src/search/tokens/snowball_english.dart';
import 'package:niman/src/search/tokens/snowball_french.dart';
import 'package:niman/src/search/tokens/snowball_german.dart';
import 'package:niman/src/search/tokens/snowball_italian.dart';
import 'package:niman/src/search/tokens/snowball_portuguese.dart';
import 'package:niman/src/search/tokens/snowball_spanish.dart';
import 'package:niman/src/search/tokens/word_stemmer.dart';

/// A language with a Snowball stemmer.
enum StemLanguage {
  /// Italian (`it`).
  italian('it'),

  /// English (`en`), the Porter2 algorithm.
  english('en'),

  /// French (`fr`).
  french('fr'),

  /// German (`de`).
  german('de'),

  /// Spanish (`es`).
  spanish('es'),

  /// Portuguese (`pt`).
  portuguese('pt');

  new(this.code);

  /// The language's two-letter code, the first part of its tag.
  final String code;

  /// A new stemmer for the language. A stemmer holds the word it works on,
  /// so each isolate, and each caller, keeps its own.
  WordStemmer createStemmer() => switch (this) {
    StemLanguage.italian => SnowballItalian(),
    StemLanguage.english => SnowballEnglish(),
    StemLanguage.french => SnowballFrench(),
    StemLanguage.german => SnowballGerman(),
    StemLanguage.spanish => SnowballSpanish(),
    StemLanguage.portuguese => SnowballPortuguese(),
  };

  /// The language a tag names — `it`, `en-GB`, `pt_BR`, a dictionary's
  /// `it_IT` — or null when it has no stemmer.
  static StemLanguage? fromTag(String tag) {
    final primary = tag.trim().split(RegExp('[-_]')).first.toLowerCase();
    for (final language in values) {
      if (language.code == primary) return language;
    }
    return null;
  }
}

/// The stem columns of the phase-2 index, in the shapes the design weighs
/// (docs/design/search/index-v2.md); shared by the size benchmark and the
/// ranking test.
library;

import 'package:niman/src/search/index_fold.dart';
import 'package:niman/src/search/tokens/stemmed_tokens.dart';
import 'package:niman/src/search/tokens/unicode61_tokens.dart';
import 'package:niman/src/search/tokens/word_stemmer.dart';

/// The stems of [text] that differ from the word they stem, space-separated:
/// a word that is its own stem is left to the exact column, which the query
/// asks for the stem as well.
String differingStems(String text, WordStemmer stemmer) {
  final out = <String>[];
  forEachRawToken(text, (raw) {
    final word = foldForIndex(raw.toLowerCase());
    final stem = stemTerm(raw, stemmer);
    if (stem != word) out.add(stem);
  });
  return out.join(' ');
}

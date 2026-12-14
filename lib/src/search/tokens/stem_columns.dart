/// The text of the stem columns of a note (#1508): what `stems_fts` is fed.
library;

import 'package:niman/src/search/index_fold.dart';
import 'package:niman/src/search/tokens/cjk_bigrams.dart';
import 'package:niman/src/search/tokens/index_bounds.dart';
import 'package:niman/src/search/tokens/stemmed_tokens.dart';
import 'package:niman/src/search/tokens/unicode61_tokens.dart';
import 'package:niman/src/search/tokens/word_stemmer.dart';

/// The stems of [text] that differ from the word they stem, space-separated,
/// stemmed in each of [stemmers].
///
/// A word that is its own stem is left to the exact columns, which the query
/// asks for the stem as well. A stem two languages share is written once for
/// the word, so a library of two languages does not double its term
/// frequencies. Numbers, words with CJK characters (their words are the
/// bigrams of the exact columns) and tokens too long to be words have no stem.
String differingStemText(String text, List<WordStemmer> stemmers) {
  if (stemmers.isEmpty) return '';
  final out = StringBuffer();
  var first = true;
  // The stems already written for the token on hand: one stem per language
  // at most.
  final written = <String>[];
  forEachRawToken(text, (raw) {
    if (raw.length > maxStemmedTokenLength || hasCjk(raw)) return;
    final word = foldForIndex(raw.toLowerCase());
    written.clear();
    for (final stemmer in stemmers) {
      final stem = stemTerm(raw, stemmer);
      if (stem == word || written.contains(stem)) continue;
      written.add(stem);
      if (!first) out.write(' ');
      first = false;
      out.write(stem);
    }
  });
  return out.toString();
}

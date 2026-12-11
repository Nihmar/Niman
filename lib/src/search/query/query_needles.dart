/// What a typed search looks for in a note, as the passage finder reads it
/// (#1505).
library;

import 'package:niman/src/search/passage_needle.dart';
import 'package:niman/src/search/query/search_query.dart';

/// The needles of [query]'s words: every word and phrase of every
/// alternative, the word still being typed as a prefix, a phrase as a phrase.
/// What the query leaves out and its filters are not looked for, and a
/// query without words has no needles.
List<PassageNeedle> passageNeedlesOf(SearchQuery query) {
  final needles = <PassageNeedle>[];
  final seen = <String>{};
  for (final branch in query.branches) {
    for (final word in branch) {
      final mode = word.prefix && !word.phrase
          ? PassageMode.prefix
          : PassageMode.word;
      if (seen.add('${mode.index}:${word.text}')) {
        needles.add(PassageNeedle(word.text, mode: mode));
      }
    }
  }
  return needles;
}

/// The needle of a Contains search for [piece]: the text, inside words too.
List<PassageNeedle> containsNeedlesOf(String piece) => piece.trim().isEmpty
    ? const []
    : [PassageNeedle(piece, mode: PassageMode.contains)];

/// The pieces a word search that found nothing is looked for inside words
/// by (#1504): each positive word of its one run of words, as typed.
List<String> insideWordsOf(SearchQuery query) {
  if (query.branches.length != 1) return const [];
  final seen = <String>{};
  return [
    for (final word in query.branches.single)
      if (word.text.trim().isNotEmpty && seen.add(word.text)) word.text,
  ];
}

/// The needles of that retry: each of those words, inside words too.
List<PassageNeedle> insideWordsNeedlesOf(SearchQuery query) => [
  for (final word in insideWordsOf(query))
    PassageNeedle(word, mode: PassageMode.contains),
];

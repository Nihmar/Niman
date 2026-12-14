/// What a typed search looks for in a note, as the passage finder reads it
/// (#1505).
library;

import 'package:niman/src/search/passage_needle.dart';
import 'package:niman/src/search/query/search_query.dart';
import 'package:niman/src/search/search_excerpt.dart' show wordTermsOf;
import 'package:niman/src/search/tokens/cjk_bigrams.dart';

/// The parts of [word] the index is asked apart (`wordMatch`): its CJK runs and
/// what stands between them, wherever each is in a note (#1509). One part, the
/// word, when it has no CJK character or is a phrase.
List<String> queryPartsOf(QueryWord word) {
  if (word.phrase || !hasCjk(word.text)) return [word.text];
  return [
    for (final piece in cjkQueryRuns(word.text))
      if (switch (piece) {
            CjkRun(:final text) => text,
            PlainPiece(:final text) => text,
          }
          case final text when wordTermsOf(text).isNotEmpty)
        text,
  ];
}

/// The needles of [query]'s words: every word and phrase of every
/// alternative, the word still being typed as a prefix, a phrase as a phrase.
/// What the query leaves out and its filters are not looked for, and a
/// query without words has no needles.
List<PassageNeedle> passageNeedlesOf(SearchQuery query) {
  final needles = <PassageNeedle>[];
  final seen = <String>{};
  for (final branch in query.branches) {
    for (final word in branch) {
      final parts = queryPartsOf(word);
      for (final (i, part) in parts.indexed) {
        // Of a word in parts the last one is the one still growing.
        final mode = word.prefix && !word.phrase && i == parts.length - 1
            ? PassageMode.prefix
            : PassageMode.word;
        if (seen.add('${mode.index}:$part')) {
          needles.add(PassageNeedle(part, mode: mode));
        }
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

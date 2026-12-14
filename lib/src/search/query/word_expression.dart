/// A typed word as a piece of a full-text expression.
library;

import 'package:niman/src/search/tokens/cjk_bigrams.dart';
import 'package:niman/src/search/tokens/unicode61_tokens.dart';

/// [text] as a quoted full-text phrase, the quotes in it doubled, so that no
/// character of it is syntax; with [prefix] the words it starts too.
String wordExpression(String text, {bool prefix = false}) =>
    '"${text.replaceAll('"', '""')}"${prefix ? '*' : ''}';

/// [text], a word or a quoted phrase of a query, as the index holds it.
///
/// A text with no CJK character is [wordExpression] of it: the word as it is,
/// the last one a prefix when [prefix] is set. The index holds a run of CJK
/// characters as overlapping bigrams (`cjk_bigrams.dart`), so a run is asked
/// as its bigrams: one character is a prefix over the bigrams that start with
/// it, two are one bigram, more are a phrase of them, wherever in a sentence
/// the characters stand. A word that has Latin letters beside a run
/// (`iPhone手机`) asks both, each its way, and the notes that have both.
/// A [phrase] is one phrase of the index's tokens, so that its words stay next
/// to each other: a run followed by more is asked with its last character as
/// the index writes it after it ([phraseMatch]).
String wordMatch(String text, {bool prefix = false, bool phrase = false}) {
  if (!hasCjk(text)) return wordExpression(text, prefix: prefix && !phrase);
  if (phrase) return phraseMatch(text);
  final pieces = cjkQueryRuns(text);
  final parts = <String>[];
  for (var i = 0; i < pieces.length; i++) {
    switch (pieces[i]) {
      case CjkRun(:final match):
        parts.add(match);
      case PlainPiece(:final text):
        // Punctuation beside a run is no word of the index.
        if (tokensOf(text).isEmpty) continue;
        parts.add(
          wordExpression(text, prefix: prefix && i == pieces.length - 1),
        );
    }
  }
  return parts.join(' ');
}

/// [text] as one quoted phrase of the index's tokens, its CJK runs cut as the
/// index cuts them.
///
/// A run is its bigrams and, when something follows it in the phrase, its last
/// character, which the index writes after it (`cjkIndexText`): without it the
/// words beside the run would not be next to it. The run that ends the phrase
/// is its bigrams alone, so that it is found wherever it stands in a sentence,
/// and a single character there is a prefix over the bigrams that start with
/// it.
String phraseMatch(String text) {
  final pieces = cjkQueryRuns(text);
  final tokens = <String>[];
  var prefix = false;
  for (var i = 0; i < pieces.length; i++) {
    final last = i == pieces.length - 1;
    switch (pieces[i]) {
      case PlainPiece(:final text):
        if (text.trim().isNotEmpty) tokens.add(text.trim());
      case CjkRun(:final characters):
        if (characters.length == 1) {
          if (last) {
            prefix = true;
          }
          tokens.add(characters.single);
        } else {
          tokens.addAll(cjkBigrams(characters));
          if (!last) tokens.add(characters.last);
        }
    }
  }
  return wordExpression(tokens.join(' '), prefix: prefix);
}

/// What a search looks for in a note, as the passage finder reads it: a
/// small value that does not depend on how the query was typed.
library;

import 'package:niman/src/search/search_excerpt.dart';

/// How a needle's text is looked for.
enum PassageMode {
  /// Whole words: `art` is not found in `part`, nor in `arts`.
  word,

  /// The needle's last word may go on: `art` starts `arts` and `artist`
  /// too, and the whole word is what is marked.
  prefix,

  /// The text anywhere, inside words too.
  contains,
}

/// One thing to find in a note: a word, a phrase, or a piece of text.
///
/// Under [PassageMode.word] and [PassageMode.prefix] the text is read as the
/// index reads it — words are runs of letters and digits, case and accents
/// do not matter — and a phrase of several words is found where they follow
/// one another with only what is not a letter or a digit between them
/// (`new york` is found in `New-York`). Under [PassageMode.contains] the
/// text is looked for inside words too, letters folded; where it has a space
/// anything but a letter or a digit may stand, as the index finds it
/// (`lo wor` is found in `hello,` and `world` on the next line).
final class PassageNeedle {
  /// Creates the needle for [text]; with [stems], the terms the stems of its
  /// word are (`QueryStems`), it is found in another form of the word too.
  const new(this.text, {this.mode = PassageMode.word, this.stems = const {}});

  /// What to look for.
  final String text;

  /// The stems that make a word of the note another form of [text] (#1508):
  /// the index's terms, folded. None for a phrase, a piece of text and a word
  /// that has no stem.
  final Set<String> stems;

  /// How it is looked for.
  final PassageMode mode;
}

/// The needles of a word search typed as [userText], each word a prefix, as
/// the word excerpt used to read them.
List<PassageNeedle> prefixNeedlesOf(String userText) => [
  for (final term in wordTermsOf(userText))
    PassageNeedle(term, mode: PassageMode.prefix),
];

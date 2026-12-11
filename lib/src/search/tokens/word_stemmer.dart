/// A stemmer: a word in, the stem of the word out.
library;

/// Reduces a word to its stem.
///
/// The word is lower case and keeps its accents — Snowball's rules are
/// written for words as they are spelled — and the stem is not folded; the
/// caller folds it as the index does (see `stemmed_tokens.dart`).
abstract interface class WordStemmer {
  /// The stem of [word].
  String stem(String word);
}

/// What the vocabulary says about a Contains piece (#1504): an FTS5
/// sub-expression that finds the notes holding it, or the reason the notes
/// have to be read instead.
library;

/// Why a piece is not answered from the vocabulary.
enum ContainsFallbackReason {
  /// Nothing to look for: no letters or digits once folded.
  empty,

  /// A character the index does not keep (`C++`, `a.b`, a tab, an
  /// underscore): no term holds it.
  punctuation,

  /// A space at either end, or two together: the index cannot say how many
  /// characters lie between two words, so it cannot say what was typed.
  spacing,

  /// More words than a phrase of terms is built for.
  tooManyWords,

  /// A last word of one letter: `lo w` would read the list of every term
  /// that starts with it. It is a keystroke on the way to a longer piece.
  shortPrefix,

  /// More terms hold the piece than a sub-expression is built from (`e`).
  tooManyTerms,

  /// A piece with CJK characters and something else beside them: the index
  /// holds the characters as bigrams, so no term holds the piece, and the
  /// notes are read (#1509). A piece of CJK characters alone is answered by
  /// the bigrams.
  cjk,

  /// The vocabulary could not be read: the index has no word table, or the
  /// question failed.
  unavailable,

  /// The lookup was cancelled before it had an answer: the typist went on
  /// to another piece. Not a reason to read the notes; the piece is no
  /// longer wanted.
  cancelled,
}

/// The answer to a Contains piece.
sealed class ContainsPlan {
  const new();
}

/// A piece the vocabulary answers: [expression] finds its notes.
final class ContainsExpansion extends ContainsPlan {
  /// An expansion into [expression], made of [termCount] terms.
  const new({
    required this.expression,
    required this.termCount,
    required this.exact,
  });

  /// No term holds the piece: no note does.
  const new none() : this(expression: null, termCount: 0, exact: true);

  /// An FTS5 `MATCH` sub-expression, every term quoted, ready to be joined
  /// to the rest of a query with `AND`; null when no note holds the piece.
  final String? expression;

  /// How many terms the piece stands for.
  final int termCount;

  /// Whether the notes found are those the disk scan finds (up to how the
  /// two fold letters, see `docs/design/search/vocabulary.md`). False for a
  /// piece across words: the index finds the words wherever they stand next
  /// to each other, whatever stands between them — a comma, a line break —
  /// the scan only where one space does.
  final bool exact;

  /// Whether no note can hold the piece.
  bool get isEmpty => expression == null;
}

/// A piece the vocabulary does not answer: read the notes.
final class ContainsFallback extends ContainsPlan {
  /// A fallback for [reason].
  const new(this.reason);

  /// Why.
  final ContainsFallbackReason reason;
}

/// Whether a mark's characters are the passage it quotes (#1536).
///
/// The characters are believed unless the quote contradicts them. A quote is
/// what the reader's selection said, but it is a line of the user's note: a
/// callout's title above it, a comment line under it, emphasis marks, a
/// `[…]` where words were left out, a note of their own after it are all
/// ordinary, and none of them moves the passage. So the two are compared by
/// their words — case, punctuation, emphasis and white space ignored — and
/// the passage stands when:
///
/// - the words are the same;
/// - two or more words of the passage are in the quote one after the other
///   (a title, a comment or a remark around it);
/// - one word of the passage is in a quote of at most [oneWordQuoteLimit]
///   words: a single word is little to go by, so a quote that long is not
///   taken for it;
/// - the quote, two words at least, is the passage with words left out;
/// - three words at least are in both and they are three fifths of the
///   longer of the two (a word the user changed in their quote).
///
/// What contradicts is a passage that none of those holds for: words that are
/// somewhere else of the chapter now.
library;

/// The longest quote, in words, that a passage of one word is believed to be.
const int oneWordQuoteLimit = 8;

/// The words of [text]: its runs of letters and digits, in lower case.
List<String> quoteWords(String text) => [
  for (final m in _word.allMatches(text)) m[0]!.toLowerCase(),
];

final RegExp _word = RegExp(r'[\p{L}\p{N}]+', unicode: true);

/// Whether [passage], the text at a mark's characters, is what [quote] says.
/// A mark with no quote has nothing to contradict it.
bool quoteBelieves(String passage, String quote) {
  final q = quoteWords(quote);
  if (q.isEmpty) return true;
  final p = quoteWords(passage);
  if (p.isEmpty) return false;
  if (_same(p, q)) return true;
  if (p.length >= 2 && _contiguous(q, p)) return true;
  if (p.length == 1) return q.length <= oneWordQuoteLimit && q.contains(p[0]);
  if (q.length >= 2 && _subsequence(q, p)) return true;
  final common = _common(p, q);
  final longer = p.length > q.length ? p.length : q.length;
  return common >= 3 && common * 5 >= longer * 3;
}

/// Whether [passage] shares something with [quote] that is more than a word
/// every text has: a word of four letters, or any word when the quote has
/// none longer.
bool quoteAlike(String passage, String quote) {
  final p = quoteWords(passage).toSet();
  final q = quoteWords(quote);
  final shared = [
    for (final word in q)
      if (p.contains(word)) word,
  ];
  if (shared.isEmpty) return false;
  return shared.any((w) => w.length >= 4) || q.every((w) => w.length < 4);
}

/// How much of the longer of [passage] and [quote] they have in common, 0 to
/// 1: what tells which of two texts a quote was made of.
double quoteScore(String passage, String quote) {
  final p = quoteWords(passage);
  final q = quoteWords(quote);
  final longer = p.length > q.length ? p.length : q.length;
  return longer == 0 ? 0 : _common(p, q) / longer;
}

bool _same(List<String> a, List<String> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

/// Whether [inner] is in [outer], one word after the other.
bool _contiguous(List<String> outer, List<String> inner) {
  for (var at = 0; at + inner.length <= outer.length; at++) {
    var all = true;
    for (var i = 0; i < inner.length && all; i++) {
      all = outer[at + i] == inner[i];
    }
    if (all) return true;
  }
  return false;
}

/// Whether the words of [part] are in [whole] in order, with others between.
bool _subsequence(List<String> part, List<String> whole) {
  var at = 0;
  for (final word in whole) {
    if (at < part.length && part[at] == word) at++;
  }
  return at == part.length;
}

/// How many words [a] and [b] have in common, each word as often as both do.
int _common(List<String> a, List<String> b) {
  final seen = <String, int>{};
  for (final word in a) {
    seen[word] = (seen[word] ?? 0) + 1;
  }
  var common = 0;
  for (final word in b) {
    final left = seen[word] ?? 0;
    if (left > 0) {
      seen[word] = left - 1;
      common++;
    }
  }
  return common;
}

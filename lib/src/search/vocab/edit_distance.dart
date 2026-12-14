/// The edit distance between two words: the fewest insertions, deletions,
/// substitutions and swaps of two neighbouring letters that turn one into
/// the other (the "optimal string alignment" form of Damerau–Levenshtein:
/// a letter that was swapped is not edited again). `recieve` is one swap
/// from `receive`.
///
/// Built for a walk over many candidates against one word: it gives up as
/// soon as the distance is known to pass a bound, and its rows are kept
/// between calls.
library;

import 'dart:typed_data';

/// Measures the distance between one word and many candidates.
final class EditDistance {
  /// A measure from `word`, compared by code points.
  new(String word)
    : _word = Int32List.fromList(word.runes.toList()),
      _before = Int32List(word.runes.length + 1),
      _row = Int32List(word.runes.length + 1),
      _next = Int32List(word.runes.length + 1);

  final Int32List _word;

  // The two rows before the one being filled, and that one.
  Int32List _before;
  Int32List _row;
  Int32List _next;

  /// How many code points the word has.
  int get length => _word.length;

  /// The distance from the word to [other], or `max + 1` when it is more
  /// than [max].
  int to(String other, int max) {
    final b = other.runes.toList(growable: false);
    final n = _word.length;
    final m = b.length;
    if ((n - m).abs() > max) return max + 1;
    if (n == 0) return m;
    if (m == 0) return n;
    for (var i = 0; i <= n; i++) {
      _row[i] = i;
    }
    var previousLetter = -1;
    for (var j = 1; j <= m; j++) {
      final letter = b[j - 1];
      _next[0] = j;
      var smallest = j;
      for (var i = 1; i <= n; i++) {
        final cost = _word[i - 1] == letter ? 0 : 1;
        var d = _row[i - 1] + cost;
        final deletion = _row[i] + 1;
        if (deletion < d) d = deletion;
        final insertion = _next[i - 1] + 1;
        if (insertion < d) d = insertion;
        if (j > 1 &&
            i > 1 &&
            _word[i - 1] == previousLetter &&
            _word[i - 2] == letter) {
          final swap = _before[i - 2] + 1;
          if (swap < d) d = swap;
        }
        _next[i] = d;
        if (d < smallest) smallest = d;
      }
      // Every distance further on is at least this row's smallest.
      if (smallest > max) return max + 1;
      final spent = _before;
      _before = _row;
      _row = _next;
      _next = spent;
      previousLetter = letter;
    }
    final d = _row[n];
    return d > max ? max + 1 : d;
  }
}

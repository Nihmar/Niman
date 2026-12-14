/// Finding every occurrence of a search's needles in a piece of folded text.
library;

import 'package:niman/src/search/passage_needle.dart';
import 'package:niman/src/search/search_excerpt.dart';

/// One occurrence of a needle: where it is in the folded text, and which
/// needle it is (its place among [PassageMatcher]'s).
typedef PassageHit = ({int start, int end, int needle});

/// What [PassageMatcher.hitsIn] found.
typedef PassageHits = ({List<PassageHit> hits, bool cut});

/// A letter or a digit, as the index's tokenizer sees one.
const String _wordChar = r'[\p{L}\p{N}]';

/// What may stand between two words that follow one another.
const String _gap = r'[^\p{L}\p{N}]+';

final RegExp _spaces = RegExp(r'\s+');

/// The needles of a search, ready to be run over folded text
/// ([foldForSearch]): the same folding as [containsFinder] uses.
final class PassageMatcher {
  /// Reads [needles]; one with nothing to look for is left out.
  factory(List<PassageNeedle> needles) {
    final patterns = <RegExp>[];
    for (final needle in needles) {
      final pattern = _patternOf(needle);
      if (pattern != null) patterns.add(pattern);
    }
    return PassageMatcher._(patterns);
  }

  new _(this._patterns);

  final List<RegExp> _patterns;

  /// How many needles there are to find.
  int get needleCount => _patterns.length;

  /// Whether there is nothing to find.
  bool get isEmpty => _patterns.isEmpty;

  /// Every occurrence in [folded], by where it starts. At most [limit] of
  /// each needle are kept, and `cut` says one went past.
  PassageHits hitsIn(String folded, {int limit = 50000}) {
    final hits = <PassageHit>[];
    var cut = false;
    for (var needle = 0; needle < _patterns.length; needle++) {
      var kept = 0;
      for (final match in _patterns[needle].allMatches(folded)) {
        if (kept == limit) {
          cut = true;
          break;
        }
        kept++;
        hits.add((start: match.start, end: match.end, needle: needle));
      }
    }
    if (_patterns.length > 1) {
      hits.sort((a, b) {
        final byStart = a.start.compareTo(b.start);
        return byStart != 0 ? byStart : b.end.compareTo(a.end);
      });
    }
    return (hits: hits, cut: cut);
  }
}

RegExp? _patternOf(PassageNeedle needle) {
  if (needle.mode == PassageMode.contains) {
    final parts = [
      for (final part in foldForSearch(needle.text).split(_spaces))
        if (part.isNotEmpty) RegExp.escape(part),
    ];
    return parts.isEmpty ? null : RegExp(parts.join(_gap), unicode: true);
  }
  final words = [
    for (final word in wordTermsOf(needle.text))
      if (foldForSearch(word) case final folded when folded.isNotEmpty)
        RegExp.escape(folded),
  ];
  if (words.isEmpty) return null;
  // Whole words, joined by what is not a letter or a digit; the last one
  // goes on to the end of its word when it is a prefix.
  final last = needle.mode == PassageMode.prefix
      ? '$_wordChar*'
      : '(?!$_wordChar)';
  return RegExp('(?<!$_wordChar)${words.join(_gap)}$last', unicode: true);
}

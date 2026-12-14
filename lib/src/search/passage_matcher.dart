/// Finding every occurrence of a search's needles in a piece of folded text.
library;

import 'package:niman/src/search/index_fold.dart';
import 'package:niman/src/search/passage_needle.dart';
import 'package:niman/src/search/search_excerpt.dart';
import 'package:niman/src/search/tokens/cjk_bigrams.dart';
import 'package:niman/src/search/tokens/index_bounds.dart';
import 'package:niman/src/search/tokens/stemmed_tokens.dart';
import 'package:niman/src/search/tokens/unicode61_tokens.dart';
import 'package:niman/src/search/tokens/word_stemmer.dart';

/// One occurrence of a needle: where it is in the folded text, and which
/// needle it is (its place among [PassageMatcher]'s).
typedef PassageHit = ({int start, int end, int needle});

/// What [PassageMatcher.hitsIn] found: the occurrences, whether more were left
/// out, and the words of the text — as written — that matched as another form
/// of a needle's word (#1508), each once, at most [formsKept] of them.
typedef PassageHits = ({List<PassageHit> hits, bool cut, List<String> forms});

/// How many forms of the words a note is reported with at most.
const int formsKept = 8;

/// A letter or a digit, as the index's tokenizer sees one.
const String _wordChar = r'[\p{L}\p{N}]';

/// What may stand between two words that follow one another.
const String _gap = r'[^\p{L}\p{N}]+';

final RegExp _spaces = RegExp(r'\s+');

/// The needles of a search, ready to be run over folded text
/// ([foldForSearch]): the same folding as [containsFinder] uses.
final class PassageMatcher {
  /// Reads [needles]; one with nothing to look for is left out.
  ///
  /// With [stemmers], even none, a word of the note that is one of the stems a
  /// needle names, or whose stem is one, is an occurrence of that needle as
  /// well: another form of its word. Null leaves the forms out.
  factory(List<PassageNeedle> needles, {List<WordStemmer>? stemmers}) {
    final patterns = <RegExp>[];
    final stems = <String, List<int>>{};
    for (final needle in needles) {
      final pattern = _patternOf(needle);
      if (pattern == null) continue;
      if (stemmers != null) {
        for (final stem in needle.stems) {
          (stems[stem] ??= []).add(patterns.length);
        }
      }
      patterns.add(pattern);
    }
    return PassageMatcher._(patterns, stems, stemmers ?? const []);
  }

  new _(this._patterns, this._stems, this._stemmers);

  final List<RegExp> _patterns;

  /// The needles each stem is a form of, by the needle's place.
  final Map<String, List<int>> _stems;

  final List<WordStemmer> _stemmers;

  /// How many needles there are to find.
  int get needleCount => _patterns.length;

  /// Whether there is nothing to find.
  bool get isEmpty => _patterns.isEmpty;

  /// Every occurrence in [folded], by where it starts. At most [limit] of
  /// each needle are kept, and `cut` says one went past. [text] is what
  /// [folded] was made of: the stems are read off the words as written.
  PassageHits hitsIn(String folded, {required String text, int limit = 50000}) {
    final hits = <PassageHit>[];
    final forms = <String>[];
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
    if (_stems.isNotEmpty) cut |= _stemHits(text, limit, hits, forms);
    if (_patterns.length > 1 || _stems.isNotEmpty) {
      hits.sort((a, b) {
        final byStart = a.start.compareTo(b.start);
        return byStart != 0 ? byStart : b.end.compareTo(a.end);
      });
    }
    return (hits: hits, cut: cut, forms: forms);
  }

  /// Adds the words of [text] that are another form of a needle's word to
  /// [hits], and as they are written to [forms]; whether a needle went past
  /// [limit].
  bool _stemHits(
    String text,
    int limit,
    List<PassageHit> hits,
    List<String> forms,
  ) {
    var cut = false;
    final kept = <int, int>{};
    final seen = <String>{};
    forEachRawTokenSpan(text, (start, end) {
      if (end - start > maxStemmedTokenLength) return;
      final word = text.substring(start, end);
      if (hasCjk(word)) return;
      // The index asks the exact columns for a stem as a word too, so a word
      // that is one of the stems is a form, whatever its own stem is.
      var needles = _stems[foldForIndex(word.toLowerCase())];
      for (final stemmer in _stemmers) {
        if (needles != null) break;
        needles = _stems[stemTerm(word, stemmer)];
      }
      if (needles == null) return;
      for (final needle in needles) {
        final count = kept[needle] ?? 0;
        if (count == limit) {
          cut = true;
          continue;
        }
        kept[needle] = count + 1;
        hits.add((start: start, end: end, needle: needle));
      }
      if (forms.length < formsKept && seen.add(word.toLowerCase())) {
        forms.add(word);
      }
    });
    return cut;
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
  final folded = [
    for (final word in wordTermsOf(needle.text))
      if (foldForSearch(word) case final word when word.isNotEmpty) word,
  ];
  if (folded.isEmpty) return null;
  final words = [for (final word in folded) RegExp.escape(word)];
  // Whole words, joined by what is not a letter or a digit; the last one
  // goes on to the end of its word when it is a prefix. A word that starts
  // or ends in a CJK character has no boundary there: a sentence is written
  // without spaces, and the word is found inside it (#1509).
  final last = needle.mode == PassageMode.prefix
      ? '$_wordChar*'
      : '(?!$_wordChar)';
  final first = isCjkRune(folded.first.runes.first);
  final ends = isCjkRune(folded.last.runes.last);
  return RegExp(
    '${first ? '' : '(?<!$_wordChar)'}${words.join(_gap)}${ends ? '' : last}',
    unicode: true,
  );
}

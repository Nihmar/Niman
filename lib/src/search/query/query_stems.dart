/// The forms of the words of a query (#1508): each word is asked of the index
/// as written and as the stems it has in the languages of the library.
library;

import 'package:niman/src/search/index_fold.dart';
import 'package:niman/src/search/query/search_query.dart';
import 'package:niman/src/search/tokens/cjk_bigrams.dart';
import 'package:niman/src/search/tokens/index_bounds.dart';
import 'package:niman/src/search/tokens/stem_language.dart';
import 'package:niman/src/search/tokens/stemmed_tokens.dart';
import 'package:niman/src/search/tokens/unicode61_tokens.dart';
import 'package:niman/src/search/tokens/word_stemmer.dart';

/// The stems a query word has in [languages], the one place that decides
/// which words are stemmed.
final class QueryStems {
  /// Stems in [languages], each stemmer made once.
  new(this.languages)
    : _stemmers = [for (final language in languages) language.createStemmer()];

  /// No stems at all: a query asked of the words as written.
  static final QueryStems none = QueryStems(const []);

  /// The languages the words are stemmed in.
  final List<StemLanguage> languages;

  final List<WordStemmer> _stemmers;

  /// Whether there is any language to stem in.
  bool get isEmpty => _stemmers.isEmpty;

  /// The stems of [word], as terms of the index: folded, each once, in the
  /// order of the languages. Empty for what is not a word of one language: a
  /// quoted phrase, a word that is several tokens (`re-read`), a number, a
  /// word with CJK characters, one that is too long to be a word.
  List<String> of(QueryWord word) => word.phrase ? const [] : ofText(word.text);

  /// The stems of [text] when it is one word, as [of] has them.
  List<String> ofText(String text) {
    if (_stemmers.isEmpty) return const [];
    final tokens = <String>[];
    forEachRawToken(text, tokens.add);
    if (tokens.length != 1) return const [];
    final token = tokens.single;
    if (token.length > maxStemmedTokenLength ||
        hasCjk(token) ||
        _isNumber(token)) {
      return const [];
    }
    final stems = <String>[];
    for (final stemmer in _stemmers) {
      final stem = stemTerm(token, stemmer);
      if (!stems.contains(stem)) stems.add(stem);
    }
    return stems;
  }

  static bool _isNumber(String token) =>
      token.codeUnits.every((unit) => unit >= 0x30 && unit <= 0x39);

  /// The word [word] as the index holds it, folded: what a stem is compared
  /// with to know it is another form.
  static String indexed(String word) {
    final tokens = tokensOf(word);
    return tokens.length == 1 ? tokens.single : foldForIndex(word);
  }
}

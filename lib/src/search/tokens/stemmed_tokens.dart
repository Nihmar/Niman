/// The stems of a text, as the index would hold them (#1508).
///
/// Snowball's rules are written for a lower-case word with its accents
/// (`più`, `città`, `müde`), and the word index folds the accents away
/// (`unicode61 remove_diacritics 2`). So a word is stemmed first — lowered
/// and accented, as the text has it — and the stem is folded after, exactly
/// as a word is. Stemming the folded word would lose what the rules read
/// (`è` and `e` are different endings in Italian, `ü` makes a German noun
/// plural), and folding after the stem makes the stem a term the same
/// tokenizer yields for the query.
///
/// A word written with a combining accent (`e` and U+0301 apart) is stemmed
/// without it: no composition here, and the fold drops exactly those marks
/// (`isAccentMark`). Any other combining mark is a separator of the tokenizer
/// and never inside a word.
library;

import 'package:niman/src/search/index_fold.dart';
import 'package:niman/src/search/tokens/cjk_bigrams.dart';
import 'package:niman/src/search/tokens/unicode61_tokens.dart';
import 'package:niman/src/search/tokens/word_stemmer.dart';

/// The stem of [word] as a term of the word index: [word] lowered, stemmed,
/// the stem folded. [word] is one token of the text, as written.
String stemTerm(String word, WordStemmer stemmer) {
  final lowered = word.toLowerCase();
  return foldForIndex(stemmer.stem(_withoutMarks(lowered)));
}

/// Calls [onStem] with the stem of each token of [text], in order. A token
/// of digits only is not a word and goes as it is; a token with CJK
/// characters is skipped, since the words of those scripts are the bigrams
/// of the exact columns (`cjk_bigrams.dart`) and have no stem.
void forEachStem(
  String text,
  WordStemmer stemmer,
  void Function(String stem) onStem,
) {
  forEachRawToken(text, (raw) {
    if (hasCjk(raw)) return;
    onStem(_isNumber(raw) ? raw : stemTerm(raw, stemmer));
  });
}

/// The stems of [text] in order, one space between them: what a stem column
/// of the index is fed.
String stemText(String text, WordStemmer stemmer) {
  final out = StringBuffer();
  var first = true;
  forEachStem(text, stemmer, (stem) {
    if (!first) out.write(' ');
    first = false;
    out.write(stem);
  });
  return out.toString();
}

bool _isNumber(String token) {
  for (var i = 0; i < token.length; i++) {
    final c = token.codeUnitAt(i);
    if (c < 0x30 || c > 0x39) return false;
  }
  return true;
}

String _withoutMarks(String word) {
  var marked = false;
  for (var i = 0; i < word.length; i++) {
    if (isAccentMark(word.codeUnitAt(i))) {
      marked = true;
      break;
    }
  }
  if (!marked) return word;
  final out = StringBuffer();
  for (final rune in word.runes) {
    if (!isAccentMark(rune)) out.writeCharCode(rune);
  }
  return out.toString();
}

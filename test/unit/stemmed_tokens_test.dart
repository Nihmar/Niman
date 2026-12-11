// The stems a note's text gives: stemmed as written, folded after, and a
// term the index's own tokenizer reads back as one.
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/search/tokens/stem_language.dart';
import 'package:niman/src/search/tokens/stemmed_tokens.dart';
import 'package:niman/src/search/tokens/unicode61_tokens.dart';

String _stems(StemLanguage language, String text) =>
    stemText(text, language.createStemmer());

void main() {
  test('Italian forms of a word meet in one stem', () {
    final stemmer = StemLanguage.italian.createStemmer();
    expect(stemTerm('casa', stemmer), stemTerm('case', stemmer));
    expect(stemTerm('correre', stemmer), stemTerm('correva', stemmer));
    expect(stemTerm('Città', stemmer), stemTerm('città', stemmer));
    expect(stemTerm('casa', stemmer), isNot(stemTerm('cosa', stemmer)));
  });

  test('English forms meet, and a word is stemmed lower case', () {
    final stemmer = StemLanguage.english.createStemmer();
    expect(stemTerm('running', stemmer), stemTerm('runs', stemmer));
    expect(stemTerm('Running', stemmer), 'run');
  });

  test('a stem is folded after it is made, not before', () {
    // The rules read the accent, so the folded word stems differently:
    // "donnée" loses its feminine ending, "donnee" does not.
    final french = StemLanguage.french.createStemmer();
    expect(stemTerm('donnée', french), 'don');
    expect(french.stem('donnee'), 'donne');
    final spanish = StemLanguage.spanish.createStemmer();
    expect(stemTerm('también', spanish), 'tambien');
    expect(spanish.stem('tambien'), 'tambi');
    // The stem itself is folded: no accent reaches the index.
    final german = StemLanguage.german.createStemmer();
    expect(stemTerm('Häuser', german), 'haus');
    expect(stemTerm('schön', german), 'schon');
  });

  test('a text becomes its stems in order, numbers untouched', () {
    expect(
      _stems(StemLanguage.english, 'The cats were running in 2026!'),
      'the cat were run in 2026',
    );
    expect(_stems(StemLanguage.italian, ''), '');
    expect(_stems(StemLanguage.italian, '... --- ...'), '');
  });

  test('an apostrophe splits a word before it is stemmed', () {
    // The index's tokenizer splits "l'amico" in "l" and "amico".
    expect(_stems(StemLanguage.italian, "l'amico"), 'l amic');
  });

  test('a decomposed word is stemmed without its marks', () {
    final italian = StemLanguage.italian.createStemmer();
    // Every mark the fold drops, at the two ends of its range and between.
    for (final mark in const [0x300, 0x301, 0x308, 0x32D, 0x331]) {
      final word = 'citta${String.fromCharCode(mark)}';
      expect(stemTerm(word, italian), stemTerm('citta', italian), reason: word);
      expect(stemText(word, italian), stemTerm('citta', italian));
    }
    // A mark past U+0331 is no part of a token: SQLite's tokenizer splits
    // there (unicode61_tokens_test holds it), so the word before it is
    // stemmed on its own and the one after is another.
    expect(stemText('citta\u0342correre', italian), 'citt corr');
    expect(stemText('citta\u0345correre', italian), 'citt corr');
  });

  test('CJK words are not stemmed: their terms are the exact bigrams', () {
    expect(_stems(StemLanguage.english, 'running 今日は天気 cats'), 'run cat');
    expect(_stems(StemLanguage.italian, 'iPhone15手机 case'), 'cas');
  });

  test('a language is found from a tag, a dictionary name or a code', () {
    expect(StemLanguage.fromTag('it'), StemLanguage.italian);
    expect(StemLanguage.fromTag('en-GB'), StemLanguage.english);
    expect(StemLanguage.fromTag('pt_BR'), StemLanguage.portuguese);
    expect(StemLanguage.fromTag('de_DE'), StemLanguage.german);
    expect(StemLanguage.fromTag('ja'), isNull);
    expect(StemLanguage.fromTag(''), isNull);
  });

  test('every stem of a language is one term of the index tokenizer', () {
    for (final language in StemLanguage.values) {
      final stemmer = language.createStemmer();
      for (final word in const [
        'città',
        'più',
        'müde',
        'Straße',
        'français',
        'niño',
        'ação',
        'running',
        'événements',
        'Häuser',
        'perché',
      ]) {
        final term = stemTerm(word, stemmer);
        expect(tokensOf(term), [term], reason: '$word in $language');
      }
    }
  });
}

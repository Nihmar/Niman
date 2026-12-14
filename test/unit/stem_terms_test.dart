// What a query asks of the two tables, and what the stem columns hold
// (#1508).
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/search/query/query_parser.dart';
import 'package:niman/src/search/query/query_stems.dart';
import 'package:niman/src/search/query/stem_term.dart';
import 'package:niman/src/search/tokens/stem_columns.dart';
import 'package:niman/src/search/tokens/stem_language.dart';

import '../support/stem_columns.dart';

void main() {
  final italian = QueryStems([StemLanguage.italian]);
  final both = QueryStems([StemLanguage.italian, StemLanguage.english]);

  List<List<StemTerm>>? terms(String text, [QueryStems? stems]) =>
      stemTermsOf(parseQuery(text), stems ?? italian);

  group('the terms of a query', () {
    test('a word is asked as written and as its stem, of both tables', () {
      final term = terms('correre ora')!.single.first;
      expect(term.exact, '("correre" OR "corr")');
      expect(term.stem, '"corr"');
    });

    test('a word that is its stem is not asked twice of the exact table', () {
      // `corr` is its own stem: the exact table has it, the stem table holds
      // the forms of it.
      final term = terms('corr ora')!.single.first;
      expect(term.exact, '"corr"');
      expect(term.stem, '"corr"');
    });

    test('the word being typed keeps its prefix, its stem is whole', () {
      final words = terms('gatto casa')!.single;
      expect(words.first.exact, '("gatto" OR "gatt")');
      expect(words.last.exact, '("casa"* OR "cas")');
      expect(words.last.stem, '"cas"');
    });

    test('a phrase is exact', () {
      final all = terms('"gatto nero" casa')!.single;
      expect(all.first.exact, '"gatto nero"');
      expect(all.first.stem, isNull);
      expect(all.last.stem, '"cas"');
    });

    test('a query with nothing to stem has no stems', () {
      expect(terms('"gatto nero"'), isNull);
      expect(terms('12345'), isNull);
      expect(terms('re-read'), isNull, reason: 'two tokens');
      expect(terms('日本語'), isNull);
      expect(terms('casa', QueryStems.none), isNull);
    });

    test('each language has its stem, once', () {
      // `case` is `cas` in Italian and `case` in English.
      final term = terms('case ora', both)!.single.first;
      expect(term.stem, '"cas" OR "case"');
      expect(term.exact, '("case" OR "cas")');
      // A stem the languages share is asked once.
      expect(terms('gatti ora', both)!.single.first.stem, '"gatt" OR "gatti"');
    });

    test('alternatives are branches', () {
      expect(terms('casa OR gatto'), hasLength(2));
    });
  });

  group('the stems a note is written with', () {
    final stemmers = [StemLanguage.italian.createStemmer()];

    test('only those that differ from the word', () {
      expect(
        differingStemText('il gatto correva a casa', stemmers),
        isNotEmpty,
      );
      expect(
        differingStemText('il gatto correva a casa', stemmers).split(' '),
        ['gatt', 'corr', 'cas'],
      );
    });

    test('the same as the test helper made of one language', () {
      const text = 'Le città erano più belle, perché correvano';
      expect(
        differingStemText(text, stemmers),
        differingStems(text, stemmers.single),
      );
    });

    test('a stem the languages share is written once for the word', () {
      final both = [
        StemLanguage.italian.createStemmer(),
        StemLanguage.english.createStemmer(),
      ];
      // Both stem `hous` of `houses`? Italian leaves it, English cuts it.
      final text = differingStemText('houses gatti', both);
      final stems = text.split(' ');
      expect(stems.toSet(), hasLength(stems.length), reason: text);
    });

    test('no stemmer, no stems; a number or a word with CJK has none', () {
      expect(differingStemText('correva', const []), isEmpty);
      expect(differingStemText('12345 日本語', stemmers), isEmpty);
    });

    test('a token too long to be a word has none', () {
      final long = 'a' * 100;
      expect(differingStemText('${long}s', stemmers), isEmpty);
    });
  });
}

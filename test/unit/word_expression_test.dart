// A typed word as the index holds it (#1509): a run of CJK characters is asked
// as its bigrams, the rest as it always was.
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/search/query/word_expression.dart';

void main() {
  group('a word', () {
    test('with no CJK character is as it was', () {
      expect(wordMatch('budget'), '"budget"');
      expect(wordMatch('budget', prefix: true), '"budget"*');
      expect(wordMatch('re-read'), '"re-read"');
      expect(wordMatch('a"b'), '"a""b"');
    });

    test('one character is a prefix over the bigrams that start with it', () {
      expect(wordMatch('天'), '"天"*');
      expect(wordMatch('天', prefix: true), '"天"*');
    });

    test('two characters are one bigram, more a phrase of bigrams', () {
      expect(wordMatch('天気'), '"天気"');
      expect(wordMatch('天気予報'), '"天気 気予 予報"');
      expect(wordMatch('天気予報', prefix: true), '"天気 気予 予報"');
    });

    test('with Latin letters beside a run asks both, and the notes that have '
        'both', () {
      expect(wordMatch('iPhone手机'), '"iPhone" "手机"');
      expect(wordMatch('手机iPhone', prefix: true), '"手机" "iPhone"*');
      expect(wordMatch('天气、明日'), '"天气" "明日"', reason: 'punctuation');
    });

    test('Hangul and kana are runs as well', () {
      expect(wordMatch('문장'), '"문장"');
      expect(wordMatch('ひらがな'), '"ひら らが がな"');
    });
  });

  group('a quoted phrase', () {
    test('with no CJK character is as it was', () {
      expect(wordMatch('agenda item', phrase: true), '"agenda item"');
      expect(wordMatch('agenda', phrase: true, prefix: true), '"agenda"');
    });

    test('a run that ends it is found wherever it stands', () {
      expect(phraseMatch('天気予報'), '"天気 気予 予報"');
      expect(phraseMatch('iPhone 手机'), '"iPhone 手机"');
    });

    test('a run followed by more keeps the character the index writes after '
        'it, so that what follows is next to it', () {
      expect(phraseMatch('手机 iPhone'), '"手机 机 iPhone"');
      expect(phraseMatch('今日は 天気'), '"今日 日は は 天気"');
    });

    test('one character at the end is a prefix, in the middle a token', () {
      expect(phraseMatch('iPhone 手'), '"iPhone 手"*');
      expect(phraseMatch('私 iPhone'), '"私 iPhone"');
    });
  });
}

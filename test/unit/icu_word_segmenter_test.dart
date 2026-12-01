// The system's ICU, called through dart:ffi (#1403). Windows only: it is the
// one platform this is run on; the others load a library this test cannot
// assume (a Linux system's ICU version, macOS's libicucore) and are not
// verified by it.
@TestOn('windows')
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/word_segmenter/icu_library.dart';
import 'package:niman/src/core/word_segmenter/icu_word_segmenter.dart';
import 'package:niman/src/markdown/edit/caret_motion.dart';
import 'package:niman/src/markdown/edit/selection_model.dart';
import 'package:niman/src/markdown/edit/word_breaker.dart';
import 'package:niman/src/markdown/source_buffer.dart';

/// The words of [text] as ICU splits it, through the editor's breaker.
List<String> _words(WordBreaker breaker, String text) {
  final words = <String>[];
  var from = 0;
  for (final at in [...breaker.breaks(text), text.length]) {
    words.add(text.substring(from, at));
    from = at;
  }
  return words;
}

void main() {
  final icu = IcuLibrary.load();
  late WordBreaker breaker;

  setUp(() {
    breaker = WordBreaker(IcuWordSegmenter(icu!));
  });
  tearDown(() => WordBreaker.install(null));

  test('Windows ships an ICU the editor can open', () {
    expect(icu, isNotNull);
  });

  test('Chinese is split into words', () {
    expect(_words(breaker, '我们今天去北京'), ['我们', '今天', '去', '北京']);
  });

  test('Thai is split into words', () {
    final words = _words(breaker, 'ภาษาไทยง่ายนิดเดียว');
    expect(words.join(), 'ภาษาไทยง่ายนิดเดียว');
    expect(words, containsAll(<String>['ภาษา', 'ไทย']));
    expect(words.length, greaterThan(2));
  });

  test('Japanese keeps a word with its okurigana together', () {
    final words = _words(breaker, '今日は天気がいい');
    expect(words.first, '今日');
    expect(words, contains('天気'));
  });

  test('Latin next to Chinese is split from it', () {
    expect(_words(breaker, 'abc我们'), ['abc', '我们']);
  });

  test('a run of ordinary Latin is untouched', () {
    expect(_words(breaker, 'hello'), ['hello']);
  });

  test('a letter outside the BMP is not cut in two', () {
    for (final at in breaker.breaks('\u{20BB7}\u{20BB7}\u{20BB7}')) {
      expect(at.isEven, isTrue, reason: 'a pair is two units');
    }
  });

  test('the editor moves by the words ICU found', () {
    WordBreaker.install(IcuWordSegmenter(icu!));
    const text = '我们今天去北京';
    final buffer = SourceBuffer.fromText(text);
    final stops = <int>[];
    var at = 0;
    while (at < text.length) {
      at = moveCaret(
        SelectionModel.at(at),
        CaretMotion.wordRight,
        buffer: buffer,
      ).extent;
      stops.add(at);
    }
    expect(stops, [2, 4, 5, 7]);
  });

  test('the same run asked twice is answered from the cache', () {
    final segmenter = IcuWordSegmenter(icu!);
    final first = segmenter.segment('我们今天去北京');
    expect(segmenter.segment('我们今天去北京'), same(first));
  });
}

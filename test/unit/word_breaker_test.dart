// Where the words of unspaced script end (#1403): the fallback rule, a
// segmenter's answer put in the editor's own terms, and one that answers late.
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/word_segmenter/channel_word_segmenter.dart';
import 'package:niman/src/core/word_segmenter/word_segmenter.dart';
import 'package:niman/src/markdown/edit/word_breaker.dart';
import 'package:niman/src/markdown/edit/word_script.dart';

/// A segmenter that knows some runs.
final class _FakeSegmenter implements WordSegmenter {
  new(this.known);

  final Map<String, List<int>> known;
  int asked = 0;

  @override
  List<int>? segment(String run) {
    asked++;
    return known[run];
  }
}

void main() {
  const fallback = WordBreaker(null);

  group('the fallback rule', () {
    test('every Han ideograph is a word of its own', () {
      expect(fallback.breaks('我们今天去北京'), [1, 2, 3, 4, 5, 6]);
    });

    test('a run of one kana script is a word, a change of script is not', () {
      expect(fallback.breaks('カタカナです'), [4]);
      expect(fallback.breaks('ひらがな'), isEmpty);
      expect(fallback.breaks('今日は'), [1, 2]);
    });

    test('the prolonged sound mark goes with the kana before it', () {
      expect(fallback.breaks('らーめん'), isEmpty);
      expect(fallback.breaks('ラーメン'), isEmpty);
      expect(fallback.breaks('らーラ'), [2]);
    });

    test('the iteration mark goes with the ideograph before it', () {
      expect(fallback.breaks('人々'), isEmpty);
      expect(fallback.breaks('人々我'), [2]);
    });

    test('Thai, Lao, Khmer and Myanmar runs are words, as before', () {
      expect(fallback.breaks('ภาษาไทยง่ายนิดเดียว'), isEmpty);
      expect(fallback.breaks('ສະບາຍດີ'), isEmpty);
      expect(fallback.breaks('ខ្ញុំស្រលាញ់អ្នក'), isEmpty);
      expect(fallback.breaks('မြန်မာစာ'), isEmpty);
    });

    test('a change from one family to another is a boundary', () {
      expect(fallback.breaks('ไทยລາວ'), [3]);
      expect(fallback.breaks('ไทยひら'), [3]);
    });

    test('a letter outside the BMP is read whole', () {
      expect(fallback.breaks('\u{20BB7}\u{20BB7}'), [2]);
      expect(wordScriptOf('\u{20BB7}'), WordScript.han);
    });

    test('Hangul and Latin are not unspaced', () {
      expect(fallback.breaks('한국어 abc'), isEmpty);
      expect(wordScriptOf('한'), WordScript.spaced);
      expect(wordScriptOf('é'), WordScript.spaced);
    });
  });

  group('with a segmenter', () {
    test('its boundaries inside a family are the words', () {
      final segmenter = _FakeSegmenter({
        '我们今天去北京': [2, 4, 5],
      });
      final breaker = WordBreaker(segmenter);
      expect(breaker.breaks('我们今天去北京'), [2, 4, 5]);
    });

    test('a run it does not know falls back to the rule', () {
      final breaker = WordBreaker(_FakeSegmenter({}));
      expect(breaker.breaks('我们'), [1]);
    });

    test('a boundary in the middle of a cluster is not one', () {
      // `\u{20BB7}` is a pair and `é` here is `e` + an accent.
      const run = '\u{20BB7}é';
      final breaker = WordBreaker(
        _FakeSegmenter({
          run: [1, 2],
        }),
      );
      expect(breaker.breaks(run), isNot(contains(1)));
      expect(breaker.breaks(run), isNot(contains(3)));
    });

    test('a change of family is a boundary the segmenter need not name', () {
      final breaker = WordBreaker(_FakeSegmenter({'今日ไทย': <int>[]}));
      expect(breaker.breaks('今日ไทย'), [2]);
    });

    test('a cut before the prolonged sound mark is dropped', () {
      final breaker = WordBreaker(
        _FakeSegmenter({
          'らーめん': [1, 2],
        }),
      );
      expect(breaker.breaks('らーめん'), [2]);
    });
  });

  group('a segmenter that answers later', () {
    late List<MethodCall> calls;

    setUp(() {
      TestWidgetsFlutterBinding.ensureInitialized();
      calls = <MethodCall>[];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(const MethodChannel('test/wordbreak'), (
            call,
          ) async {
            calls.add(call);
            return <int>[0, 2, 4, 5, 7];
          });
    });

    tearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            const MethodChannel('test/wordbreak'),
            null,
          );
    });

    test('the first ask has no answer, the next has', () async {
      final segmenter = ChannelWordSegmenter(
        const MethodChannel('test/wordbreak'),
      );
      const run = '我们今天去北京';
      expect(segmenter.segment(run), isNull, reason: 'asked, not answered');
      expect(
        segmenter.segment(run),
        isNull,
        reason: 'still on its way: not asked twice',
      );
      await pumpEventQueue();
      expect(calls, hasLength(1));
      expect(calls.single.method, 'wordBreaks');
      expect(calls.single.arguments, run);
      expect(segmenter.segment(run), [2, 4, 5]);
      expect(calls, hasLength(1), reason: 'kept, not asked again');
    });

    test('the editor uses the rule meanwhile and the answer after', () async {
      final breaker = WordBreaker(
        ChannelWordSegmenter(const MethodChannel('test/wordbreak')),
      );
      const run = '我们今天去北京';
      expect(breaker.breaks(run), [1, 2, 3, 4, 5, 6]);
      await pumpEventQueue();
      expect(breaker.breaks(run), [2, 4, 5]);
    });
  });
}

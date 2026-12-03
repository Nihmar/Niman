// Every word question of the editor answers from the same boundaries (#1403):
// the word motions, a double click and a drag by word, Expand selection and
// the find bar's whole word, over text written without spaces.
import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/word_segmenter/word_segmenter.dart';
import 'package:niman/src/markdown/edit/caret_motion.dart';
import 'package:niman/src/markdown/edit/find_matcher.dart';
import 'package:niman/src/markdown/edit/find_options.dart';
import 'package:niman/src/markdown/edit/grapheme_steps.dart';
import 'package:niman/src/markdown/edit/selection_expansion.dart';
import 'package:niman/src/markdown/edit/selection_ladder.dart';
import 'package:niman/src/markdown/edit/selection_model.dart';
import 'package:niman/src/markdown/edit/word_breaker.dart';
import 'package:niman/src/markdown/edit/word_script.dart';
import 'package:niman/src/markdown/render/source_drag_select.dart';
import 'package:niman/src/markdown/source_buffer.dart';
import 'package:niman/src/markdown/source_styler.dart';

/// A segmenter that knows `run` by a rule of its own: it cuts after every
/// third cluster-agnostic offset, shifted by the run's length, so that its
/// answers depend on the run, as a dictionary's do.
final class _ArbitrarySegmenter implements WordSegmenter {
  @override
  List<int>? segment(String run) {
    final shift = run.length % 3;
    return <int>[
      for (var at = 1; at < run.length; at++)
        if ((at + shift) % 3 == 0) at,
    ];
  }
}

/// Maps whole runs to the cuts a dictionary would make.
final class _Dictionary implements WordSegmenter {
  new(this.runs);

  final Map<String, List<int>> runs;

  @override
  List<int>? segment(String run) => runs[run];
}

int _moved(String text, int at, CaretMotion motion) => moveCaret(
  SelectionModel.at(at),
  motion,
  buffer: SourceBuffer.fromText(text),
).extent;

/// The words of [text] and what lies between them, as `(start, end, word)`,
/// the slow and obviously right way: every cluster read in turn, every run of
/// word characters split where the script changes, and a run of unspaced
/// script split by the breaker over the whole run.
List<(int, int, bool)> _reference(String text, WordBreaker breaker) {
  final out = <(int, int, bool)>[];
  final clusters = text.characters.toList();
  var position = 0;
  var i = 0;
  while (i < clusters.length) {
    final start = position;
    if (!isWordChar(clusters[i])) {
      out.add((start, start + clusters[i].length, false));
      position += clusters[i].length;
      i++;
      continue;
    }
    final unspaced = wordScriptOf(clusters[i]).isUnspaced;
    var j = i;
    var end = start;
    while (j < clusters.length &&
        isWordChar(clusters[j]) &&
        wordScriptOf(clusters[j]).isUnspaced == unspaced) {
      end += clusters[j].length;
      j++;
    }
    final cuts = unspaced
        ? breaker.breaks(text.substring(start, end))
        : <int>[];
    var from = start;
    for (final cut in [for (final c in cuts) start + c, end]) {
      out.add((from, cut, true));
      from = cut;
    }
    position = end;
    i = j;
  }
  return out;
}

const List<String> _pieces = <String>[
  'abc',
  'x',
  ' ',
  '_',
  '.',
  '한국',
  'é',
  '我们',
  '今天',
  '去',
  '北京',
  '\u{20BB7}',
  'ひらがな',
  'カタカナ',
  'らーめん',
  '人々',
  'ภาษาไทย',
  'ຂ້ອຍ',
  'ខ្ញុំ',
  'မြန်မာ',
  '👍🏽',
  '🇮🇹',
  '、',
  '2024',
];

String _randomText(math.Random random) => List.generate(
  1 + random.nextInt(10),
  (_) => _pieces[random.nextInt(_pieces.length)],
).join();

void main() {
  tearDown(() => WordBreaker.install(null));

  group('the fallback rule, in the editor', () {
    const text = '我们今天去北京 ok';

    test('a motion crosses one ideograph at a time', () {
      expect(_moved(text, 0, CaretMotion.wordRight), 1);
      expect(_moved(text, 1, CaretMotion.wordRight), 2);
      expect(_moved(text, 6, CaretMotion.wordRight), 7);
      expect(_moved(text, 7, CaretMotion.wordRight), 10);
      expect(_moved(text, 7, CaretMotion.wordLeft), 6);
      expect(_moved(text, 1, CaretMotion.wordLeft), 0);
    });

    test('a double click takes the ideograph', () {
      expect(wordRangeAt(text, 2), (2, 3));
      expect(wordRangeAt(text, 7), (7, 7 + 1), reason: 'the space');
      expect(wordRangeAt(text, 8), (8, 10), reason: 'the Latin word');
    });

    test('Latin next to Chinese is two words', () {
      expect(wordRangeAt('abc我', 1), (0, 3));
      expect(wordRangeAt('abc我', 3), (3, 4));
      expect(_moved('abc我', 0, CaretMotion.wordRight), 3);
      expect(_moved('abc我', 4, CaretMotion.wordLeft), 3);
    });

    test('Latin text keeps its own rule', () {
      expect(wordRangeAt('snake_case 12', 3), (0, 10));
      expect(_moved('snake_case 12', 0, CaretMotion.wordRight), 10);
    });
  });

  group('with a dictionary, in the editor', () {
    const text = '我们今天去北京，好';

    setUp(() {
      WordBreaker.install(
        _Dictionary({
          '我们今天去北京': [2, 4, 5],
        }),
      );
    });

    test('Ctrl+Right walks the words', () {
      final stops = <int>[];
      var at = 0;
      while (at < text.length) {
        at = _moved(text, at, CaretMotion.wordRight);
        stops.add(at);
      }
      expect(stops, [2, 4, 5, 7, 9]);
    });

    test('Ctrl+Left walks them back', () {
      final stops = <int>[];
      var at = text.length;
      while (at > 0) {
        at = _moved(text, at, CaretMotion.wordLeft);
        stops.add(at);
      }
      expect(stops, [8, 5, 4, 2, 0]);
    });

    test('a double click and a drag by word take the word', () {
      expect(wordRangeAt(text, 0), (0, 2));
      expect(wordRangeAt(text, 3), (2, 4));
      expect(wordRangeAt(text, 4), (4, 5));
      expect(wordRangeAt(text, 6), (5, 7));
      final buffer = SourceBuffer.fromText(text);
      final drag = SourceDragSelection(() => buffer);
      expect(drag.begin(6, DragUnit.word), (5, 7));
      expect(drag.extend(0), (7, 0), reason: 'the hull of 北京 and 我们');
    });

    test('Delete word takes the word behind the caret', () {
      // The deletion is the word motion's range: from the caret to where
      // Ctrl+Left would go.
      expect(_moved(text, 7, CaretMotion.wordLeft), 5);
      expect(_moved(text, 4, CaretMotion.wordRight), 5);
    });

    test('Expand selection starts with the word', () {
      final buffer = SourceBuffer.fromText(text);
      final styler = SourceStyler(buffer);
      final expansion = SelectionExpansion(
        () => SelectionLadder(
          buffer,
          blockOf: styler.blockOf,
          spansOf: styler.spansOf,
        ),
        () => buffer.revision,
      );
      final first = expansion.expand(const SelectionModel.at(3))!;
      expect(text.substring(first.start, first.end), '今天');
    });

    test('a whole word in find is a word of the dictionary', () {
      List<(int, int)> find(String query) {
        final starts = <int>[];
        final ends = <int>[];
        FindMatcher(
          query,
          const FindOptions(wholeWord: true),
        ).matchLine(text, 0, starts, ends, limit: 100);
        return [for (var i = 0; i < starts.length; i++) (starts[i], ends[i])];
      }

      expect(find('今天'), [(2, 4)]);
      expect(find('北京'), [(5, 7)]);
      expect(find('天去'), isEmpty, reason: 'it begins and ends mid-word');
      expect(find('今'), isEmpty);
      expect(find('们今天'), isEmpty);
    });
  });

  group('whatever the breaker, the answers are consistent (property)', () {
    final breakers = <String, WordBreaker>{
      'fallback': const WordBreaker(null),
      'arbitrary': WordBreaker(_ArbitrarySegmenter()),
    };
    for (final MapEntry(key: name, value: breaker) in breakers.entries) {
      test('$name: ranges, motions and runs agree with the slow version', () {
        WordBreaker.install(breaker.segmenter);
        final random = math.Random(1403);
        for (var round = 0; round < 150; round++) {
          final text = _randomText(random);
          final reference = _reference(text, breaker);
          final boundaries = <int>{0, for (final (_, e, _) in reference) e};
          final steps = GraphemeSteps.ofString(text);
          final reason = '"$text" of #$round';

          for (final (start, end, word) in reference) {
            if (!word) continue;
            expect(steps.runForward(start, word: true), end, reason: reason);
            expect(steps.runBackward(end, word: true), start, reason: reason);
            expect(
              steps.isWordBoundary(start),
              start > 0 &&
                  isWordChar(text.substring(steps.previous(start), start)),
              reason: 'boundary at $start of $reason',
            );
          }
          // A double click anywhere is the reference's piece around it, and
          // lands between clusters.
          for (var offset = 0; offset < text.length; offset++) {
            final (start, end) = wordRangeAt(text, offset);
            final piece = reference.firstWhere(
              (r) => r.$1 <= offset && offset < r.$2,
            );
            expect((start, end), (piece.$1, piece.$2), reason: reason);
            expect(boundaries, containsAll(<int>[start, end]));
          }
          // A walk by words is strictly monotone, and stops on a boundary.
          var at = 0;
          while (at < text.length) {
            final next = _moved(text, at, CaretMotion.wordRight);
            expect(next, greaterThan(at), reason: 'right from $at, $reason');
            expect(boundaries, contains(next), reason: reason);
            at = next;
          }
          at = text.length;
          while (at > 0) {
            final next = _moved(text, at, CaretMotion.wordLeft);
            expect(next, lessThan(at), reason: 'left from $at, $reason');
            expect(boundaries, contains(next), reason: reason);
            at = next;
          }
        }
      });
    }

    test('the breaks are ascending, inside the run, on clusters', () {
      final random = math.Random(14030);
      for (final breaker in breakers.values) {
        for (var round = 0; round < 200; round++) {
          final run = _randomText(random);
          final cuts = breaker.breaks(run);
          final clusters = <int>{0};
          var position = 0;
          for (final cluster in run.characters) {
            position += cluster.length;
            clusters.add(position);
          }
          expect(cuts, orderedEquals([...cuts]..sort()), reason: run);
          expect(cuts.toSet().length, cuts.length, reason: run);
          for (final cut in cuts) {
            expect(cut, inInclusiveRange(1, run.length - 1), reason: run);
            expect(clusters, contains(cut), reason: run);
          }
        }
      }
    });
  });

  test('a line of unspaced script is read a window at a time', () {
    final line = '我们今天去北京' * 15000;
    final spy = _SpySegmenter();
    WordBreaker.install(spy);
    final steps = GraphemeSteps.ofString(line);
    var at = 50000;
    for (var i = 0; i < 20; i++) {
      at = steps.runForward(at, word: true);
      at = steps.runBackward(at - 1, word: true);
      at += 3;
    }
    expect(spy.asked, isNotEmpty);
    // 2000 units a side of the offset, and the cluster that crosses each end.
    expect(spy.longest, lessThanOrEqualTo(2 * (2000 + 2)));
    expect(spy.longest, greaterThan(3000), reason: 'a window, not a word');
  });
}

/// A segmenter that notes how much text it was asked about.
final class _SpySegmenter implements WordSegmenter {
  final List<int> asked = <int>[];

  int get longest => asked.reduce(math.max);

  @override
  List<int>? segment(String run) {
    asked.add(run.length);
    return null;
  }
}

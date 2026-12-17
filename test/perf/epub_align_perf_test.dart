// A chapter written anew (#1534): every paragraph is compared with every
// other to tell which became which. Counted by their letters the words took
// 5.6 s for 400 paragraphs on this host 2026-12-14.
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/epub/edit/chapter_align.dart';

void main() {
  const paragraphs = 400;
  final bar = Platform.environment['NIMAN_PERF'] == '1' ? 1000 : 10000;

  test('a chapter of $paragraphs paragraphs, none the same, is aligned', () {
    List<AlignBlock> chapter(int seed) {
      final random = Random(seed);
      return [
        for (var i = 0; i < paragraphs; i++)
          AlignBlock.of(
            [for (var k = 0; k < 120; k++) 'w${random.nextInt(3000)}']
                .join(' '),
          ),
      ];
    }

    final was = chapter(1);
    final now = chapter(2);
    final watch = Stopwatch()..start();
    final entries = alignBlocks(was, now);
    watch.stop();
    expect(entries, hasLength(greaterThanOrEqualTo(paragraphs)));
    // Printed for a person to read: the number is what this file is for.
    // ignore: avoid_print
    print('$paragraphs paragraphs: ${watch.elapsedMilliseconds} ms');
    expect(watch.elapsedMilliseconds, lessThan(bar));
  });
}

// How an edit moves the range a search in the selection is held to (#1394).
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/markdown/edit/find_range.dart';

void main() {
  const range = FindRange(10, 20);

  test('an edit wholly before it moves it', () {
    expect(range.through(2, 3, 5), const FindRange(12, 22));
    expect(range.through(2, 8, 0), const FindRange(2, 12));
    expect(range.through(0, 0, 4), const FindRange(14, 24));
  });

  test('an edit wholly after it leaves it', () {
    expect(range.through(21, 3, 9), range);
    expect(range.through(20, 4, 0), range, reason: 'a deletion from its end');
  });

  test('an edit inside it resizes it', () {
    expect(range.through(12, 2, 7), const FindRange(10, 25));
    expect(range.through(12, 4, 0), const FindRange(10, 16));
    expect(range.through(15, 0, 3), const FindRange(10, 23));
  });

  test('text typed at either edge of it is inside it', () {
    expect(range.through(10, 0, 3), const FindRange(10, 23));
    expect(range.through(20, 0, 3), const FindRange(10, 23));
  });

  test('a match replaced at either edge stays inside it', () {
    expect(range.through(10, 4, 9), const FindRange(10, 25));
    expect(range.through(16, 4, 9), const FindRange(10, 25));
  });

  test('an edit across the start takes the start to where it begins', () {
    expect(range.through(6, 8, 2), const FindRange(6, 14));
    expect(range.through(6, 8, 0), const FindRange(6, 12));
  });

  test('an edit across the end takes the end to where it stops', () {
    expect(range.through(16, 9, 2), const FindRange(10, 18));
    expect(range.through(16, 9, 0), const FindRange(10, 16));
  });

  test('an edit over the whole of it leaves what was written', () {
    expect(range.through(8, 15, 3), const FindRange(8, 11));
    expect(range.through(8, 15, 0), const FindRange(8, 8));
    expect(range.through(8, 15, 0).isEmpty, isTrue);
  });

  test('a range is never turned inside out', () {
    final random = Random(1394);
    for (var run = 0; run < 2000; run++) {
      final start = random.nextInt(30);
      final held = FindRange(start, start + random.nextInt(30));
      final moved = held.through(
        random.nextInt(70),
        random.nextInt(20),
        random.nextInt(20),
      );
      expect(moved.end, greaterThanOrEqualTo(moved.start), reason: '$held');
    }
  });

  test(
    'text the range holds is the text it holds after an edit outside it',
    () {
      final random = Random(7);
      for (var run = 0; run < 500; run++) {
        final text = String.fromCharCodes(
          List<int>.generate(40, (_) => 97 + random.nextInt(26)),
        );
        final start = 1 + random.nextInt(29);
        final held = FindRange(start, start + 1 + random.nextInt(9));
        final held0 = text.substring(held.start, held.end);
        // An edit that does not touch it: wholly before or wholly after.
        final before = random.nextBool();
        final at = before
            ? random.nextInt(held.start)
            : held.end + 1 + random.nextInt(text.length - held.end);
        final removed = before
            ? random.nextInt(held.start - at + 1)
            : random.nextInt(text.length - at + 1);
        const inserted = 'XYZ';
        final next = text.replaceRange(at, at + removed, inserted);
        final moved = held.through(at, removed, inserted.length);
        expect(next.substring(moved.start, moved.end), held0, reason: text);
      }
    },
  );
}

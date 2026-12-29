// An edit as an operation: what lets a change made elsewhere enter an open
// note beside the edits it did not know of.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/diff/text_op.dart';

String _randomText(Random random, int length) =>
    [for (var i = 0; i < length; i++) 'ab c\nd.é'[random.nextInt(8)]].join();

TextOp _randomOp(Random random, String text) {
  final parts = <TextPart>[];
  var at = 0;
  while (at < text.length) {
    final n = 1 + random.nextInt(4);
    final to = min(text.length, at + n);
    switch (random.nextInt(5)) {
      case 0:
        parts.add(InsertPart(_randomText(random, n)));
      case 1:
        parts.add(DeletePart(text.substring(at, to)));
        at = to;
      default:
        parts.add(KeepPart(to - at));
        at = to;
    }
  }
  if (random.nextBool()) parts.add(InsertPart(_randomText(random, 2)));
  return TextOp.of(parts);
}

void main() {
  test('two edits of one text land the same whichever comes first', () {
    final random = Random(7);
    for (var round = 0; round < 4000; round++) {
      final text = _randomText(random, random.nextInt(24));
      final a = _randomOp(random, text);
      final b = _randomOp(random, text);
      final one = b.over(a, first: false).apply(a.apply(text));
      final other = a.over(b, first: true).apply(b.apply(text));
      expect(one, other, reason: '"$text" $a $b');
    }
  });

  test('an edit is undone, composed, compared and read back', () {
    final random = Random(11);
    for (var round = 0; round < 4000; round++) {
      final text = _randomText(random, random.nextInt(24));
      final a = _randomOp(random, text);
      final after = a.apply(text);
      expect(a.inverse.apply(after), text);
      final b = _randomOp(random, after);
      expect(a.then(b).apply(text), b.apply(after));
      expect(TextOp.between(text, after).apply(text), after);
      expect(TextOp.fromJson(a.toJson()), a);
      var stepped = text;
      for (final change in a.changes) {
        stepped = stepped.replaceRange(
          change.at,
          change.at + change.removed.length,
          change.inserted,
        );
      }
      expect(stepped, after);
    }
  });

  test('an edit made for another text is refused', () {
    expect(
      () => TextOp.replace(0, 'abc', '').apply('abd'),
      throwsA(isA<StateError>()),
    );
    expect(() => TextOp.fromJson(const [-1]), throwsFormatException);
    expect(() => TextOp.fromJson('x'), throwsFormatException);
  });

  test('a caret follows the text around it', () {
    final op = TextOp.replace(4, 'two ', '2nd ');
    expect(op.map(0), 0);
    expect(op.map(6), 8, reason: 'inside what went: where it was');
    expect(op.map(8), 8);
    expect(op.map(10), 10);
    final typed = TextOp.of(const [KeepPart(3), InsertPart('xy')]);
    expect(typed.map(3), 3);
    expect(typed.map(3, pushed: true), 5);
    expect(typed.map(4), 6);
  });

  group('a merge', () {
    String? merge(String base, String mine, String theirs) {
      final other = TextOp.between(base, theirs);
      return TextOp.between(
        base,
        mine,
      ).mergedOver(other)?.apply(other.apply(base));
    }

    test('two words of one paragraph', () {
      expect(
        merge('the cat sat here', 'the dog sat here', 'the cat sat there'),
        'the dog sat there',
      );
    });

    test('a word put before one that was replaced', () {
      expect(merge('foo bar', 'foo new bar', 'foo baz'), 'foo new baz');
      expect(merge('foo bar', 'foo baz', 'foo new bar'), 'foo new baz');
    });

    test('the same word, two ways, is nobody’s to decide', () {
      expect(merge('the cat', 'the dog', 'the cow'), isNull);
      expect(merge('hello w', 'hello world', 'hello water'), isNull);
    });

    test('a line each at the end keeps both; the same change is made once', () {
      expect(merge('a\n', 'a\nmine\n', 'a\ntheirs\n'), 'a\ntheirs\nmine\n');
      expect(merge('a b', 'a c', 'a c'), 'a c');
    });
  });
}

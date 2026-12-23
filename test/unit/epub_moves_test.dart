// Where a place of a chapter went when its text was edited (#1536): a
// passage found again in the new text with the words it had, whatever was
// done around it.
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/annotations/bookmark_quote.dart';
import 'package:niman/src/epub/edit/epub_bookmark_moves.dart';
import 'package:niman/src/epub/edit/epub_moves.dart';
import 'package:niman/src/epub/edit/epub_moves_blocks.dart';

const String _a = 'The first paragraph says nothing of interest to anyone.';
const String _b = 'Second, a long sentence about quokkas and other marsupials.';
const String _c = 'Third has the walrus, the carpenter and some oysters.';

String _md(List<String> paragraphs) => '${paragraphs.join('\n\n')}\n';

/// The place of [words] in [md]: its line and its characters.
({int line, ({int start, int end}) chars}) _place(String md, String words) {
  for (final block in drawnBlocksOf(md)) {
    final at = block.text.indexOf(words);
    if (at != -1) {
      return (
        line: block.startLine,
        chars: (start: at, end: at + words.length),
      );
    }
  }
  throw StateError('no "$words"');
}

/// What [md] holds at [move].
String _at(String md, PlaceMove move) {
  final block = drawnBlocksOf(md).firstWhere((b) => b.startLine == move.line);
  final chars = move.chars!;
  return block.text.substring(chars.start, chars.end);
}

PlaceMove _move(String before, String after, String words) {
  final place = _place(before, words);
  return ChapterMoves.between(
    before,
    after,
  ).move(place.line, chars: place.chars, quote: words);
}

void main() {
  const words = 'long sentence about quokkas';

  group('a passage and an edit', () {
    final before = _md([_a, _b, _c]);

    test('text typed before it in the paragraph moves its characters', () {
      final after = _md([
        _a,
        'Prefix words here. ${_b.replaceFirst('Second, a', 'Second, a')}',
        _c,
      ]);
      final move = _move(before, after, words);
      expect(move.kind, MoveKind.moved);
      expect(_at(after, move), words);
      expect(move.chars!.start, _place(after, words).chars.start);
    });

    test('text typed inside it is covered, and the quote says so', () {
      final after = _md([
        _a,
        _b.replaceFirst('sentence about', 'sentence almost entirely about'),
        _c,
      ]);
      final move = _move(before, after, words);
      expect(move.kind, MoveKind.edited);
      expect(_at(after, move), 'long sentence almost entirely about quokkas');
      expect(move.quote, 'long sentence almost entirely about quokkas');
    });

    test('text typed at its edges is outside it', () {
      final after = _md([
        _a,
        _b.replaceFirst('quokkas and', 'quokkas, wombats and'),
        _c,
      ]);
      final move = _move(before, after, words);
      expect(_at(after, move), words);
      expect(move.kind, MoveKind.kept);
      final front = _md([_a, _b.replaceFirst('a long', 'a very long'), _c]);
      final inFront = _move(before, front, words);
      expect(_at(front, inFront), words);
      expect(inFront.quote, isNull);
    });

    test('a word of it replaced is replaced in the passage', () {
      final after = _md([_a, _b.replaceFirst('quokkas', 'wallabies'), _c]);
      final move = _move(before, after, words);
      expect(move.kind, MoveKind.edited);
      expect(_at(after, move), 'long sentence about wallabies');
    });

    test('an edit after it leaves it where it is', () {
      final after = _md([_a, '$_b And more.', _c]);
      expect(_move(before, after, words).kind, MoveKind.kept);
    });

    test('a paragraph added above moves its line', () {
      final after = _md(['A brand new paragraph here.', _a, _b, _c]);
      final move = _move(before, after, words);
      expect(move.kind, MoveKind.moved);
      expect(move.line, _place(after, words).line);
      expect(move.chars, _place(after, words).chars);
    });

    test('a paragraph removed above moves it back', () {
      final after = _md([_b, _c]);
      final move = _move(before, after, words);
      expect(move.line, 0);
      expect(_at(after, move), words);
    });

    test('paragraphs joined above and below keep it', () {
      final after = _md(['$_a $_b', _c]);
      final move = _move(before, after, words);
      expect(_at(after, move), words);
      expect(move.line, 0);
      expect(move.quote, isNull);
    });

    test('its paragraph moved', () {
      final after = _md([_b, _a, _c]);
      final move = _move(before, after, words);
      expect(_at(after, move), words);
      expect(move.line, _place(after, words).line);
    });

    test('a paragraph split keeps it on the piece that holds it', () {
      final after = _md([
        _a,
        'Second, a',
        'long sentence about quokkas and other marsupials.',
        _c,
      ]);
      final move = _move(before, after, words);
      expect(move.kind, MoveKind.moved);
      expect(_at(after, move), words);
      expect(move.line, _place(after, words).line);
    });

    test('a split through it makes it a mark quoting all of it', () {
      final after = _md([
        _a,
        'Second, a long sentence',
        'about quokkas and other marsupials.',
        _c,
      ]);
      final move = _move(before, after, words);
      expect(move.chars, isNull);
      expect(move.line, _place(after, 'Second, a long sentence').line);
      expect(move.quote, isNull);
      expect(move.kind, MoveKind.moved);
    });

    test('deleted whole it is gone', () {
      final after = _md([_a, _c]);
      expect(_move(before, after, words).kind, MoveKind.gone);
      final inside = _md([_a, 'Second, a  and other marsupials.', _c]);
      expect(_move(before, inside, words).kind, MoveKind.gone);
    });

    test('rewritten into other words it is gone', () {
      final after = _md([_a, 'Second, a tale of red cats on mats.', _c]);
      expect(_move(before, after, words).kind, MoveKind.gone);
    });

    test('the same text moves nothing', () {
      final move = _move(before, before, words);
      expect(move.kind, MoveKind.kept);
    });
  });

  group('a place that is a line', () {
    final before = _md([_a, _b, _c]);

    test('follows its paragraph', () {
      final after = _md(['New one here.', _a, _b, _c]);
      final moves = ChapterMoves.between(before, after);
      expect(moves.move(2).kind, MoveKind.moved);
      expect(moves.move(2).line, 4);
      expect(moves.move(0).line, 2);
    });

    test(
      'of a paragraph that is gone is gone, and the reader is left near',
      () {
        final after = _md([_a, _c]);
        final moves = ChapterMoves.between(before, after);
        expect(moves.move(2).kind, MoveKind.gone);
        expect(moves.nearestLine(2), 2);
        expect(ChapterMoves.between(before, _md([_a, _b])).nearestLine(4), 2);
      },
    );

    test('inside a paragraph of several lines keeps its offset', () {
      const table = '| a | b |\n| --- | --- |\n| c | d |';
      final b = _md([_a, table]);
      final a = _md(['One more above.', _a, table]);
      final moves = ChapterMoves.between(b, a);
      expect(moves.move(4).line, 6);
    });
  });

  group('a bookmark (#1573)', () {
    final before = _md([_a, _b, _c]);
    final (:line, :chars, :quote) = () {
      final block = drawnBlocksOf(before)[1];
      final words = firstWordsOf(block.text)!;
      return (
        line: block.startLine,
        chars: (start: words.start, end: words.end),
        quote: words.quote,
      );
    }();

    test('goes where its words go, as a passage does', () {
      final after = _md(['One more above.', _a, 'Note: $_b', _c]);
      final move = ChapterMoves.between(
        before,
        after,
      ).moveBookmark(line, chars: chars, quote: quote);
      expect(move.kind, MoveKind.moved);
      expect(_at(after, move), quote);
    });

    test('with its paragraph gone it is on the one that is there now', () {
      final after = _md([_a, _c]);
      final moves = ChapterMoves.between(before, after);
      final move = moves.moveBookmark(line, chars: chars, quote: quote);
      expect(move.kind, MoveKind.edited);
      expect(move.line, 2);
      expect(move.quote, firstWordsOf(_c)!.quote);
      expect(_at(after, move), move.quote);
      // Followed again, it is where it should be.
      final again = moves.moveBookmark(
        move.line,
        chars: move.chars,
        quote: move.quote!,
      );
      expect(again.kind, MoveKind.kept);
      // The last paragraph gone, it is on the one before.
      final last = _place(before, 'Third has');
      final end = ChapterMoves.between(
        before,
        _md([_a, _b]),
      ).moveBookmark(last.line, chars: last.chars, quote: 'Third has');
      expect(end.line, 2);
      expect(end.quote, quote);
    });

    test('a quote the reader wrote in is left, the place follows', () {
      final after = _md([_a, _c]);
      final move = ChapterMoves.between(
        before,
        after,
      ).moveBookmark(line, chars: chars, quote: 'Ask about this. $quote');
      expect(move.kind, MoveKind.moved);
      expect(move.line, 2);
      expect(move.chars, isNull);
      expect(move.quote, isNull);
    });

    test('whose words are nowhere in the old text follows its line', () {
      final after = _md(['One more above.', _a, _b, _c]);
      final move = ChapterMoves.between(before, after).moveBookmark(
        line,
        chars: chars,
        quote: 'Words of another edition altogether',
      );
      expect(move.kind, MoveKind.moved);
      expect(move.line, line + 2);
    });
  });

  group('a mark that quotes more than its paragraph', () {
    final before = _md([_a, _b, _c]);
    const quote = 'quokkas and other marsupials. Third has the walrus';

    test('is found by its quote, and its quote follows the words', () {
      final after = _md([
        _a,
        _b.replaceFirst('marsupials', 'marsupials of the south'),
        _c,
      ]);
      final line = _place(before, words).line;
      final move = ChapterMoves.between(before, after).move(line, quote: quote);
      expect(move.chars, isNull);
      expect(move.kind, MoveKind.edited);
      expect(
        move.quote,
        'quokkas and other marsupials of the south. Third has the walrus',
      );
    });

    test('a whole paragraph quoted stays one, whatever the quote reads', () {
      final after = _md([_a, '$_b Extra.', _c]);
      final line = _place(before, words).line;
      final move = ChapterMoves.between(before, after).move(line, quote: _b);
      expect(move.chars, isNull);
      expect(move.line, line);
    });
  });

  group('a mark made against another text', () {
    final before = _md([_a, _b, _c]);

    test('is found by its quote in the old text', () {
      // Its characters are those of another version of the paragraph.
      final stale = ChapterMoves.between(before, _md(['Above.', _a, _b, _c]));
      final line = _place(before, words).line;
      final move = stale.move(line, chars: (start: 3, end: 9), quote: words);
      expect(move.kind, MoveKind.moved);
      expect(move.line, _place(_md(['Above.', _a, _b, _c]), words).line);
    });

    test('is left alone when the quote is not there once', () {
      final moves = ChapterMoves.between(before, _md(['Above.', _a, _b, _c]));
      expect(
        moves.move(2, chars: (start: 3, end: 9), quote: 'no such words').kind,
        MoveKind.unknown,
      );
      final twice = _md([_a, _a, _c]);
      final repeated = ChapterMoves.between(twice, _md(['x.', _a, _a, _c]));
      expect(
        repeated.move(0, chars: (start: 40, end: 44), quote: 'The first').kind,
        MoveKind.unknown,
      );
    });

    test('moved twice is moved once: its new place finds the same words', () {
      final after = _md(['Above.', _a, _b, _c]);
      final moves = ChapterMoves.between(before, after);
      final once = _move(before, after, words);
      final again = moves.move(once.line, chars: once.chars, quote: words);
      expect(again.line, once.line);
      expect(again.chars, once.chars);
    });
  });

  group('what the reader draws', () {
    test('a footnote number and a space run are in the characters', () {
      const para = 'Word one[^1] and  two words after.';
      const before = '$para\n\n[^1]: The note.\n';
      const after = 'Prefix. $para\n\n[^1]: The note.\n';
      final place = _place(before, 'two words');
      final move = ChapterMoves.between(
        before,
        after,
      ).move(place.line, chars: place.chars, quote: 'two words');
      expect(_at(after, move), 'two words');
      expect(move.line, 0);
    });
  });

  group('a long chapter', () {
    test('a word replaced in every paragraph keeps every passage', () {
      final paragraphs = [
        for (var i = 0; i < 1500; i++)
          'Paragraph $i has the colour red and the sentence number $i ends.',
      ];
      final before = _md(paragraphs);
      final after = _md([
        for (final p in paragraphs) p.replaceAll('colour', 'color'),
      ]);
      const passage = 'sentence number 777 ends';
      final stopwatch = Stopwatch()..start();
      final moves = ChapterMoves.between(before, after);
      final place = _place(before, passage);
      final move = moves.move(place.line, chars: place.chars, quote: passage);
      // Timings are printed for the reader of the run, not asserted.
      // ignore: avoid_print
      print('1500 paragraphs, all edited: ${stopwatch.elapsedMilliseconds} ms');
      expect(move.kind, isNot(MoveKind.gone));
      expect(_at(after, move), passage);
      // The words before it in the paragraph were edited: it moved left.
      expect(move.chars!.start, place.chars.start - 1);
    });

    test(
      'one paragraph edited among thousands costs no more than the edit',
      () {
        final paragraphs = [
          for (var i = 0; i < 6000; i++)
            'Paragraph number $i says its own words.',
        ];
        final before = _md(paragraphs);
        final after = _md([
          ...paragraphs.take(3000),
          'An added paragraph.',
          ...paragraphs.skip(3000),
        ]);
        final stopwatch = Stopwatch()..start();
        final moves = ChapterMoves.between(before, after);
        final place = _place(before, 'number 4500 says');
        final move = moves.move(place.line, chars: place.chars);
        // Timings are printed for the reader of the run, not asserted.
        // ignore: avoid_print
        print(
          '6000 paragraphs, one added: ${stopwatch.elapsedMilliseconds} ms',
        );
        expect(move.kind, MoveKind.moved);
        expect(move.line, place.line + 2);
      },
    );
  });

  test('is made on another isolate and asked here', () async {
    final before = _md([_a, _b, _c]);
    final after = _md(['New one.', _a, _b, _c]);
    final moves = await ChapterMoves.compute(before, after);
    expect(moves.move(2).line, 4);
  });

  test('a mark made against the new text is already where it should be', () {
    final before = _md([_a, _b, _c]);
    final after = _md(['A new paragraph above.', _a, _b, _c]);
    final place = _place(after, 'long sentence about quokkas');
    final move = ChapterMoves.between(before, after).move(
      place.line,
      chars: place.chars,
      quote: 'long sentence about quokkas',
    );
    expect(move.kind, MoveKind.kept);
    expect(move.line, place.line);
  });

  test(
    'a quote the user wrote around it does not make the passage another',
    () {
      final before = _md([_a, _b, _c]);
      final after = _md(['A new paragraph above.', _a, _b, _c]);
      final place = _place(before, 'long sentence about quokkas');
      final moves = ChapterMoves.between(before, after);
      for (final quote in [
        '[!quote] Title long sentence about quokkas',
        'long sentence about quokkas my comment',
        'long sentence [...] quokkas',
        'Long *sentence*, about quokkas (mine)',
      ]) {
        final move = moves.move(place.line, chars: place.chars, quote: quote);
        expect(move.kind, MoveKind.moved, reason: quote);
        expect(move.line, place.line + 2, reason: quote);
        expect(move.chars, place.chars, reason: quote);
      }
    },
  );
}

// Following the marks of a book's edited chapter (#1536). The plan runs on
// the UI isolate, so what a mark costs must not be the chapter: read once
// for all of them, it took 31 s for 300 marks when it was read for each.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/annotations/epub_place_rewrite.dart';
import 'package:niman/src/epub/edit/epub_moves.dart';
import 'package:niman/src/epub/edit/epub_moves_blocks.dart';
import 'package:niman/src/epub/epub_mark_places.dart';

void main() {
  const paragraphs = 1500;
  const marks = 300;
  final gate = Platform.environment['NIMAN_PERF'] == '1';
  final words = 'abc def ghi lmn opq rst ' * 12;
  final text = [
    for (var i = 0; i < paragraphs; i++)
      'Paragraph $i says ${words}and ends $i.',
  ].join('\n\n');
  final blocks = drawnBlocksOf(text);

  void held(String what, int ms, {required int design, required int backstop}) {
    final bar = gate ? design : backstop;
    // Printed for a person to read: the numbers are what this file is for.
    // ignore: avoid_print
    print('$what: $ms ms (bar $bar ms)');
    expect(ms, lessThan(bar));
  }

  String note({required bool right}) {
    final out = StringBuffer('Notes.\n');
    for (var k = 0; k < marks; k++) {
      final block = blocks[k * (paragraphs ~/ marks)];
      final quote = block.text.substring(0, 60);
      final start = right ? 0 : 70;
      out.write(
        '\n> $quote\n> — [[B.epub#chapter=c&line=${block.startLine}'
        '&chars=$start-${start + 60}&highlight=yellow]]\n',
      );
    }
    return out.toString();
  }

  for (final (name, edited) in [
    ('a paragraph added', 'Before.\n\n$text'),
    ('every paragraph changed', text.replaceAll(' says ', ' now says ')),
  ]) {
    test('$marks marks of a chapter followed: $name', () {
      final moves = ChapterMoves.between(text, edited);
      for (final right in [true, false]) {
        final of = note(right: right);
        final watch = Stopwatch()..start();
        final result = rewriteEpubPlaces(
          of,
          isBook: (_) => true,
          movesOf: (_) => moves,
          quotes: true,
        );
        watch.stop();
        expect(result.changes, hasLength(marks));
        held(
          '$marks marks, $name, '
          '${right ? 'at their characters' : 'found by their quotes'}',
          watch.elapsedMilliseconds,
          design: 2000,
          backstop: 15000,
        );
      }
    });
  }

  test('$marks marks whose characters are not their words are found', () {
    final probes = <MarkProbe>[
      for (var k = 0; k < marks; k++)
        (
          id: k,
          line: 0,
          chapterStart: 0,
          chapterEnd: text.split('\n').length,
          start: 0,
          end: 20,
          quote: 'and ends ${k * 5}.',
        ),
    ];
    final watch = Stopwatch()..start();
    placeMarks(text, probes);
    watch.stop();
    held(
      '$marks marks looked for in their chapter',
      watch.elapsedMilliseconds,
      design: 2000,
      backstop: 15000,
    );
  });
}

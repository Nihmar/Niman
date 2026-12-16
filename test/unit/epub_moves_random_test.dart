// Random edits of a generated chapter, random passages: a passage whose
// words were not touched is found in the new chapter with exactly the words
// it had (#1536).
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/epub/edit/epub_moves.dart';
import 'package:niman/src/epub/edit/epub_moves_blocks.dart';

/// A word that is no other's, so that a passage is found at one place only.
typedef _Word = ({int id, String text});

String _markdown(List<List<_Word>> paragraphs) =>
    '${paragraphs.map((p) => p.map((w) => w.text).join(' ')).join('\n\n')}\n';

void main() {
  test('a passage whose words were not touched is found as it was', () {
    var checked = 0;
    var intact = 0;
    for (var seed = 0; seed < 400; seed++) {
      final random = Random(seed);
      var next = 0;
      _Word fresh() {
        final id = next++;
        return (id: id, text: 'w${id.toRadixString(36)}x${random.nextInt(9)}');
      }

      final before = [
        for (var p = 0; p < 3 + random.nextInt(8); p++)
          [for (var w = 0; w < 4 + random.nextInt(25); w++) fresh()],
      ];
      final after = [
        for (final paragraph in before) [...paragraph],
      ];
      for (var edit = 0; edit < 1 + random.nextInt(6); edit++) {
        final p = random.nextInt(after.length);
        final paragraph = after[p];
        switch (random.nextInt(7)) {
          case 0:
            paragraph.insert(random.nextInt(paragraph.length + 1), fresh());
          case 1:
            if (paragraph.length > 2) {
              paragraph.removeAt(random.nextInt(paragraph.length));
            }
          case 2:
            if (paragraph.length > 3) {
              final at = 1 + random.nextInt(paragraph.length - 2);
              after
                ..[p] = paragraph.sublist(0, at)
                ..insert(p + 1, paragraph.sublist(at));
            }
          case 3:
            if (p + 1 < after.length) {
              after
                ..[p] = [...paragraph, ...after[p + 1]]
                ..removeAt(p + 1);
            }
          case 4:
            after.insert(random.nextInt(after.length + 1), [
              for (var w = 0; w < 3 + random.nextInt(10); w++) fresh(),
            ]);
          case 5:
            if (after.length > 1) after.removeAt(p);
          case 6:
            if (p + 1 < after.length) {
              final other = after[p + 1];
              after
                ..[p + 1] = paragraph
                ..[p] = other;
            }
        }
        if (after.isEmpty) after.add([fresh(), fresh()]);
      }
      final oldMd = _markdown(before);
      final newMd = _markdown(after);
      final moves = ChapterMoves.between(oldMd, newMd);
      final oldBlocks = drawnBlocksOf(oldMd);
      final newBlocks = drawnBlocksOf(newMd);
      // Where each word is in the new text: its paragraph and its place.
      final where = <int, (int, int)>{
        for (final (p, paragraph) in after.indexed)
          for (final (w, word) in paragraph.indexed) word.id: (p, w),
      };
      for (var pick = 0; pick < 6; pick++) {
        final p = random.nextInt(before.length);
        final paragraph = before[p];
        final from = random.nextInt(paragraph.length);
        final to = from + 1 + random.nextInt(min(8, paragraph.length - from));
        final passage = paragraph.sublist(from, to);
        final starts = where[passage.first.id];
        var untouched = starts != null;
        for (final (i, word) in passage.indexed) {
          final here = where[word.id];
          untouched =
              untouched &&
              here != null &&
              here.$1 == starts!.$1 &&
              here.$2 == starts.$2 + i;
        }
        checked++;
        final text = passage.map((w) => w.text).join(' ');
        final block = oldBlocks[p];
        final at = block.text.indexOf(text);
        final move = moves.move(
          block.startLine,
          chars: (start: at, end: at + text.length),
          quote: text,
        );
        if (!untouched) continue;
        intact++;
        final reason = 'seed $seed, "$text"\n$oldMd\n---\n$newMd\n$move';
        expect(move.kind, isNot(MoveKind.gone), reason: reason);
        expect(move.kind, isNot(MoveKind.unknown), reason: reason);
        final found = newBlocks.firstWhere(
          (b) => b.startLine == move.line,
          orElse: () => throw StateError(reason),
        );
        final chars = move.chars;
        expect(chars, isNotNull, reason: reason);
        expect(
          found.text.substring(chars!.start, chars.end),
          text,
          reason: reason,
        );
        expect(move.quote, isNull, reason: reason);
      }
    }
    // The generator really exercises both.
    expect(checked, greaterThan(2000));
    expect(intact, greaterThan(800));
  });
}

// A companion note's review (#1524): the first block of its body, above the
// annotations and the highlights, written alone.
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/annotations/annotation_gather.dart';
import 'package:niman/src/annotations/review_block.dart';

const String _head = '---\nannotates: "[[Books/Dune.pdf]]"\n---\n';
const String _annotation =
    '## p. 3\n\n[[Books/Dune.pdf#page=3|p. 3]]\n\nA comment.\n';
const String _highlight =
    '> The spice must flow.\n> — [[Books/Dune.pdf#page=9&highlight=yellow]]\n';

void main() {
  group('the review', () {
    test('is the text above the first annotation', () {
      const note = '$_head\nGreat book.\n\nSecond thought.\n\n$_annotation';
      expect(reviewOf(note), 'Great book.\n\nSecond thought.');
    });

    test('ends where a highlight begins', () {
      const note = '$_head\nGreat book.\n\n$_highlight\n$_annotation';
      expect(reviewOf(note), 'Great book.');
      final range = reviewRange(note);
      expect(note.substring(range.end), startsWith('> The spice'));
    });

    test('is the whole body of a note with only a review', () {
      expect(reviewOf('$_head\nJust this.\n'), 'Just this.');
    });

    test('is empty for a note that opens on its first mark', () {
      expect(reviewOf('$_head\n$_annotation'), isEmpty);
      expect(reviewOf('$_head$_highlight'), isEmpty);
    });

    test('is empty for an empty body and for a head alone', () {
      expect(reviewOf(_head), isEmpty);
      expect(reviewOf('$_head\n\n'), isEmpty);
      expect(reviewOf(''), isEmpty);
    });

    test('may hold headings and links that are no place of a file', () {
      const note =
          '$_head\n## Verdict\n\nSee [[Other note]] and https://a.b/c.\n\n'
          '$_annotation';
      expect(
        reviewOf(note),
        '## Verdict\n\nSee [[Other note]] and https://a.b/c.',
      );
    });

    test('ends where the gathered section begins', () {
      const note =
          '$_head\nMine.\n\n$gatheredStart\n\n## Highlights\n\n'
          '$gatheredEnd\n';
      expect(reviewOf(note), 'Mine.');
    });

    test('is read from a note with no frontmatter too', () {
      expect(reviewOf('Words.\n\n$_annotation'), 'Words.');
    });

    test('keeps its first line indented', () {
      expect(reviewOf('$_head\n\n    code-like\n'), '    code-like');
    });
  });

  group('writing the review', () {
    test('into a note with none, above the annotations', () {
      const note = '$_head\n$_annotation';
      expect(
        withReview(note, 'Loved it.'),
        '$_head\nLoved it.\n\n$_annotation',
      );
    });

    test('into a note with a head and nothing else', () {
      expect(withReview(_head, 'Loved it.'), '$_head\nLoved it.\n');
    });

    test('in place of the one the note has, the rest as it was', () {
      const note = '$_head\nOld.\n\n$_annotation\n$_highlight';
      expect(
        withReview(note, 'New and longer.\n\nTwo paragraphs.'),
        '$_head\nNew and longer.\n\nTwo paragraphs.\n\n'
        '$_annotation\n$_highlight',
      );
    });

    test('the space it sat in is kept', () {
      const note = '$_head\n\n\nOld.\n\n\n\n$_annotation';
      expect(withReview(note, 'New.'), '$_head\n\n\nNew.\n\n\n\n$_annotation');
    });

    test('says what it said: the note is the same bytes', () {
      const note = '---\nannotates: x\n---\nOld.\n$_annotation';
      expect(withReview(note, 'Old.'), same(note));
      expect(withReview(note, '\n\nOld.  \n\n'), same(note));
    });

    test('empty, takes the block away and keeps the annotations', () {
      const note = '$_head\nOld.\n\n$_annotation';
      expect(withReview(note, ''), '$_head\n$_annotation');
      expect(withReview(note, '  \n'), '$_head\n$_annotation');
    });

    test('empty, from a note with only a review, leaves the head', () {
      expect(withReview('$_head\nOld.\n', ''), _head);
    });

    test('empty, on a note with none, changes nothing', () {
      const note = '$_head\n$_annotation';
      expect(withReview(note, ''), same(note));
    });

    test('reads back as it was written', () {
      const note = '$_head\nOld.\n\n$_annotation\n$_highlight';
      for (final review in [
        'New.',
        'Two\n\nparagraphs',
        '## Verdict\n\nFine',
      ]) {
        expect(reviewOf(withReview(note, review)), review);
      }
    });

    test('leaves the marks where they read', () {
      const note = '$_head\n$_annotation\n$_highlight';
      final changed = withReview(note, 'Review.');
      expect(changed, contains(_annotation));
      expect(changed, endsWith(_highlight));
    });
  });
}

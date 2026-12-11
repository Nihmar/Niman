// What a companion note says of its file (#1524): the rating and the day in
// its frontmatter, the review above its marks.
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/annotations/file_verdict.dart';

const String _annotation = '## p. 3\n\n[[Books/Dune.pdf#page=3|p. 3]]\n';

String _note(String frontmatter, [String body = '']) =>
    '---\nannotates: "[[Books/Dune.pdf]]"\n$frontmatter---\n$body';

void main() {
  test('reads the three parts', () {
    final verdict = FileVerdict.parse(
      _note('rating: 4\nfinished: 2026-12-02\n', '\nGreat.\n\n$_annotation'),
    );
    expect(verdict.rating, 4);
    expect(verdict.finished, DateTime(2026, 12, 2));
    expect(verdict.review, 'Great.');
    expect(verdict.isRead, isTrue);
    expect(verdict.isEmpty, isFalse);
  });

  test('a note with none of them says nothing', () {
    expect(FileVerdict.parse(_note('')), FileVerdict.none);
    expect(FileVerdict.parse(_note('', '\n$_annotation')).isEmpty, isTrue);
    expect(FileVerdict.parse('').isEmpty, isTrue);
  });

  test('whole stars from 1 to 5, and nothing else', () {
    for (var stars = 1; stars <= 5; stars++) {
      expect(FileVerdict.parse(_note('rating: $stars\n')).rating, stars);
    }
    for (final value in [
      '0',
      '6',
      '7',
      '-1',
      '4.5',
      '4.0',
      'five',
      '""',
      '"4 stars"',
      '[4, 5]',
      'null',
    ]) {
      expect(
        FileVerdict.parse(_note('rating: $value\n')).rating,
        isNull,
        reason: value,
      );
    }
  });

  test('a rating written as a string of one digit reads', () {
    expect(FileVerdict.parse(_note('rating: "3"\n')).rating, 3);
  });

  test('the day is a date, with or without a time of day', () {
    for (final value in [
      '2026-12-02',
      '"2026-12-02"',
      '2026-12-02T18:30:00',
      '2026-12-02 18:30',
    ]) {
      expect(
        FileVerdict.parse(_note('finished: $value\n')).finished,
        DateTime(2026, 12, 2),
        reason: value,
      );
    }
    for (final value in [
      'soon',
      '2026-13-02',
      '2026-02-31',
      '12/02/2026',
      '2026-12',
      '""',
      '[2026-12-02, 2026-12-03]',
    ]) {
      expect(
        FileVerdict.parse(_note('finished: $value\n')).finished,
        isNull,
        reason: value,
      );
    }
  });

  test('keys are read in any case', () {
    final verdict = FileVerdict.parse(
      _note('Rating: 2\nFinished: 2026-01-05\n'),
    );
    expect(verdict.rating, 2);
    expect(verdict.finished, DateTime(2026, 1, 5));
  });

  test('a block that does not parse says nothing of the frontmatter', () {
    final verdict = FileVerdict.parse(
      '---\nannotates: [unclosed\nrating: 4\n---\n\nStill reviewed.\n',
    );
    expect(verdict.rating, isNull);
    expect(verdict.review, 'Still reviewed.');
  });

  test('the day is spelled as the frontmatter has it', () {
    expect(FileVerdict.dayText(DateTime(2026, 3, 9)), '2026-03-09');
    expect(FileVerdict.dayText(DateTime(7)), '0007-01-01');
    expect(
      FileVerdict.dayOf(DateTime(2026, 3, 9, 23, 59)),
      DateTime(2026, 3, 9),
    );
  });
}

// #1407: how many columns of a monospaced face a table cell takes: a grapheme
// cluster is one column, two when East Asian Wide or Fullwidth, none when it is
// only marks.
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/markdown/table/cell_width.dart';

void main() {
  test('ASCII and Latin text is a column a character', () {
    expect(cellWidth(''), 0);
    expect(cellWidth('abc'), 3);
    expect(cellWidth('Perché così'), 11);
    expect(cellWidth('naïve'), 5);
  });

  test('a base and its combining marks are one column', () {
    expect(cellWidth('e\u0301'), 1);
    expect(cellWidth('a\u0308\u0323'), 1);
    expect(cellWidth('\u0301'), 0, reason: 'marks alone take no room');
    expect(cellWidth('ก\u0E49'), 1);
  });

  test('CJK, Hangul and fullwidth forms are two columns each', () {
    expect(cellWidth('漢字'), 4);
    expect(cellWidth('ひらがな'), 8);
    expect(cellWidth('カタカナ'), 8);
    expect(cellWidth('한글'), 4);
    expect(cellWidth('ＡＢ１'), 6);
    expect(cellWidth('、。'), 4);
    expect(cellWidth('a漢b'), 4);
    expect(cellWidth('𠀀'), 2, reason: 'a character outside the BMP');
  });

  test('halfwidth forms stay one column', () {
    expect(cellWidth('ｱｲｳ'), 3);
    expect(
      cellWidth('ﾊﾟ'),
      1,
      reason: 'a halfwidth kana and its mark: a cluster',
    );
  });

  test('an emoji is two columns, however it is built', () {
    expect(cellWidth('😀'), 2);
    expect(cellWidth('👍🏽'), 2, reason: 'with its skin tone');
    expect(cellWidth('👨\u200D👩\u200D👧'), 2, reason: 'a joined family');
    expect(cellWidth('🇮🇹'), 2, reason: 'a flag');
    expect(cellWidth('❤\uFE0F'), 2, reason: 'a symbol made an emoji');
    expect(cellWidth('❤'), 1, reason: 'the symbol alone');
    expect(cellWidth('a😀b'), 4);
  });

  test('a zero-width space or joiner takes none', () {
    expect(cellWidth('a\u200Bb'), 2);
    expect(cellWidth('\uFEFFa'), 1);
  });

  test('every character is counted: the sum of the clusters', () {
    const cells = ['abc', '漢字', 'e\u0301', '😀', 'ｱ', 'x y'];
    for (final a in cells) {
      for (final b in cells) {
        // A cluster boundary falls between two of these, none joins them.
        expect(cellWidth('$a $b'), cellWidth(a) + 1 + cellWidth(b));
      }
    }
  });
}

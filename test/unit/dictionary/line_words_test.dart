// A scan's line cut into words (#1384): what the chips say, and the word a
// tap along the line falls on.
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/dictionary/line_words.dart';

void main() {
  List<String> split(String text) => [
    for (final word in LineWords.of(text).words) word.text,
  ];

  group('the words', () {
    test('punctuation stays off the chips', () {
      expect(split('Il metallo, versato (ancora) calda: "deve" scorrere.'), [
        'Il',
        'metallo',
        'versato',
        'ancora',
        'calda',
        'deve',
        'scorrere',
      ]);
    });

    test('an apostrophe or an elision stays inside its word', () {
      expect(split("bere un bicchiere d'acqua, dell’acqua"), [
        'bere',
        'un',
        'bicchiere',
        "d'acqua",
        'dell’acqua',
      ]);
      expect(split("l'homme 'quoted' it's"), ["l'homme", 'quoted', "it's"]);
    });

    test('a hyphen inside a word stays; one that ends the line is part of '
        'the word', () {
      expect(split('una porta-lettere e la cam-'), [
        'una',
        'porta-lettere',
        'e',
        'la',
        'cam-',
      ]);
      expect(split('la cam­'), ['la', 'cam­']);
      expect(split('la cam-  '), ['la', 'cam-']);
    });

    test('a dash between words is not a word, nor a hyphen before a '
        'space', () {
      expect(split('uno - due - tre'), ['uno', 'due', 'tre']);
      expect(split('uno -due'), ['uno', 'due']);
    });

    test('whatever the spaces', () {
      expect(split('  uno   due\t tre  '), ['uno', 'due', 'tre']);
      final words = LineWords.of('  uno   due').words;
      expect([words[0].start, words[0].end], [2, 5]);
      expect([words[1].start, words[1].end], [8, 11]);
    });

    test('a number alone is not a word; a word with one is', () {
      expect(split('p. 123 del 1923 mp3 4a'), ['p', 'del', 'mp3', '4a']);
    });

    test('accents, other scripts, and combining marks', () {
      expect(split('Perché già è così…'), ['Perché', 'già', 'è', 'così']);
      expect(split('Привет, мир! Γειά σου'), ['Привет', 'мир', 'Γειά', 'σου']);
      expect(split('Ça va? Straße, Ångström'), [
        'Ça',
        'va',
        'Straße',
        'Ångström',
      ]);
      // e + combining acute.
      expect(split('café noir'), ['café', 'noir']);
      expect(split('हिन्दी भाषा'), ['हिन्दी', 'भाषा']);
    });

    test('Han is a chip a character, kana a chip a run', () {
      expect(split('学习汉语'), ['学', '习', '汉', '语']);
      expect(split('私はカタカナです'), ['私', 'はカタカナです']);
      expect(split('漢字とかな、 ok'), ['漢', '字', 'とかな', 'ok']);
      final words = LineWords.of('a学b').words;
      expect(
        [for (final w in words) (w.text, w.start, w.end)],
        [('a', 0, 1), ('学', 1, 2), ('b', 2, 3)],
      );
    });

    test('characters outside the plane keep their offsets', () {
      final words = LineWords.of('a \u{20000}\u{20001} b').words;
      expect(
        [for (final w in words) (w.text, w.start, w.end)],
        [('a', 0, 1), ('\u{20000}', 2, 4), ('\u{20001}', 4, 6), ('b', 7, 8)],
      );
    });

    test('no words in a line with none', () {
      expect(split(''), isEmpty);
      expect(split('  -- 12 ... '), isEmpty);
      expect(LineWords.of('').indexAt(0.5), isNull);
      expect(LineWords.of('12 .').indexAt(0.5), isNull);
    });
  });

  group('the word under a tap', () {
    const line = 'La staffa si chiude con cura';

    String at(double along, [String text = line]) {
      final words = LineWords.of(text);
      return words.words[words.indexAt(along)!].text;
    }

    test('the start, the middle and the end of the line', () {
      expect(at(0), 'La');
      expect(at(0.02), 'La');
      expect(at(0.5), 'chiude');
      expect(at(1), 'cura');
      expect(at(0.98), 'cura');
    });

    test('a word is found by where it lies along the text', () {
      expect(at(0.18), 'staffa');
      expect(at(0.3), 'staffa');
      expect(at(0.72), 'con');
    });

    test('between two words, the nearer one', () {
      final words = LineWords.of('aaaa bbbb');
      // The gap is the middle; a hair either side picks that side's word.
      expect(words.indexAt(0.47), 0);
      expect(words.indexAt(0.53), 1);
    });

    test('beyond the ends, the first and the last word', () {
      expect(at(-3), 'La');
      expect(at(7), 'cura');
      expect(at(double.nan), 'La');
      expect(at(0, '  -- uno due'), 'uno');
      expect(at(1, 'uno due ...'), 'due');
    });

    test('narrow letters take less of the line than wide ones', () {
      // As many characters on each side of the space, but a good deal less
      // width in the first word: counting characters would put 0.45 in it.
      final words = LineWords.of('illli mwmwm');
      expect(words.indexAt(0.2), 0);
      expect(words.indexAt(0.3), 1);
    });

    test('one word, whatever the tap', () {
      expect(at(0.9, 'staffa'), 'staffa');
      expect(at(0, 'staffa'), 'staffa');
    });

    test('a line in a right-to-left script is read without a crash', () {
      final words = LineWords.of('שלום עולם');
      expect(words.words, hasLength(2));
      expect(words.indexAt(0.1), isNotNull);
      expect(LineWords.of('مرحبا بالعالم').indexAt(0.9), isNotNull);
    });
  });
}

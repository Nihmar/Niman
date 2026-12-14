// The proof #1504 asks for: over the same notes, the Contains search read
// from the vocabulary finds the same notes as the disk scan, for every
// piece the vocabulary path takes — and the places where the two part ways
// are the ones docs/design/search/vocabulary.md names, pinned here.
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/search/index_fold.dart';
import 'package:niman/src/search/search_excerpt.dart';
import 'package:niman/src/search/vocab/contains_expander.dart';
import 'package:niman/src/search/vocab/contains_plan.dart';
import 'package:niman/src/search/vocab/inline_vocabulary.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite;

import 'vocab_fixture_support.dart';

/// A note of every kind a library has: prose, accents, code, numbers, other
/// scripts, Markdown, separators of every sort, and one the reader must
/// slice.
Map<String, String> _notes() => {
  'prose.md':
      'Hello world, this is a plain note about cellular biology. The cell '
      'divides; mitochondria and ribosomes. Bello and jello. HELLO again.',
  'accents.md':
      'Perché la città è bella? Résumé, naïve, café, façade, Ångström, '
      'übermäßig, señor, crème brûlée, coöperate.',
  'code.md':
      'int main() { std::cout << "C++ rocks"; a.b.c = x_y_z; foo-bar, '
      'e-mail: a@b.org https://example.com/path?q=1#frag }',
  'numbers.md':
      'Call 555-0100 or 2024-12-11; v3.14.159, 0x1F, 1e10, abc123def.',
  'cjk.md': '日本語のテキスト 中文文本 한국어 텍스트',
  'scripts.md': 'Привет мир, Ελλάδα, Αθήνα, ¿qué tal?',
  'markdown.md':
      '---\ntitle: Frontmatter Title\ntags: [alpha, beta]\n---\n# Heading\n\n'
      '**bold**, _italic_, `code`, [link](target.md), [[wikilink]]\n- [ ] task',
  'separators.md':
      'hello  world (two spaces), hello\nworld (newline), hello\tworld (tab), '
      'hello, world, hello-world, hello.world, (hello)world',
  'single.md': 'one hello world only',
  'upper.md': 'SHOUTING TEXT IN CAPS AND MiXeD cAsE',
  'letters.md': 'a b c d e f g h i j k l m n o p q r s t u v w x y z 0 1 9',
  'empty.md': '',
  'zebra.md': 'stripes and nothing else',
  // Letters SQLite keeps as they are, which the scan once took for plain.
  'nordic.md': 'Đorđe came from Łódź past Øresund, Ħal Far, ŧ ĸ ŀ ŉ ı.',
  // Letters outside the Latin-1 and Extended-A blocks, as the index folds them.
  'vietnamese.md': 'Tiếng Việt, người Hà Nội, ư ơ ệ ǎ ạ ẹ ọ',
  'long.md':
      '${'lorem ipsum dolor sit amet consectetur ' * 4000}zanzibar '
      '${'adipiscing elit sed do eiusmod tempor ' * 4000}',
};

/// Every substring of [word] between [from] and [to] letters long.
Iterable<String> _substrings(String word, {int from = 1, int to = 5}) sync* {
  final letters = word.runes.map(String.fromCharCode).toList();
  for (var length = from; length <= to && length <= letters.length; length++) {
    for (var at = 0; at + length <= letters.length; at++) {
      yield letters.sublist(at, at + length).join();
    }
  }
}

void main() {
  late VocabFixture lib;
  late sqlite.Database read;
  late ContainsExpander expander;

  Future<void> open(Map<String, String> notes) async {
    lib = await VocabFixture.open();
    addTearDown(lib.close);
    for (final MapEntry(:key, :value) in notes.entries) {
      await lib.addNote(key, value);
    }
    read = lib.openRead();
    addTearDown(read.close);
    expander = ContainsExpander(InlineVocabulary(read));
  }

  Future<ContainsPlan> plan(String piece) => expander.expand(piece).plan;

  group('over a library of every kind of note', () {
    setUp(() => open(_notes()));

    test('the fixture is made of letters both folds treat alike', () {
      // The proof below holds exactly where the disk scan's fold and the
      // index's are the same: see the group on the places they are not.
      for (final MapEntry(:key, :value) in _notes().entries) {
        expect(foldForSearch(value), foldForIndex(value), reason: key);
      }
    });

    test('a piece inside a word finds the notes the disk scan finds', () async {
      const words = [
        'hello',
        'cellular',
        'biology',
        'mitochondria',
        'perche',
        'citta',
        'resume',
        'naive',
        'cafe',
        'facade',
        'angstrom',
        'ubermassig',
        'senor',
        'creme',
        'brulee',
        'cooperate',
        'example',
        'abc123def',
        'frontmatter',
        'wikilink',
        'zanzibar',
        'consectetur',
        'shouting',
        'mixed',
        'bold',
        '日本語のテキスト',
        '한국어',
        'привет',
        'ελλάδα',
        'stripes',
        'zebra',
        'đorđe',
        'tiếng',
        'việt',
        'người',
        'łódź',
        'øresund',
        'ħal',
      ];
      final pieces = {
        for (final word in words) ..._substrings(word, to: 4),
        'Đ',
        'đ',
        'Ł',
        'ł',
        'Ø',
        'ø',
        'dor',
        'lod',
        'oresund',
        'hal',
        'ŧ',
        'ı',
        'ĸ',
        'HELLO',
        'CELL',
        'Résumé',
        'RESUME',
        'abc1',
        'c123',
        '0x1f',
        '1e10',
        'zanzibar',
        'dolor',
        'mixed',
        'MIXED',
        'cAsE',
        for (var c = 0x61; c <= 0x7A; c++) String.fromCharCode(c),
        for (var d = 0; d <= 9; d++) '$d',
      };

      var taken = 0;
      var empty = 0;
      final wrong = <String>[];
      for (final piece in pieces) {
        final answer = await plan(piece);
        if (answer is! ContainsExpansion) continue;
        taken++;
        final found = answer.isEmpty
            ? <String>{}
            : await lib.matching(answer.expression!);
        if (answer.isEmpty) empty++;
        final scanned = await lib.scanning(piece);
        if (found.length != scanned.length || !found.containsAll(scanned)) {
          wrong.add('$piece: vocabulary $found, scan $scanned');
        }
      }

      expect(wrong, isEmpty);
      expect(taken, greaterThan(300), reason: 'the proof is not vacuous');
      expect(empty, greaterThan(0), reason: 'a piece no note holds is proved');
    }, timeout: const Timeout(Duration(minutes: 3)));

    test(
      'a note found only by its title is not found, as by the scan',
      () async {
        final answer = await plan('zebr') as ContainsExpansion;

        expect(await lib.matching(answer.expression!), isEmpty);
        expect(await lib.scanning('zebr'), isEmpty);
      },
    );

    test(
      'a piece the vocabulary declines is a piece it cannot prove',
      () async {
        for (final piece in [
          'C++',
          'a.b',
          'a_b',
          'x_y',
          'foo-bar',
          '555-0100',
          '3.14',
          'q=1',
          'a@b',
          '[[',
          ' hello',
          'hello ',
          'hello  world',
          'hello\nworld',
        ]) {
          expect(await plan(piece), isA<ContainsFallback>(), reason: piece);
        }
      },
    );

    test(
      'a piece across two words finds at least what the scan finds',
      () async {
        for (final piece in [
          'lo wor',
          'ell wor',
          'lo w',
          'hello wor',
          'is a',
          'the cell',
          'e c',
          'ia and',
          'TION',
        ]) {
          final answer = await plan(piece);
          if (answer is! ContainsExpansion) continue;
          final found = answer.isEmpty
              ? <String>{}
              : await lib.matching(answer.expression!);
          expect(
            found.containsAll(await lib.scanning(piece)),
            isTrue,
            reason: piece,
          );
        }
      },
    );

    test('the scan folds the Latin letters as the index folds them', () {
      // U+00C0 to U+017F and the blocks of Latin letters after it.
      for (var c = 0xC0; c <= 0x24F; c++) {
        final letter = String.fromCharCode(c);
        expect(foldForSearch(letter), foldForIndex(letter), reason: letter);
      }
    });

    test(
      '...and the others are the notes that put something else between',
      () async {
        final answer = await plan('lo wor') as ContainsExpansion;

        expect(answer.exact, isFalse);
        // One space between the words: two notes have it.
        expect(await lib.scanning('lo wor'), {'prose.md', 'single.md'});
        // Any separator: `separators.md` holds `hello  world`, `hello\nworld`
        // and the like, and is found as well.
        expect(await lib.matching(answer.expression!), {
          'prose.md',
          'separators.md',
          'single.md',
        });
      },
    );
  });

  group('the letters both treat alike, and the marks only the index drops', () {
    setUp(
      () => open({
        'viet.md': 'Việt Nam',
        'dorde.md': 'Đorđe came',
        'nfc.md': 'un café',
        'nfd.md': 'un café',
      }),
    );

    Future<Set<String>> vocabulary(String piece) async {
      final answer = await plan(piece) as ContainsExpansion;
      return answer.isEmpty ? {} : await lib.matching(answer.expression!);
    }

    test('a letter the index takes for a plain one is found as one', () async {
      expect(await vocabulary('viet'), {'viet.md'});
      expect(await lib.scanning('viet'), {'viet.md'});
    });

    test('a letter SQLite keeps is kept by both: `dor` is not `đor`', () async {
      expect(await vocabulary('dor'), isEmpty);
      expect(await lib.scanning('dor'), isEmpty);
      // Typed as it is, both find it.
      expect(await vocabulary('đor'), {'dorde.md'});
      expect(await lib.scanning('đor'), {'dorde.md'});
    });

    test(
      'a combining mark is dropped by the index, kept by the scan',
      () async {
        // Composed or not, the index reads both notes as `cafe`.
        expect(await vocabulary('cafe'), {'nfc.md', 'nfd.md'});
        expect(await vocabulary('café'), {'nfc.md', 'nfd.md'});
        expect(await vocabulary('café'), {'nfc.md', 'nfd.md'});
        // The scan drops no mark: a decomposed piece finds a decomposed note.
        expect(await lib.scanning('café'), {'nfd.md'});
        expect(await lib.scanning('café'), {'nfc.md'}.union({'nfd.md'}));
      },
    );
  });
}

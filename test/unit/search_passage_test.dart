// The passages under a search result: which stretch of a note wins, how many
// matches the note has, and how far it is read for them.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/search/passage_needle.dart';
import 'package:niman/src/search/passage_reader.dart';
import 'package:niman/src/search/passage_set.dart';
import 'package:path/path.dart' as p;

/// What [needles] find in a note holding [text], read with [cap].
Future<PassageSet?> _read(
  String text,
  List<PassageNeedle> needles, {
  int cap = passageScanCap,
  int limit = 20,
}) async {
  final dir = Directory.systemTemp.createTempSync('niman_passage_');
  addTearDown(() => dir.deleteSync(recursive: true));
  final file = File(p.join(dir.path, 'n.md'))..writeAsStringSync(text);
  return await passagesInFile(file.path, needles, cap: cap, limit: limit);
}

const String _gap = 'lorem ipsum dolor sit amet consectetur adipiscing elit ';

PassageNeedle _prefix(String text) =>
    PassageNeedle(text, mode: PassageMode.prefix);

void main() {
  test('the words together beat a lone word early in the note', () async {
    final text =
        'The first line. ${_gap * 20}The quick fox runs here. ${_gap * 5}'
        'A cat sat near the quick brown fox.';
    final found = await _read(text, prefixNeedlesOf('the fox'));
    expect(found, isNotNull);
    expect(found!.best, contains('<mark>The</mark> quick <mark>fox</mark>'));
    expect(found.best, isNot(contains('first line')));
  });

  test('more of the different words beat more of one', () async {
    final text =
        'cat cat cat cat. ${_gap * 20}the cat and the dog met. ${_gap * 3}';
    final found = await _read(text, prefixNeedlesOf('cat dog'));
    expect(found!.best, contains('<mark>cat</mark> and the <mark>dog</mark>'));
  });

  test(
    'among the same words the denser stretch wins, then the closer',
    () async {
      final text =
          'red then blue. ${_gap * 20}red red blue. ${_gap * 20}'
          'red blue. ${_gap * 3}';
      final found = await _read(text, prefixNeedlesOf('red blue'));
      expect(found!.best, contains('<mark>red</mark> <mark>red</mark>'));
      // Alone, the first one is the answer when nothing sets another apart.
      final alone = await _read('${_gap * 3}red. ${_gap * 20}red. ', [
        const PassageNeedle('red'),
      ]);
      expect(alone!.passages.first, contains('<mark>red</mark>.'));
      expect(alone.passages.first, startsWith('…'));
      expect(alone.count, 2);
    },
  );

  test('a phrase is found across a break, and beats its words apart', () async {
    final text =
        'new things and york. ${_gap * 20}'
        'a trip to New-York in May. ${_gap * 3}';
    final found = await _read(text, [
      const PassageNeedle('new york'),
      const PassageNeedle('new'),
      const PassageNeedle('york'),
    ]);
    expect(found!.best, contains('<mark>New-York</mark> in May'));
    // The phrase and the words in it are one mark, and one match.
    expect(found.count, 3);
  });

  test(
    'a prefix marks the whole word, a word does not start inside one',
    () async {
      const text = 'The artist painted a part of the arts. art';
      final prefix = await _read(text, [_prefix('art')]);
      expect(prefix!.best, contains('<mark>artist</mark>'));
      expect(prefix.best, contains('<mark>arts</mark>'));
      expect(prefix.best, isNot(contains('<mark>part')));
      expect(prefix.count, 3);
      final whole = await _read(text, [const PassageNeedle('art')]);
      expect(whole!.count, 1);
      expect(whole.best, endsWith('<mark>art</mark>'));
    },
  );

  test('only the last word of a phrase may be a prefix', () async {
    final found = await _read('a green-house and a greenhouse', [
      _prefix('green hou'),
    ]);
    expect(found!.count, 1);
    expect(found.best, contains('<mark>green-house</mark>'));
    expect(await _read('greenery house', [_prefix('green house')]), isNull);
  });

  test('contains finds the text inside words', () async {
    final found = await _read('the Piano and the pianola', [
      const PassageNeedle('ANO', mode: PassageMode.contains),
    ]);
    expect(found!.best, 'the Pi<mark>ano</mark> and the pi<mark>ano</mark>la');
    expect(found.count, 2);
  });

  test('case and accents do not matter, the text keeps its own', () async {
    final found = await _read('Perché? Perche no. PERCHÉ', [
      const PassageNeedle('perche'),
    ]);
    expect(found!.count, 3);
    expect(found.best, contains('<mark>Perché</mark>?'));
    expect(found.best, endsWith('<mark>PERCHÉ</mark>'));
  });

  test('a note with nothing found, or unreadable, answers null', () async {
    expect(await _read('nothing', [const PassageNeedle('zzz')]), isNull);
    expect(await _read('nothing', const []), isNull);
    expect(await _read('nothing', [const PassageNeedle('  ')]), isNull);
    expect(
      await passagesInFile(p.join(Directory.systemTemp.path, 'niman_gone.md'), [
        const PassageNeedle('a'),
      ]),
      isNull,
    );
  });

  test(
    'the passages are told apart: best first, the rest in the note',
    () async {
      final text = [
        'beta one alpha.',
        _gap * 20,
        'alpha beta together.',
        _gap * 20,
        'alpha beta alpha beta best.',
        _gap * 20,
        'alpha alone.',
      ].join();
      final found = await _read(text, prefixNeedlesOf('alpha beta'));
      expect(found!.passages.length, 4);
      expect(found.best, contains('best'));
      expect(found.passages[1], contains('<mark>beta</mark> one'));
      expect(found.passages[2], contains('together'));
      expect(found.passages[3], contains('alone'));
      // None repeats another's text.
      final limited = await _read(
        text,
        prefixNeedlesOf('alpha beta'),
        limit: 2,
      );
      expect(limited!.passages.length, 2);
      expect(limited.count, found.count);
    },
  );

  test('the cap: matches are counted to it, and the count says so', () async {
    final text =
        'hit one. ${_gap * 40}hit two. ${_gap * 400}hit three. ${_gap * 3}';
    final found = await _read(text, [const PassageNeedle('hit')], cap: 4000);
    expect(found!.count, 2);
    expect(found.atLeast, isTrue);
    final all = await _read(text, [const PassageNeedle('hit')]);
    expect(all!.count, 3);
    expect(all.atLeast, isFalse);
  });

  test('past the cap with no match, it reads on as the excerpt does', () async {
    final text = '${_gap * 200}the hit is here. ${_gap * 200}hit again.';
    final found = await _read(text, [const PassageNeedle('hit')], cap: 2000);
    expect(found!.best, contains('the <mark>hit</mark> is here'));
    expect(found.atLeast, isTrue);
    // Only a slice was looked at: a number would say nothing.
    expect(found.count, isNull);
    expect(
      await _read(_gap * 300, [const PassageNeedle('hit')], cap: 2000),
      isNull,
    );
  });

  test('a word the cap splits, with no break before it, is whole', () async {
    // 994 characters of path, then the word: the cap, at 1000, is inside it.
    final text = '${'p/' * 497}bananarama and more';
    final found = await _read(text, [
      const PassageNeedle('bananarama'),
    ], cap: 1000);
    expect(found!.count, 1);
    expect(found.best, contains('<mark>bananarama</mark>'));
    // The half of it before the cut is not a word of its own.
    expect(
      await _read(text, [const PassageNeedle('banana')], cap: 1000),
      isNull,
    );
    final prefix = await _read(text, [_prefix('banana')], cap: 1000);
    expect(prefix!.best, contains('<mark>bananarama</mark>'));
  });

  test('a phrase across the cap is found and counted once', () async {
    // `new` ends at 999, the space is at 999 and `york` starts at the cap.
    final text = '${'p/' * 498}new york and then new york again';
    final found = await _read(text, [
      const PassageNeedle('new york'),
    ], cap: 1000);
    expect(found!.count, 1);
    expect(found.atLeast, isTrue);
    expect(found.best, contains('<mark>new york</mark>'));
  });

  test("what starts at the cap is the next slice's, not counted", () async {
    final text = '${'p/' * 500}york ${_gap * 5}';
    final found = await _read(text, [const PassageNeedle('york')], cap: 1000);
    expect(found!.best, contains('<mark>york</mark>'));
    expect(found.count, isNull, reason: 'the first match is past the cap');
    expect(found.atLeast, isTrue);
  });

  test('contains: inside words, folded, marked as the note has them', () async {
    final found = await _read('\u00C9coles, \u00C9COLE, ecole, \u00E9cole', [
      const PassageNeedle('COLE', mode: PassageMode.contains),
    ]);
    expect(found!.count, 4);
    expect(
      found.best,
      '\u00C9<mark>cole</mark>s, \u00C9<mark>COLE</mark>, '
      'e<mark>cole</mark>, \u00E9<mark>cole</mark>',
    );
  });

  test('contains: what is typed is a literal, a space any break', () async {
    const text = 'f(x) and axb, a.b and a.b; foo bar, foo,\nbar foobar';
    Future<PassageSet?> look(String piece) =>
        _read(text, [PassageNeedle(piece, mode: PassageMode.contains)]);
    expect((await look('(x)'))!.count, 1);
    final dot = await look('a.b');
    expect(dot!.count, 2);
    expect(dot.best, isNot(contains('<mark>axb')));
    // As the index finds a piece across words, and never without a break.
    expect((await look('foo bar'))!.count, 2);
    expect(await look('   '), isNull);
  });

  test('contains: the pieces together beat a lone one early', () async {
    final text =
        'pian pian. ${_gap * 20}il pianoforte e il violino. ${_gap * 3}';
    final found = await _read(text, [
      const PassageNeedle('pian', mode: PassageMode.contains),
      const PassageNeedle('lin', mode: PassageMode.contains),
    ]);
    expect(found!.best, contains('<mark>pian</mark>oforte'));
    expect(found.best, contains('vio<mark>lin</mark>o'));
    expect(found.count, 4);
  });

  test('contains: past the cap it is read on, as the contains scan', () async {
    final text = '${_gap * 200}in the middle of unhitched. ${_gap * 50}';
    final found = await _read(text, [
      const PassageNeedle('hit', mode: PassageMode.contains),
    ], cap: 2000);
    expect(found!.best, contains('un<mark>hit</mark>ched'));
    expect(found.count, isNull);
  });

  test('a note read in Latin-1 is read as the index read it', () async {
    final dir = Directory.systemTemp.createTempSync('niman_passage_');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File(p.join(dir.path, 'n.md'))
      ..writeAsBytesSync([...'un caf'.codeUnits, 0xE9, ...' ok'.codeUnits]);
    final found = await passagesInFile(file.path, [
      const PassageNeedle('cafe'),
    ]);
    expect(found!.best, 'un <mark>caf\u00E9</mark> ok');
  });
}

// Where a book's words are divided, by the lists of patterns the app ships:
// every one of them is read, and the words of a few languages are divided as
// their dictionaries have them.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/epub/epub_hyphens.dart';
import 'package:niman/src/markdown/hyphenation/hyphenator.dart';
import 'package:path/path.dart' as p;

void main() {
  final folder = p.join('assets', 'hyphenation');
  Hyphenator of(String list) => Hyphenator.parse(
    File(p.join(folder, 'hyph-$list.tex')).readAsStringSync(),
  );
  String divided(Hyphenator hyphenator, String text) =>
      hyphenator.soften(text).replaceAll(softHyphen, '-');

  test('words are divided as their language divides them', () {
    final italian = of('it');
    expect(divided(italian, 'incomprensibile'), 'in-com-pren-si-bi-le');
    expect(divided(italian, 'Straordinario'), 'Straor-di-na-rio');
    final english = of('en-us');
    expect(divided(english, 'hyphenation'), 'hy-phen-ation');
    expect(divided(english, 'Hyphenation, again.'), 'Hy-phen-ation, again.');
    expect(divided(of('de-1996'), 'Silbentrennung'), 'Sil-ben-tren-nung');
    expect(divided(of('ru'), 'библиотека'), 'биб-лио-те-ка');
  });

  test("a list's own exceptions come before its patterns", () {
    // `\hyphenation{as-so-ciate table ...}`, a word left whole among them.
    final english = of('en-us');
    expect(divided(english, 'associate'), 'as-so-ciate');
    expect(divided(english, 'table'), 'ta-ble');
    expect(divided(english, 'present'), 'present');
  });

  test('a short word, a number and an elision stay whole', () {
    final italian = of('it');
    expect(divided(italian, 'due 1984 a e io'), 'due 1984 a e io');
    for (final apostrophe in ["'", '’']) {
      final word = divided(italian, 'dell${apostrophe}anima');
      expect(word, isNot(contains('-$apostrophe')));
      expect(word, isNot(contains('$apostrophe-')));
      expect(word.replaceAll('-', ''), 'dell${apostrophe}anima');
    }
  });

  test('every list is read, and says whose it is', () {
    final lists = Directory(folder)
        .listSync()
        .whereType<File>()
        .where((file) => file.path.endsWith('.tex'));
    expect(lists, hasLength(32));
    final words = {
      'be': 'бібліятэка', 'bg': 'библиотека', 'el-monoton': 'βιβλιοθήκη', //
      'ru': 'библиотека', 'sh-cyrl': 'библиотека', 'uk': 'бібліотека',
    };
    for (final file in lists) {
      final list = p.basenameWithoutExtension(file.path).substring(5);
      final tex = file.readAsStringSync();
      expect(tex.toLowerCase(), contains('licence:'), reason: list);
      final word = words[list] ?? 'administrationen';
      final divided = Hyphenator.parse(tex).soften(word);
      expect(divided, contains(softHyphen), reason: list);
      expect(divided.replaceAll(softHyphen, ''), word, reason: list);
    }
  });

  test('a language is served by its list, however the book writes it', () {
    for (final tag in ['it', 'it-IT', 'ita', 'EN', 'en-GB', 'eng', 'sr-Latn']) {
      expect(EpubHyphens.serves(tag), isTrue, reason: tag);
    }
    for (final tag in ['ja', 'zh-Hans', 'cs', 'hu', '', 'und', null]) {
      expect(EpubHyphens.serves(tag), isFalse, reason: '$tag');
    }
  });
}

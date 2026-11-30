// The merge of an own edition with the English one (docs/records/
// dictionary.md, "The packs"): a headword is defined from the language's own
// edition when that has it, and from the English edition when only that does.
// Only a lemma falls back; an inflection page leads to its lemma and is no
// entry. The dumps are generated here, shaped to meet each rule once.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import '../../../tool/dictionary_pack/pack_build.dart';
import '../../../tool/dictionary_pack/pack_languages.dart';
import '../../../tool/dictionary_pack/pack_report.dart';
import 'pack_reader.dart';

Map<String, Object?> _english(
  String word,
  List<Map<String, Object?>> senses, {
  List<Map<String, Object?>> forms = const [],
}) => {
  'word': word,
  'lang_code': 'it',
  'lang': 'Italian',
  'pos': 'noun',
  'forms': forms,
  'senses': senses,
};

Map<String, Object?> _sense(String gloss, {String? formOf, String? altOf}) => {
  'glosses': [gloss],
  if (formOf != null) ...{
    'tags': ['form-of'],
    'form_of': [
      {'word': formOf},
    ],
  },
  if (altOf != null) ...{
    'tags': ['alt-of'],
    'alt_of': [
      {'word': altOf},
    ],
  },
};

void main() {
  late Directory dir;
  late PackReport report;
  late TestPack pack;

  setUpAll(() async {
    dir = Directory.systemTemp.createTempSync('niman_fallback');
    final english = File(p.join(dir.path, 'en.jsonl'))
      ..writeAsStringSync(
        [
          // Only the English edition has it: a lemma, which falls back.
          _english(
            'gatto',
            [_sense('cat')],
            forms: [
              {
                'form': 'gatti',
                'tags': ['plural'],
              },
            ],
          ),
          // Its inflection page: no entry, only a way to the lemma.
          _english('gatti', [_sense('plural of gatto', formOf: 'gatto')]),
          // Both editions have it: the own edition wins.
          _english('cane', [_sense('dog'), _sense('a hammer of a gun')]),
          // An inflection page whose lemma is in neither edition.
          _english('mangiata', [
            _sense('past of mangiare', formOf: 'mangiare'),
          ]),
          // A lemma with a sense that is a form of another: still a lemma.
          _english('corsa', [
            _sense('run'),
            _sense('feminine of corso', formOf: 'corso'),
          ]),
          // An alternative spelling is a form too.
          _english('ala', [_sense('wing')]),
          _english('ali', [_sense('alternative form of ala', altOf: 'ala')]),
        ].map(jsonEncode).join('\n'),
      );
    final own = File(p.join(dir.path, 'it.jsonl'))
      ..writeAsStringSync(
        jsonEncode({
          'word': 'cane',
          'lang_code': 'it',
          'lang': 'Italiano',
          'pos': 'noun',
          'senses': [
            {
              'glosses': ['Mammifero domestico.'],
            },
          ],
        }),
      );
    final reports = await buildPacks(
      BuildOptions(
        outDir: Directory(p.join(dir.path, 'out')),
        workDir: Directory(p.join(dir.path, 'work')),
        languages: [packLanguageFor('it')!],
        date: '2026-11-30',
        englishEdition: english,
        ownEditions: {'it': own},
        memoryBytes: 1 << 10,
        dictzip: false,
      ),
      (_) {},
    );
    report = reports.single;
    pack = TestPack.read(
      Directory(p.join(dir.path, 'out', 'niman-it')),
      'niman-it',
    );
  });

  tearDownAll(() => dir.deleteSync(recursive: true));

  test('the own edition wins; the English lemmas it lacks come in', () {
    expect(pack.idx.map((e) => e.word), ['ala', 'cane', 'corsa', 'gatto']);
    expect(pack.html('cane'), contains('Mammifero domestico.'));
    expect(pack.html('cane'), isNot(contains('dog')));
    expect(pack.html('cane'), isNot(contains('data-definitions')));
    expect(
      pack.html('gatto'),
      startsWith('<div class="entry" data-definitions="en"><h1>gatto</h1>'),
    );
    expect(pack.html('gatto'), contains('cat'));
  });

  test('a lemma with a sense that is a form of another falls back whole', () {
    final html = pack.html('corsa');
    expect(html, startsWith('<div class="entry" data-definitions="en">'));
    expect(html, contains('run'));
    expect(html, contains('<p class="form-of"'));
    expect(html, contains('>corso</p>'));
  });

  test('an English inflection page is no entry, and leads to its lemma', () {
    expect(pack.find('gatti'), isNull);
    expect(pack.lemmasOf('gatti'), ['gatto']);
    expect(pack.find('ali'), isNull);
    expect(pack.lemmasOf('ali'), ['ala']);
  });

  test('a page whose lemma is in neither edition is nowhere', () {
    expect(pack.find('mangiata'), isNull);
    expect(pack.find('mangiare'), isNull);
    expect(pack.lemmasOf('mangiata'), isEmpty);
  });

  test('the .ifo names the fallback language', () {
    expect(pack.ifo['definitions'], 'it');
    expect(pack.ifo['fallback'], 'en');
  });

  test('the report counts the own and the fallback entries, and coverage', () {
    final c = report.comparison!;
    expect(report.headwords, 4);
    expect(c.fallbackHeadwords, 3);
    expect(report.headwords - c.fallbackHeadwords, 1);
    // The English lemmas: gatto, cane, corsa, ala. Not the pages gatti,
    // mangiata and ali.
    expect(c.englishLemmas, 4);
    expect(c.mergedLemmas, 4);
    expect(c.mergedCoverage, 1);
    expect(c.coverage, closeTo(1 / 7, 1e-9));
    expect(report.summary(), contains('fallback from english 3'));
    expect(report.toJson()['english'], containsPair('ownHeadwords', 1));
  });
}

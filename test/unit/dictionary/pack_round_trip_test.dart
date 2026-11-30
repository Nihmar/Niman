// The two halves of the pack format meet here (docs/records/dictionary.md,
// "The pack format, version 1"): packs the pipeline builds from a
// wiktextract sample are looked up by the engine the app ships. Each side
// is tested against the contract on its own; this is what catches the two
// reading it differently.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/dictionary/dictionary_result.dart';
import 'package:niman/src/dictionary/dictionary_service.dart';
import 'package:path/path.dart' as p;

import '../../../tool/dictionary_pack/pack_build.dart';
import '../../../tool/dictionary_pack/pack_languages.dart';

final String _samples = p.join('test', 'fixtures', 'dictionary', 'wiktextract');

File _gzipped(Directory dir, String name) =>
    File(p.join(dir.path, '$name.jsonl.gz'))..writeAsBytesSync(
      gzip.encode(
        File(p.join(_samples, '$name-sample.jsonl')).readAsBytesSync(),
      ),
    );

void main() {
  late Directory dir;
  late DictionaryService service;

  setUpAll(() async {
    dir = Directory.systemTemp.createTempSync('niman_pack_round_trip');
    await buildPacks(
      BuildOptions(
        outDir: Directory(p.join(dir.path, 'packs')),
        workDir: Directory(p.join(dir.path, 'work')),
        languages: [
          for (final code in ['it', 'en', 'hr']) packLanguageFor(code)!,
        ],
        date: '2026-11-27',
        englishEdition: _gzipped(dir, 'en'),
        ownEditions: {'it': _gzipped(dir, 'it')},
        memoryBytes: 1 << 10,
      ),
      (_) {},
    );
    service = DictionaryService(directory: p.join(dir.path, 'packs'));
  });

  tearDownAll(() async {
    await service.dispose();
    dir.deleteSync(recursive: true);
  });

  test('the built packs are installed, each for its languages', () async {
    final packs = await service.installedPacks();
    expect(
      {for (final pack in packs) pack.id: pack.isAvailable},
      {'niman-it': true, 'niman-en': true, 'niman-sh': true},
    );
    expect((await service.packFor('sr'))?.id, 'niman-sh');
    expect((await service.packFor('bs'))?.id, 'niman-sh');
  });

  test(
    'an inflected form reaches its lemma, and says which form it was',
    () async {
      final result = await service.lookUp('caminetti', 'it');
      expect(result.outcome, DictionaryOutcome.found);
      final entry = result.entries.first;
      expect(entry.headword, 'caminetto');
      expect(entry.foundForm?.text, 'caminetti');
      expect(entry.foundForm?.tags, contains('plural'));
      expect(entry.credit.license, contains('CC BY-SA 4.0'));
    },
  );

  test('a form that is also a headword finds both, headword first', () async {
    // *Amo* is a noun (a fish-hook) and the first person of *amare*.
    final result = await service.lookUp('amo', 'it');
    expect(result.entries.map((e) => e.headword).toList(), ['amo', 'amare']);
  });

  test('a word only the English sample has is found, in English, marked, '
      'and the own edition words are not', () async {
    final result = await service.lookUp('ancorare', 'it');
    expect(result.outcome, DictionaryOutcome.found);
    final entry = result.entries.single;
    expect(entry.headword, 'ancorare');
    expect(entry.definitions, 'en');
    expect(entry.isFallback, isTrue);
    expect(entry.credit.definitions, 'it');
    expect(entry.sections.single.senses.single.text, 'to anchor');
    // Its forms reach it, and say so.
    final form = await service.lookUp('ancoro', 'it');
    expect(form.entries.first.headword, 'ancorare');
    expect(form.entries.first.isFallback, isTrue);
    expect(form.entries.first.foundForm?.tags, contains('present'));
    // An entry of the own edition is in its language, with no mark.
    final own = (await service.lookUp('caminetto', 'it')).entries.single;
    expect(own.definitions, 'it');
    expect(own.isFallback, isFalse);
  });

  test('a multi-word headword is found whole, from a selection', () async {
    final result = await service.lookUp('«a priori»', 'it');
    expect(result.entries.first.headword, 'a priori');
  });

  test('case keeps Polish and polish apart', () async {
    expect(
      (await service.lookUp('Polish', 'en')).entries.first.headword,
      'Polish',
    );
    expect(
      (await service.lookUp('polish', 'en')).entries.first.headword,
      'polish',
    );
  });

  test('a Cyrillic headword is reached from its Latin spelling', () async {
    final result = await service.lookUp('ljubav', 'hr');
    expect(result.entries.first.headword, 'љубав');
  });

  test('a word no pack has is not found, with no error', () async {
    final result = await service.lookUp('sbrindellato', 'it');
    expect(result.outcome, DictionaryOutcome.notFound);
  });

  group('a form the entry does not list', () {
    late Directory finnish;
    late DictionaryService packs;

    Map<String, Object?> verb(
      String word,
      List<Map<String, Object?>> forms,
      Map<String, Object?> sense,
    ) => {
      'word': word,
      'lang_code': 'fi',
      'lang': 'Finnish',
      'pos': 'verb',
      'forms': forms,
      'senses': [sense],
    };

    setUpAll(() async {
      finnish = Directory.systemTemp.createTempSync('niman_pack_forms');
      final dump = File(p.join(finnish.path, 'en.jsonl'))
        ..writeAsStringSync(
          [
            verb(
              'puhua',
              [
                {
                  'form': 'puhunut',
                  'tags': ['participle', 'past'],
                },
                for (var i = 0; i < 20; i++)
                  {
                    'form': 'puhu$i',
                    'tags': ['first-person', 'singular', 'present'],
                  },
                {
                  'form': 'puhut',
                  'tags': ['second-person', 'singular', 'present'],
                },
                {
                  'form': 'puhuttaisiin',
                  'tags': ['passive', 'conditional', 'present'],
                },
              ],
              {
                'glosses': ['to speak'],
              },
            ),
            // The form's own entry, naming the lemma.
            verb('puhut', [], {
              'glosses': ['second-person singular present of puhua'],
              'tags': ['form-of', 'second-person', 'singular', 'present'],
              'form_of': [
                {'word': 'puhua'},
              ],
            }),
          ].map(jsonEncode).join('\n'),
        );
      await buildPacks(
        BuildOptions(
          outDir: Directory(p.join(finnish.path, 'packs')),
          workDir: Directory(p.join(finnish.path, 'work')),
          languages: [packLanguageFor('fi')!],
          date: '2026-11-30',
          englishEdition: dump,
        ),
        (_) {},
      );
      packs = DictionaryService(directory: p.join(finnish.path, 'packs'));
    });

    tearDownAll(() async {
      await packs.dispose();
      finnish.deleteSync(recursive: true);
    });

    test('the entry lists a few forms, and the principal ones', () async {
      final entry = (await packs.lookUp('puhua', 'fi')).entries.single;
      expect(entry.forms, hasLength(12));
      expect(entry.forms.first.text, 'puhunut');
      expect(entry.forms.map((f) => f.text), isNot(contains('puhuttaisiin')));
    });

    test('a listed form says its tags', () async {
      final entry = (await packs.lookUp('puhunut', 'fi')).entries.single;
      expect(entry.headword, 'puhua');
      expect(entry.foundForm?.text, 'puhunut');
      expect(entry.foundForm?.tags, ['participle', 'past']);
    });

    test('a form with an entry of its own is read there, and that entry '
        'says what form it is of the lemma', () async {
      final result = await packs.lookUp('puhut', 'fi');
      final entry = result.entries.single;
      expect(entry.headword, 'puhut');
      expect(entry.foundForm, isNull);
      expect(entry.sections.single.formOf.single.text, 'puhua');
      expect(entry.sections.single.formOf.single.tags, [
        'second-person',
        'singular',
        'present',
      ]);
    });

    test('a form with neither is still found, as "from the form"', () async {
      final result = await packs.lookUp('puhuttaisiin', 'fi');
      final entry = result.entries.single;
      expect(entry.headword, 'puhua');
      expect(entry.foundForm?.text, 'puhuttaisiin');
      expect(entry.foundForm?.tags, isEmpty);
    });
  });
}

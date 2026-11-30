// The first real run died on a `.dict` of 2.6 GB for Finnish: every entry
// carried the headword's whole inflection table. The dumps cannot be had in
// a test, so a stress fixture of the same shape is generated: headwords with
// hundreds of forms each, every form with a long tag list.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import '../../../tool/dictionary_pack/largest_entries.dart';
import '../../../tool/dictionary_pack/pack_build.dart';
import '../../../tool/dictionary_pack/pack_languages.dart';
import '../../../tool/dictionary_pack/pack_report.dart';
import '../../../tool/dictionary_pack/principal_forms.dart';
import 'pack_reader.dart';

const List<String> _finnishCases = [
  'nominative',
  'genitive',
  'partitive',
  'accusative',
  'inessive',
  'elative',
  'illative',
  'adessive',
  'ablative',
  'allative',
  'essive',
  'translative',
  'instructive',
  'abessive',
  'comitative',
];

const List<List<String>> _possessives = [
  <String>[],
  ['first-person', 'singular', 'possessive'],
  ['second-person', 'singular', 'possessive'],
  ['third-person', 'possessive'],
  ['first-person', 'plural', 'possessive'],
  ['second-person', 'plural', 'possessive'],
  ['third-person', 'plural', 'possessive'],
  ['clitic'],
  ['enclitic'],
  ['second-person', 'singular', 'possessive', 'clitic'],
];

const List<String> _basqueCases = [
  'absolutive',
  'ergative',
  'dative',
  'genitive',
  'locative',
  'ablative',
  'allative',
  'instrumental',
  'comitative',
  'partitive',
  'prolative',
  'destinative',
];

const List<List<String>> _basqueNumbers = [
  ['indefinite'],
  ['definite', 'singular'],
  ['definite', 'plural'],
  ['definite', 'proximal', 'singular'],
];

/// An English-edition-like dump: [finnish] Finnish headwords with 200-odd
/// forms each, and [basque] Basque ones, one JSON object a line.
void _writeDump(File file, {required int finnish, required int basque}) {
  final out = StringBuffer();
  Map<String, Object?> entry(
    String word,
    String code,
    String lang,
    List<Map<String, Object?>> forms,
  ) => {
    'word': word,
    'lang_code': code,
    'lang': lang,
    'pos': 'noun',
    'forms': forms,
    'senses': [
      {
        'glosses': ['the meaning of $word'],
      },
    ],
  };
  for (var i = 0; i < finnish; i++) {
    final word = 'talo$i';
    final forms = <Map<String, Object?>>[
      {
        'form': 'table-tags',
        'tags': ['table-tags'],
      },
    ];
    for (final number in ['singular', 'plural']) {
      for (final grammatical in _finnishCases) {
        for (final (k, possessive) in _possessives.indexed) {
          forms.add({
            'form': '$word-${grammatical.substring(0, 3)}${number[0]}$k',
            'tags': [grammatical, number, ...possessive],
          });
        }
      }
    }
    out.writeln(jsonEncode(entry(word, 'fi', 'Finnish', forms)));
  }
  for (var i = 0; i < basque; i++) {
    final word = 'etxe$i';
    final forms = <Map<String, Object?>>[];
    for (final grammatical in _basqueCases) {
      for (final (n, number) in _basqueNumbers.indexed) {
        for (var k = 0; k < 4; k++) {
          forms.add({
            'form': '$word-${grammatical.substring(0, 3)}$n$k',
            'tags': [
              grammatical,
              ...number,
              if (k > 0) ...['allocutive', 'masculine', 'singular'],
            ],
          });
        }
      }
    }
    out.writeln(jsonEncode(entry(word, 'eu', 'Basque', forms)));
  }
  file.writeAsStringSync(out.toString());
}

void main() {
  late Directory dir;

  setUpAll(() => dir = Directory.systemTemp.createTempSync('niman_stress'));
  tearDownAll(() {
    // A build that stopped leaves its spill files open, which Windows will
    // not delete under it.
    try {
      dir.deleteSync(recursive: true);
    } on FileSystemException {
      // The temp folder is cleaned by the system in time.
    }
  });

  group('a highly inflected language', () {
    const finnish = 1500;
    const basque = 800;
    late Map<String, PackReport> reports;

    setUpAll(() async {
      final dump = File(p.join(dir.path, 'en.jsonl'));
      _writeDump(dump, finnish: finnish, basque: basque);
      reports = {
        for (final r in await buildPacks(
          BuildOptions(
            outDir: Directory(p.join(dir.path, 'out')),
            workDir: Directory(p.join(dir.path, 'work')),
            languages: [packLanguageFor('fi')!, packLanguageFor('eu')!],
            date: '2026-11-30',
            englishEdition: dump,
            memoryBytes: 8 << 20,
            dictzip: false,
          ),
          (_) {},
        ))
          r.id: r,
      };
    });

    TestPack readPack(String id) =>
        TestPack.read(Directory(p.join(dir.path, 'out', id)), id);

    test('an entry lists a dozen forms and stays small', () {
      for (final report in reports.values) {
        final bytes = report.fileSizes['dict']!;
        // The sizes are the measure: printed, so a run shows them.
        // ignore: avoid_print
        print(
          '${report.id}: ${report.headwords} headwords, '
          '${report.formsListed} listed, ${report.synRecords} in .syn, '
          '.dict $bytes bytes (mean ${report.entryBytesMean.round()}, '
          'max ${report.entryBytesMax}), .syn '
          '${report.fileSizes['syn']} bytes',
        );
        expect(report.entryBytesMean, lessThan(1024), reason: report.id);
        expect(report.formsListed, lessThanOrEqualTo(report.headwords * 12));
        expect(report.entryBytesMax, lessThan(2048), reason: report.id);
      }
    });

    test('the .syn keeps every form but the suffixed and clitic ones', () {
      final fi = readPack('niman-fi');
      final eu = readPack('niman-eu');
      // Per headword: 2 numbers x 15 cases, with no possessive and no clitic.
      expect(fi.syn, hasLength(finnish * 2 * 15));
      expect(reports['niman-fi']!.synRecords, fi.syn.length);
      expect(eu.syn, hasLength(basque * 12 * 4 * 4));
      expect(fi.lemmasOf('talo7-elas0'), ['talo7']);
      expect(fi.lemmasOf('talo7-elap0'), ['talo7']);
      expect(eu.lemmasOf('etxe9-pro33'), ['etxe9']);
      // Every possessive (1 to 6) and clitic (7 to 9) variant is gone, from
      // the .syn and from the entry.
      for (var k = 1; k < _possessives.length; k++) {
        expect(fi.lemmasOf('talo7-elas$k'), isEmpty, reason: '$k');
      }
      expect(fi.html('talo7'), isNot(contains('possessive')));
      expect(fi.html('talo7'), isNot(contains('clitic')));
    });

    test('the report counts the forms left out, by reason', () {
      final fi = reports['niman-fi']!;
      // Per headword: 2 numbers x 15 cases x (6 possessive, 3 clitic).
      expect(fi.formsLeftOut, {
        'possessive suffix': finnish * 30 * 6,
        'clitic': finnish * 30 * 3,
      });
      expect(fi.summary(), contains('forms left out'));
      expect(fi.toJson()['formsLeftOut'], fi.formsLeftOut);
      expect(reports['niman-eu']!.formsLeftOut, isEmpty);
    });

    test('the entry lists the principal forms first', () {
      final html = readPack('niman-fi').html('talo7');
      expect(RegExp('<span data-tags').allMatches(html).length, maxListedForms);
      expect(html, contains('<span data-tags="nominative plural">'));
      expect(html, contains('<span data-tags="genitive singular">'));
      expect(html, contains('<span data-tags="genitive plural">'));
      // A form deep in the table is found, but not drawn.
      expect(html, isNot(contains('talo7-elap0')));
    });

    test('the report names the largest entries', () {
      final report = reports['niman-fi']!;
      expect(report.largestEntries, hasLength(5));
      expect(report.largestEntries.first.bytes, report.entryBytesMax);
      expect(report.summary(), contains('largest entries'));
      expect(report.summary(), contains('.syn records'));
      expect(report.toJson()['largestEntries'], isA<List<Object?>>());
    });
  });

  group('a pack past what dictzip holds', () {
    test('stops with the pack, its size and its largest entries named', () {
      final dump = File(p.join(dir.path, 'small.jsonl'));
      _writeDump(dump, finnish: 40, basque: 0);
      Future<void> build() async {
        await buildPacks(
          BuildOptions(
            outDir: Directory(p.join(dir.path, 'small-out')),
            workDir: Directory(p.join(dir.path, 'small-work')),
            languages: [packLanguageFor('fi')!],
            date: '2026-11-30',
            englishEdition: dump,
            dictLimit: 5000,
          ),
          (_) {},
        );
      }

      expect(
        build,
        throwsA(
          isA<PackTooLarge>()
              .having((e) => e.id, 'id', 'niman-fi')
              .having((e) => e.bytes, 'bytes', greaterThan(5000))
              .having(
                (e) => e.toString(),
                'message',
                allOf(contains('niman-fi.dict'), contains('talo')),
              ),
        ),
      );
    });
  });
}

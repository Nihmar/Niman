// Holds each Snowball stemmer to the project's official vocabularies: every
// word of `voc.txt` against its stem in `output.txt`. The committed subset is
// every fifth line, and must agree on all of it; `NIMAN_SNOWBALL_DATA=<dir>`
// runs the whole files instead (a folder with one folder per language).
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/search/tokens/snowball_english.dart';
import 'package:niman/src/search/tokens/snowball_french.dart';
import 'package:niman/src/search/tokens/snowball_german.dart';
import 'package:niman/src/search/tokens/snowball_italian.dart';
import 'package:niman/src/search/tokens/snowball_portuguese.dart';
import 'package:niman/src/search/tokens/snowball_spanish.dart';
import 'package:niman/src/search/tokens/word_stemmer.dart';
import 'package:path/path.dart' as p;

final Map<String, WordStemmer Function()> _stemmers = {
  'english': SnowballEnglish.new,
  'french': SnowballFrench.new,
  'german': SnowballGerman.new,
  'italian': SnowballItalian.new,
  'portuguese': SnowballPortuguese.new,
  'spanish': SnowballSpanish.new,
};

List<String> _lines(String path) =>
    File(path).readAsLinesSync().map((l) => l.trimRight()).toList();

void main() {
  final full = Platform.environment['NIMAN_SNOWBALL_DATA'];
  final root = full ?? p.join('test', 'fixtures', 'snowball');
  final only = Platform.environment['NIMAN_SNOWBALL_ONLY'];

  for (final MapEntry(key: language, value: make) in _stemmers.entries) {
    if (only != null && only != language) continue;
    test('$language agrees with its official vocabulary', () {
      final words = _lines(p.join(root, language, 'voc.txt'));
      final stems = _lines(p.join(root, language, 'output.txt'));
      expect(words.length, stems.length);
      final stemmer = make();
      final wrong = <String>[];
      for (var i = 0; i < words.length; i++) {
        final got = stemmer.stem(words[i]);
        if (got != stems[i]) wrong.add('${words[i]}: $got, want ${stems[i]}');
      }
      final pct = 100 * (words.length - wrong.length) / words.length;
      // The agreement is the result of the run, and a test prints it.
      // ignore: avoid_print
      print(
        '$language: ${words.length - wrong.length}/${words.length} '
        '(${pct.toStringAsFixed(3)}%)',
      );
      if (full != null) {
        File(
          p.join(
            Platform.environment['TEMP'] ?? '.',
            'niman',
            'i1507',
            '$language.diff.txt',
          ),
        ).writeAsStringSync(wrong.join('\n'));
      }
      expect(wrong.take(40), isEmpty);
    });
  }
}

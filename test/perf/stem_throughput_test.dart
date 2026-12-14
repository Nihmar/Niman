// What stemming a note's words costs at indexing time (#1508): the words of
// a synthetic text tokenized, and tokenized and stemmed, per language, as MB
// of text a second, and what that makes of the 247 MB stress note.
//
// The text is made here from the committed Snowball vocabularies: words
// drawn with a Zipf-like frequency (a few common, a long tail), spaces and
// sentence ends between them. Nothing is committed.
//
// Same shape as the other benchmarks in this repository: the numbers are
// printed, a **backstop** is asserted on any host, and the design's ceiling
// is asserted only by a run that asks for it —
// `NIMAN_PERF=1 flutter test test/perf/stem_throughput_test.dart`.
//
// The design's ceiling: a stemmed column must not make indexing the 247 MB
// note more than 60 s slower on the reference host, so a stemmer has to run
// at 4 MB/s or better; a phone is several times slower, and the note is
// read and indexed off the UI isolate either way. The backstop is a tenth
// of that, for a shared runner.
// ignore_for_file: avoid_print
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/search/tokens/stem_language.dart';
import 'package:niman/src/search/tokens/stemmed_tokens.dart';
import 'package:niman/src/search/tokens/unicode61_tokens.dart';
import 'package:path/path.dart' as p;

/// Whether this run is the one that holds the design's ceilings.
final bool _referenceHost = Platform.environment['NIMAN_PERF'] == '1';

/// The size of the text each language is timed on.
const int _textBytes = 8 * 1024 * 1024;

/// The stress note of the design rules, in MB.
const double _stressMb = 247;

/// A text of about [_textBytes] bytes of [language]'s words.
String _text(StemLanguage language) {
  final file = File(
    p.join('test', 'fixtures', 'snowball', language.name, 'voc.txt'),
  );
  final words = file.readAsLinesSync().where((w) => !w.contains("'")).toList()
    ..shuffle(Random(1508));
  final random = Random(language.index);
  final out = StringBuffer();
  var size = 0;
  while (size < _textBytes) {
    // Rank r with probability ~ 1/r: the log-uniform draw.
    final rank = exp(random.nextDouble() * log(words.length)).floor() - 1;
    final word = words[rank.clamp(0, words.length - 1)];
    out.write(word);
    size += word.length + 1;
    out.write(random.nextInt(12) == 0 ? '. ' : ' ');
  }
  return out.toString();
}

void main() {
  test('stemming speed, per language', () {
    final lines = <String>[];
    for (final language in StemLanguage.values) {
      final text = _text(language);
      final mb = text.length / (1024 * 1024);
      final stemmer = language.createStemmer();

      var words = 0;
      final tokenWatch = Stopwatch()..start();
      forEachToken(text, (_) => words++);
      tokenWatch.stop();

      var stems = 0;
      final stemWatch = Stopwatch()..start();
      forEachStem(text, stemmer, (_) => stems++);
      stemWatch.stop();

      final tokenSpeed = mb / (tokenWatch.elapsedMicroseconds / 1e6);
      final stemSpeed = mb / (stemWatch.elapsedMicroseconds / 1e6);
      final stressSeconds = _stressMb / stemSpeed;
      lines.add(
        '${language.name.padRight(10)} ${mb.toStringAsFixed(1)} MB, '
        '$words words: tokens ${tokenSpeed.toStringAsFixed(1)} MB/s, '
        'tokens + stems ${stemSpeed.toStringAsFixed(1)} MB/s '
        '(${(words / (stemWatch.elapsedMicroseconds / 1e6) / 1e6).toStringAsFixed(2)} M words/s), '
        '247 MB in ${stressSeconds.toStringAsFixed(0)} s',
      );
      expect(stems, words);
      expect(stemSpeed, greaterThan(0.4), reason: 'the backstop, any host');
      if (_referenceHost) {
        expect(stemSpeed, greaterThan(4), reason: 'the design ceiling');
      }
    }
    lines.forEach(print);
  }, timeout: const Timeout(Duration(minutes: 5)));
}

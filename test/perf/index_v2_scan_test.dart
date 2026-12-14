// What the phase-2 index costs in a real scan (#1507): a library of notes
// written to disk — Italian prose with a title, aliases, tags and headings —
// scanned into an index file by the indexer, the way a first open does it,
// with the time of the scan and the size of the file printed.
//
// The notes are made here from the committed Snowball vocabulary and the
// commonest Italian words, the way `index_v2_size_test.dart` does, about
// 2 KB each. `NIMAN_SCAN_NOTES` sets how many (2000 by default; a library of
// a million is that scan times 500, and the numbers are read as rates).
//
// Same shape as the other benchmarks: the numbers are printed, a backstop is
// asserted on any host, and the design's ceiling only on a run that asks for
// it — `NIMAN_PERF=1`.
// ignore_for_file: avoid_print
@Timeout(Duration(minutes: 30))
library;

import 'dart:io';
import 'dart:math';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/db/indexer.dart';
import 'package:niman/src/search/tokens/stem_language.dart';
import 'package:path/path.dart' as p;

final bool _referenceHost = Platform.environment['NIMAN_PERF'] == '1';

final int _notes =
    int.tryParse(Platform.environment['NIMAN_SCAN_NOTES'] ?? '') ?? 2000;

const int _wordsPerNote = 330;

const List<String> _functionWords = [
  'di', 'e', 'il', 'la', 'che', 'in', 'un', 'a', 'per', 'è', 'non', 'una', //
  'le', 'si', 'con', 'i', 'da', 'del', 'come', 'più', 'ma', 'al', 'lo', //
  'se', 'su', 'anche', 'gli', 'o', 'nel', 'della', 'sono', 'ha', 'dei', //
  'alla', 'ci', 'questo', 'quando', 'tra', 'ne', 'dove', 'poi', 'mi', //
  'già', 'solo', 'tutto', 'ogni', 'molto', 'dopo', 'essere', 'fare', //
];

String _words(Random random, List<String> words, int count) {
  final out = StringBuffer();
  for (var i = 0; i < count; i++) {
    final pool = random.nextDouble() < 0.4 ? _functionWords : words;
    final rank = exp(random.nextDouble() * log(pool.length)).floor() - 1;
    out
      ..write(pool[rank.clamp(0, pool.length - 1)])
      ..write(random.nextInt(14) == 0 ? '. ' : ' ');
  }
  return out.toString().trim();
}

/// Whether the notes are Chinese-like text (`NIMAN_SCAN_TEXT=cjk`): words of
/// two to four characters of a 3000-character alphabet, Zipf-like, written
/// with no space between them, in sentences ended by `。` (#1509).
final bool _cjk = Platform.environment['NIMAN_SCAN_TEXT'] == 'cjk';

/// Writes [count] CJK notes of about 1100 characters under [root]; answers
/// the bytes written.
int _writeCjk(Directory root, int count) {
  final random = Random(1509);
  final alphabet = [
    for (var c = 0x4E00; c < 0x4E00 + 3000; c++) String.fromCharCode(c),
  ];
  String char() =>
      alphabet[exp(random.nextDouble() * log(alphabet.length)).floor() - 1];
  final lexicon = [
    for (var i = 0; i < 20000; i++)
      [for (var k = 0; k < 2 + random.nextInt(3); k++) char()].join(),
  ];
  String sentence() {
    final out = StringBuffer();
    final length = 6 + random.nextInt(14);
    for (var i = 0; i < length; i++) {
      final rank = exp(random.nextDouble() * log(lexicon.length)).floor() - 1;
      out.write(lexicon[rank.clamp(0, lexicon.length - 1)]);
    }
    return out.toString();
  }

  var bytes = 0;
  for (var i = 0; i < count; i++) {
    final folder = Directory(p.join(root.path, 'f${i ~/ 100}'))
      ..createSync(recursive: true);
    final text = StringBuffer('---\n')
      ..writeln('title: ${sentence()}')
      ..writeln('tags: [${lexicon[random.nextInt(500)]}]')
      ..writeln('---')
      ..writeln('# ${sentence()}')
      ..writeln()
      ..writeln([for (var k = 0; k < 12; k++) '${sentence()}。'].join());
    final content = text.toString();
    File(p.join(folder.path, 'n$i.md')).writeAsStringSync(content);
    bytes += content.length * 3;
  }
  return bytes;
}

/// Writes [count] notes under [root], in folders of a hundred; answers the
/// bytes written.
int _write(Directory root, int count) {
  if (_cjk) return _writeCjk(root, count);
  final words =
      File(p.join('test', 'fixtures', 'snowball', 'italian', 'voc.txt'))
          .readAsLinesSync()
          .where((w) => !w.contains("'"))
          .toList()
        ..shuffle(Random(1507));
  final random = Random(2026);
  var bytes = 0;
  for (var i = 0; i < count; i++) {
    final folder = Directory(p.join(root.path, 'f${i ~/ 100}'))
      ..createSync(recursive: true);
    final text = StringBuffer('---\n')
      ..writeln('title: ${_words(random, words, 4)}');
    if (random.nextInt(4) == 0) {
      text.writeln('aliases: [${_words(random, words, 2)}]');
    }
    text
      ..writeln(
        'tags: [${_words(random, words, 1)}, ${_words(random, words, 1)}]',
      )
      ..writeln('---')
      ..writeln('# ${_words(random, words, 6)}')
      ..writeln()
      ..writeln(_words(random, words, _wordsPerNote ~/ 2))
      ..writeln()
      ..writeln('## ${_words(random, words, 4)}')
      ..writeln()
      ..writeln(_words(random, words, _wordsPerNote ~/ 2));
    final content = text.toString();
    File(p.join(folder.path, 'n$i.md')).writeAsStringSync(content);
    bytes += content.length;
  }
  return bytes;
}

String _mb(int bytes) => (bytes / (1024 * 1024)).toStringAsFixed(1);

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('the first scan of a library: time and index size', () async {
    final dir = Directory.systemTemp.createTempSync('niman_scan_');
    addTearDown(() => dir.deleteSync(recursive: true));
    final library = Directory(p.join(dir.path, 'library'))..createSync();
    final bytes = _write(library, _notes);
    final file = File(p.join(dir.path, 'index.db'));
    final db = IndexDatabase(NativeDatabase(file, setup: indexDatabaseSetup));
    final indexer = Indexer(db);
    // The library's languages: Italian, as the notes are, unless the run
    // asks for none (`NIMAN_SCAN_STEMS=0`), the index of before the stems.
    final stemmed = Platform.environment['NIMAN_SCAN_STEMS'] != '0';
    if (stemmed) await indexer.setStemLanguages({StemLanguage.italian});

    final clock = Stopwatch()..start();
    await indexer.fullScan(library.path);
    final millis = clock.elapsedMilliseconds;
    await db.customStatement('PRAGMA wal_checkpoint(TRUNCATE)');
    final size = file.lengthSync();
    print(
      '--- $_notes notes, ${_mb(bytes)} MB of text: first scan $millis ms '
      '(${(millis / _notes).toStringAsFixed(1)} ms a note, '
      '${(bytes / 1024 / 1024 / (millis / 1000)).toStringAsFixed(2)} MB/s), '
      'index file ${_mb(size)} MB (${(size / bytes).toStringAsFixed(2)} bytes '
      'a byte of text)',
    );
    // Another language: every note is read again for its stems.
    var restemMillis = 0;
    if (stemmed) {
      expect(await indexer.setStemLanguages({StemLanguage.english}), isTrue);
      clock
        ..reset()
        ..start();
      await indexer.restemNotes(library.path);
      restemMillis = clock.elapsedMilliseconds;
      print(
        'stems made again in English: $restemMillis ms '
        '(${(restemMillis / _notes).toStringAsFixed(1)} ms a note)',
      );
    }
    await db.close();
    expect(size, lessThan(bytes * 6), reason: 'the backstop');
    if (_referenceHost) {
      expect(millis / _notes, lessThan(60), reason: 'ms a note');
    }
  });
}

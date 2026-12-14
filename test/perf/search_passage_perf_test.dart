// What the best passage of a note costs when its row comes on screen
// (#1505): the part read is capped, so the 256 KB it scans, with a match
// every few characters or with one every few kilobytes, and a note of
// dozens of megabytes with its words on the first page, cost about the same.
//
// Same shape as the other benchmarks in this repository: the numbers are
// printed, a **backstop** is asserted on any host, and the design's ceiling
// is asserted only by a run that asks for it —
// `NIMAN_PERF=1 flutter test test/perf/search_passage_perf_test.dart`.
// ignore_for_file: avoid_print
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/search/passage_needle.dart';
import 'package:niman/src/search/passage_reader.dart';
import 'package:path/path.dart' as p;

/// Whether this run is the one that holds the design's ceilings.
final bool _referenceHost = Platform.environment['NIMAN_PERF'] == '1';

const String _prose =
    'The quick brown fox jumps over the lazy dog while a cat watches the '
    'garden and the old stone wall. ';

/// The best of [runs] timings of reading [path] for [needles], in
/// milliseconds.
Future<double> _best(
  String path,
  List<PassageNeedle> needles, {
  int runs = 5,
}) async {
  var best = double.infinity;
  for (var run = 0; run < runs; run++) {
    final clock = Stopwatch()..start();
    final found = await passagesInFile(path, needles);
    clock.stop();
    expect(found, isNotNull);
    final ms = clock.elapsedMicroseconds / 1000;
    if (ms < best) best = ms;
  }
  return best;
}

void main() {
  late Directory dir;
  setUpAll(() => dir = Directory.systemTemp.createTempSync('niman_passage_'));
  tearDownAll(() async {
    try {
      dir.deleteSync(recursive: true);
    } on FileSystemException {
      // A handle the platform has not let go of yet; the temp folder's.
    }
  });

  Future<String> write(String name, int bytes, String unit) async {
    final path = p.join(dir.path, name);
    final sink = File(path).openWrite();
    var written = 0;
    while (written < bytes) {
      sink.write(unit * 64);
      written += unit.length * 64;
    }
    await sink.close();
    return path;
  }

  test('a match every few characters costs a bounded scan', () async {
    final path = await write('dense.md', 600 * 1024, 'a b a b ');
    final ms = await _best(path, [
      const PassageNeedle('a'),
      const PassageNeedle('b'),
    ]);
    print('dense 256 KB scan (two needles, a match every 4 chars): $ms ms');
    expect(ms, lessThan(_referenceHost ? 250 : 2500));
  });

  test('prose with the words together now and then', () async {
    final path = await write('prose.md', 600 * 1024, _prose);
    final ms = await _best(path, prefixNeedlesOf('quick fox garden stone'));
    print('prose 256 KB scan (four words): $ms ms');
    expect(ms, lessThan(_referenceHost ? 150 : 1500));
  });

  test('a large note with its words on the first page', () async {
    final path = await write('large.md', 48 * 1024 * 1024, _prose);
    final ms = await _best(path, prefixNeedlesOf('quick fox'), runs: 3);
    print('48 MB note, words on the first page: $ms ms');
    expect(ms, lessThan(_referenceHost ? 150 : 1500));
  });
}

// What reading the shelf costs (#1510): pages a second for a PDF and chapters
// a second for an EPUB of about 1 000, what the reading puts on the isolate
// that called it (the stall of its event loop, which on a phone is the UI's),
// and the memory while a PDF of 500 pages is read.
//
// Real pdfium and real files, in the JIT of `flutter test`: an AOT build is
// quicker. The numbers are printed; there is no bar to hold them to, and the
// test fails only for a read that does not end.
// ignore_for_file: avoid_print
@Timeout(Duration(minutes: 20))
library;

import 'dart:async';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/db/book_index_database.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/search/books/book_reader.dart';
import 'package:niman/src/search/books/book_shelf.dart';
import 'package:niman/src/search/books/book_store.dart';
import 'package:niman/src/search/tokens/stem_language.dart';
import 'package:path/path.dart' as p;

import '../fakes/epub_builder.dart';
import '../support/tiny_pdf.dart';

const _words = [
  'the',
  'light',
  'house',
  'keeper',
  'climbed',
  'stairs',
  'ocean',
  'storm',
  'night',
  'book',
  'chapter',
  'ship',
  'harbour',
  'winter',
  'letter',
  'quiet',
  'village',
  'morning',
  'garden',
  'river',
  'bridge',
  'window',
  'candle',
  'story',
  'travel',
  'silver',
  'mountain',
  'forest',
  'shadow',
  'whisper',
];

String _sentence(int seed, int length) =>
    [for (var i = 0; i < length; i++) _words[(seed * 31 + i * 7 + i * i) % 30]]
        .join(' ');

/// Watches the event loop of the isolate it runs in: how late a timer that
/// asked for every 2 ms comes, which is how long that isolate was away.
final class _Stall {
  final List<int> late = [];
  Timer? _timer;
  final Stopwatch _clock = Stopwatch();
  int _last = 0;

  void start() {
    _clock.start();
    _last = _clock.elapsedMilliseconds;
    _timer = Timer.periodic(const Duration(milliseconds: 2), (_) {
      final now = _clock.elapsedMilliseconds;
      late.add(now - _last - 2);
      _last = now;
    });
  }

  void stop() => _timer?.cancel();

  String report() {
    final worst = late.isEmpty ? 0 : late.reduce((a, b) => a > b ? a : b);
    final jank = late.where((l) => l > 16).length;
    final over = late.where((l) => l > 16).fold<int>(0, (a, b) => a + b);
    return 'worst stall $worst ms, $jank stalls over 16 ms '
        '($over ms in all), ${late.length} ticks';
  }
}

void main() {
  late Directory dir;
  String? pdfium;

  setUpAll(() async {
    dir = Directory.systemTemp.createTempSync('niman_read_perf_');
    try {
      await startPdfiumForTests(
        Directory(p.join(dir.path, 'pdfium'))..createSync(),
      );
    } on Object catch (e) {
      pdfium = '$e';
      print('pdfium cannot be loaded here, the PDF cases skip: $e');
    }
  });

  tearDownAll(() => dir.deleteSync(recursive: true));

  String megabytes(int bytes) => (bytes / 1048576).toStringAsFixed(2);

  BookReader reader() => BookReader(
    root: dir.path,
    cacheDir: () async => p.join(dir.path, 'cache'),
    startPdfium: () async {},
  );

  BookJob jobOf(File file, String rel) {
    final stat = file.statSync();
    return (
      id: 1,
      path: rel,
      size: stat.size,
      modified: stat.modified.millisecondsSinceEpoch ~/ 1000,
    );
  }

  File pdf(String name, int pages) {
    final clock = Stopwatch()..start();
    final file = File(p.join(dir.path, name))
      ..writeAsBytesSync(
        tinyPdf([
          for (var page = 0; page < pages; page++)
            [
              for (var line = 0; line < 38; line++)
                _sentence(page * 40 + line, 9),
            ],
        ]),
      );
    print(
      '  made $name: $pages pages, '
      '${(file.lengthSync() / 1048576).toStringAsFixed(2)} MB '
      'in ${clock.elapsedMilliseconds} ms',
    );
    return file;
  }

  test(
    'a PDF of 1 000 pages: pages a second, and what the caller feels',
    () async {
      final file = pdf('thousand.pdf', 1000);
      final stall = _Stall()..start();
      final clock = Stopwatch()..start();
      final read = await reader().read(jobOf(file, 'thousand.pdf'), {
        StemLanguage.english,
      });
      final seconds = clock.elapsedMilliseconds / 1000;
      stall.stop();
      final bytes = read.parts.fold<int>(0, (n, r) => n + r.body.length);
      print(
        '  1000 pages in ${seconds.toStringAsFixed(1)} s: '
        '${(1000 / seconds).toStringAsFixed(0)} pages a second, '
        '${(bytes / 1048576).toStringAsFixed(2)} MB of text',
      );
      print('  the caller: ${stall.report()}');
      expect(read.parts, hasLength(1000));
    },
    skip: pdfium,
  );

  test('a PDF of 500 pages: the memory while it is read', () async {
    final file = pdf('five.pdf', 500);
    final before = ProcessInfo.currentRss;
    var peak = before;
    final timer = Timer.periodic(const Duration(milliseconds: 25), (_) {
      if (ProcessInfo.currentRss > peak) peak = ProcessInfo.currentRss;
    });
    final read = await reader().read(jobOf(file, 'five.pdf'), {
      StemLanguage.english,
    });
    timer.cancel();
    final after = ProcessInfo.currentRss;
    String mb(int bytes) => (bytes / 1048576).toStringAsFixed(0);
    final kept = read.parts.fold<int>(0, (n, r) => n + r.body.length);
    print(
      '  500 pages: resident set ${mb(before)} MB before, peak ${mb(peak)} MB '
      '(+${mb(peak - before)}), ${mb(after)} MB after; '
      '${mb(kept)} MB of text kept',
    );
    expect(read.parts, hasLength(500));
  }, skip: pdfium);

  test('an EPUB of 1 000 chapters: chapters a second, and the stall', () async {
    final clock = Stopwatch()..start();
    final file = writeTestEpub(
      p.join(dir.path, 'long.epub'),
      chapters: [
        for (var i = 0; i < 1000; i++)
          (
            path: 'ch$i.xhtml',
            body:
                '<h1>Chapter $i</h1>${[for (var j = 0; j < 12; j++) '<p>${_sentence(i * 20 + j, 40)}</p>'].join()}',
          ),
      ],
      nav:
          '<ol>${[for (var i = 0; i < 1000; i++) '<li><a href="ch$i.xhtml">Chapter $i</a></li>'].join()}</ol>',
    );
    print(
      '  made long.epub: ${megabytes(file.lengthSync())} MB '
      'in ${clock.elapsedMilliseconds} ms',
    );
    final stall = _Stall()..start();
    final read = Stopwatch()..start();
    final result = await reader().read(jobOf(file, 'long.epub'), {
      StemLanguage.english,
    });
    final seconds = read.elapsedMilliseconds / 1000;
    stall.stop();
    print(
      '  ${result.parts.length} parts in ${seconds.toStringAsFixed(1)} s: '
      '${(result.parts.length / seconds).toStringAsFixed(0)} chapters a second',
    );
    print('  the caller: ${stall.report()}');
    expect(result.parts.length, 1000);
  });

  test('following the index: the shelf and its comparison at a million '
      'notes', () async {
    final index = IndexDatabase(NativeDatabase.memory());
    addTearDown(index.close);
    const notes = 1000000;
    await index.customStatement(
      'WITH RECURSIVE g(i) AS (SELECT 1 UNION ALL SELECT i + 1 FROM g '
      'WHERE i < $notes) '
      'INSERT INTO notes (path, parent, name, name_key, is_dir, size, '
      'modified, created) SELECT '
      "'d' || (i % 1000) || '/n' || i || "
      "CASE WHEN i % 500 = 0 THEN '.pdf' WHEN i % 1000 = 1 THEN '.epub' "
      "ELSE '.md' END, 0, 'n' || i || "
      "CASE WHEN i % 500 = 0 THEN '.pdf' WHEN i % 1000 = 1 THEN '.epub' "
      "ELSE '.md' END, 'n' || i, 0, 1000, 1700000000 + i, 1700000000 + i "
      'FROM g',
    );
    // Before: the shelf read from the table, a walk of every row.
    final clock = Stopwatch()..start();
    final scanned = (await index.customSelect(shelfScanSql).get()).length;
    final scan = clock.elapsedMilliseconds;
    // After: the partial index, built once, then the statement that names it.
    clock
      ..reset()
      ..start();
    await index.ensureShelfIndex();
    final built = clock.elapsedMilliseconds;
    clock
      ..reset()
      ..start();
    final shelf = await shelfOf(index);
    final listed = clock.elapsedMilliseconds;
    final plan = [
      for (final row
          in await index.customSelect('EXPLAIN QUERY PLAN $shelfSql').get())
        row.read<String>('detail'),
    ];
    expect(shelf, hasLength(scanned));
    final db = BookIndexDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final store = BookStore(db);
    clock
      ..reset()
      ..start();
    await store.reconcile(shelf);
    final first = clock.elapsedMilliseconds;
    clock
      ..reset()
      ..start();
    final again = await store.reconcile(await shelfOf(index));
    print(
      '  $notes notes, ${shelf.length} books on the shelf: read from the table '
      'in $scan ms; index built in $built ms (once); listed through it in '
      '$listed ms, plan $plan; first comparison $first ms, the next one '
      '(listing and comparing) ${clock.elapsedMilliseconds} ms',
    );
    expect(again.any, isFalse);
  });
}

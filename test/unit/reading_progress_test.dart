// How far through each book, comic and PDF the reader is (#1473): written
// with the place, read back for the tree's rows and the Home's *Continue
// reading*, and kept up to date as the readers write.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/reading/book_location.dart';
import 'package:niman/src/reading/reading_positions.dart';
import 'package:niman/src/reading/reading_progress.dart';
import 'package:niman/src/reading/reading_tracker.dart';
import 'package:niman/src/ui/home/tiles/continue_reading_tile.dart';
import 'package:path/path.dart' as p;

void main() {
  late Directory root;
  late ReadingPositions positions;
  setUp(() {
    root = Directory.systemTemp.createTempSync('niman_progress_');
    positions = ReadingPositions(root.path);
  });
  tearDown(() => root.deleteSync(recursive: true));

  const place = PdfLocation(page: 2);

  group('the entries', () {
    test('hold how far each file was read, the latest first', () async {
      await positions.write(
        'old.pdf',
        place,
        at: DateTime.utc(2026),
        progress: 0.25,
      );
      await positions.write(
        'new.epub',
        place,
        at: DateTime.utc(2026, 3),
        progress: 0.5,
      );
      await positions.write('mid.cbz', place, at: DateTime.utc(2026, 2));
      final entries = await positions.entries();
      expect(entries.map((e) => e.path), ['new.epub', 'mid.cbz', 'old.pdf']);
      expect(entries.map((e) => e.progress), [0.5, null, 0.25]);
    });

    test('keep it between 0 and 1, to a thousandth', () async {
      await positions.write('a.pdf', place, progress: 1.7);
      await positions.write('b.pdf', place, progress: 0.123456);
      final progress = {
        for (final e in await positions.entries()) e.path: e.progress,
      };
      expect(progress, {'a.pdf': 1.0, 'b.pdf': 0.123});
    });

    test('hold the chapter the reader was in', () async {
      const inBook = EpubLocation(chapter: 'c7.xhtml', line: 3);
      await positions.write('a.epub', inBook, chapter: (at: 7, of: 23));
      expect((await positions.entries()).single.chapter, (at: 7, of: 23));
      expect(await positions.read('a.epub'), inBook);
      await positions.write('a.epub', inBook);
      expect((await positions.entries()).single.chapter, isNull);
      // Not one of the book's: written by hand, or by something else.
      await positions.write('a.epub', inBook, chapter: (at: 24, of: 23));
      expect((await positions.entries()).single.chapter, isNull);
    });

    test('leave out an entry that is no place', () async {
      await positions.setLanguage('lang.pdf', 'it');
      await positions.write('a.pdf', place);
      expect((await positions.entries()).map((e) => e.path), ['a.pdf']);
    });

    test('a later place without a progress drops the old one', () async {
      await positions.write('a.pdf', place, progress: 0.9);
      await positions.write('a.pdf', place);
      expect((await positions.entries()).single.progress, isNull);
    });
  });

  group('the tracker', () {
    test('writes the progress with the place, once the reader rests', () async {
      final before = ReadingProgress.written.value;
      ReadingTracker(positions, p.join(root.path, 'book.pdf'))
        ..placed(null)
        ..moved(const PdfLocation(page: 3), progress: 0.3)
        ..flush();
      await pumpEventQueueUntil(() => ReadingProgress.written.value > before);
      final entry = (await positions.entries()).single;
      expect(entry.path, 'book.pdf');
      expect(entry.progress, 0.3);
    });
  });

  group('the progress of a library', () {
    test('follows what the readers write', () async {
      await positions.write('a.pdf', place, progress: 0.4);
      final progress = ReadingProgress(positions);
      addTearDown(progress.dispose);
      await progress.reload();
      expect(progress.of('a.pdf'), 0.4);
      expect(progress.of('b.pdf'), isNull);

      await positions.write('b.pdf', place, progress: 0.8);
      ReadingProgress.written.value++;
      await pumpEventQueueUntil(() => progress.of('b.pdf') != null);
      expect(progress.of('b.pdf'), 0.8);
      expect(progress.latest.length, 2);
    });
  });

  group('what to continue', () {
    test('leaves out the finished and the deleted, within the limit', () async {
      File(p.join(root.path, 'reading.pdf')).writeAsStringSync('x');
      File(p.join(root.path, 'done.pdf')).writeAsStringSync('x');
      File(p.join(root.path, 'unsaid.cbz')).writeAsStringSync('x');
      final base = DateTime.utc(2026);
      final entries = <ReadingEntry>[
        (path: 'done.pdf', at: base, progress: 1.0, chapter: null),
        (path: 'gone.epub', at: base, progress: 0.2, chapter: null),
        (path: 'reading.pdf', at: base, progress: 0.5, chapter: null),
        (path: 'unsaid.cbz', at: base, progress: null, chapter: null),
      ];
      final out = await ContinueReadingTile.toContinue(root.path, entries);
      expect(out.map((e) => e.path), ['reading.pdf', 'unsaid.cbz']);
    });
  });
}

/// Lets the event queue turn until [done] holds.
Future<void> pumpEventQueueUntil(bool Function() done) async {
  for (var i = 0; i < 200 && !done(); i++) {
    await Future<void>.delayed(const Duration(milliseconds: 10));
  }
}

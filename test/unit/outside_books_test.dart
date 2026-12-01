// What the device keeps of the books opened from outside any library: where
// each was left, and how they look, in `outside-books.json` of the
// application support folder.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/settings/library_config.dart';
import 'package:niman/src/core/theme.dart';
import 'package:niman/src/epub/epub_look.dart';
import 'package:niman/src/epub/epub_progress.dart';
import 'package:niman/src/reading/book_location.dart';
import 'package:niman/src/reading/outside_books.dart';
import 'package:niman/src/reading/position_store.dart';
import 'package:niman/src/reading/reading_positions.dart';
import 'package:niman/src/reading/reading_tracker.dart';
import 'package:path/path.dart' as p;

void main() {
  late Directory dir;
  late OutsideBooks books;
  setUp(() {
    dir = Directory.systemTemp.createTempSync('niman_outside_books_');
    books = OutsideBooks(() async => dir.path);
  });
  tearDown(() => dir.deleteSync(recursive: true));

  File file() => File(p.join(dir.path, OutsideBooks.fileName));
  Map<String, Object?> json() =>
      jsonDecode(file().readAsStringSync()) as Map<String, Object?>;
  Map<Object?, Object?> positionsOnDisk() =>
      json()[OutsideBooks.positionsKey]! as Map<Object?, Object?>;

  /// A file holding [count] positions, the first the oldest.
  void seed(int count, {DateTime? at}) {
    final start = DateTime.utc(2026);
    file().writeAsStringSync(
      jsonEncode({
        OutsideBooks.positionsKey: {
          for (var i = 0; i < count; i++)
            'id:$i': {
              ...const EpubLocation(chapter: 'a.xhtml', line: 1).toJson(),
              OutsideBooks.atKey: (at ?? start.add(Duration(minutes: i)))
                  .toIso8601String(),
            },
        },
      }),
    );
  }

  group('the positions', () {
    const here = EpubLocation(chapter: 'OEBPS/ch5.xhtml', line: 12);

    test('read back what was written, by the book key', () async {
      await books.write('id:one', here);
      await books.write(
        'sha256:two',
        const EpubLocation(chapter: 'a.xhtml', line: 3, fraction: 0.5),
      );
      expect(await books.read('id:one'), here);
      expect(
        await books.read('sha256:two'),
        const EpubLocation(chapter: 'a.xhtml', line: 3, fraction: 0.5),
      );
      expect(await books.read('id:never'), isNull);
    });

    test('are the latest written for a book', () async {
      await books.write('id:one', here);
      const later = EpubLocation(chapter: 'OEBPS/ch6.xhtml', line: 1);
      await books.write('id:one', later);
      expect(await books.read('id:one'), later);
      expect(positionsOnDisk(), hasLength(1));
    });

    test('carry the time they were written at', () async {
      await books.write('id:one', here, at: DateTime.utc(2026, 3));
      final entry = positionsOnDisk()['id:one']! as Map<Object?, Object?>;
      expect(entry[OutsideBooks.atKey], '2026-03-01T00:00:00.000Z');
    });

    test('of a file that is missing read as none', () async {
      expect(await books.read('id:one'), isNull);
      expect(file().existsSync(), isFalse);
    });

    test('of a file that does not read are none, then rewritten', () async {
      file().writeAsStringSync('{ this is not json');
      expect(await books.read('id:one'), isNull);
      expect(await books.look(), const EpubLook());
      await books.write('id:one', here);
      expect(await books.read('id:one'), here);
    });

    test('of a file that is not an object read as none', () async {
      file().writeAsStringSync('[1, 2, 3]');
      expect(await books.read('id:one'), isNull);
    });

    test('that do not read are none', () async {
      file().writeAsStringSync(
        jsonEncode({
          OutsideBooks.positionsKey: {'id:one': 'page 3', 'id:two': 7},
        }),
      );
      expect(await books.read('id:one'), isNull);
      expect(await books.read('id:two'), isNull);
    });

    test('are 200 at the most, the oldest written dropped', () async {
      seed(OutsideBooks.maxPositions);
      await books.write('id:new', here);
      expect(positionsOnDisk(), hasLength(OutsideBooks.maxPositions));
      expect(positionsOnDisk().containsKey('id:0'), isFalse);
      expect(positionsOnDisk().containsKey('id:1'), isTrue);
      expect(await books.read('id:new'), here);

      // A book read again is the newest, not the next to go.
      await books.write('id:1', here);
      await books.write('id:newer', here);
      expect(positionsOnDisk(), hasLength(OutsideBooks.maxPositions));
      expect(positionsOnDisk().containsKey('id:1'), isTrue);
      expect(positionsOnDisk().containsKey('id:2'), isFalse);
    });

    test('shrink to 200 from a file that held more', () async {
      seed(OutsideBooks.maxPositions + 30);
      await books.write('id:new', here);
      expect(positionsOnDisk(), hasLength(OutsideBooks.maxPositions));
      expect(positionsOnDisk().containsKey('id:30'), isFalse);
      expect(positionsOnDisk().containsKey('id:31'), isTrue);
    });

    test('the one just written stays, whatever time it is given', () async {
      seed(OutsideBooks.maxPositions, at: DateTime.utc(2026, 6));
      await books.write('id:old', here, at: DateTime.utc(2000));
      expect(await books.read('id:old'), here);
      expect(positionsOnDisk(), hasLength(OutsideBooks.maxPositions));
    });

    test('written together are all kept', () async {
      await Future.wait([
        for (var i = 0; i < 25; i++)
          books.write('id:$i', EpubLocation(chapter: 'a.xhtml', line: i)),
        books.writeLook(const EpubLook(font: EpubFont.mono)),
      ]);
      for (var i = 0; i < 25; i++) {
        expect(
          await books.read('id:$i'),
          EpubLocation(chapter: 'a.xhtml', line: i),
        );
      }
      expect((await books.look()).font, EpubFont.mono);
    });

    test('are kept when the folder is not there yet', () async {
      final nested = OutsideBooks(
        () async => p.join(dir.path, 'support', 'niman'),
      );
      await nested.write('id:one', here);
      expect(await nested.read('id:one'), here);
    });

    test('are none, and writes lost, when there is no folder', () async {
      final none = OutsideBooks(() async => throw StateError('no folder'));
      await none.write('id:one', here);
      expect(await none.read('id:one'), isNull);
      expect(await none.look(), const EpubLook());
      await none.writeLook(const EpubLook(font: EpubFont.mono));
    });
  });

  group('the look', () {
    test('is none stored, and the defaults, before one is kept', () async {
      expect(await books.storedLook(), isNull);
      expect(await books.look(), const EpubLook());
    });

    test('reads back what was kept', () async {
      const look = EpubLook(
        theme: 'gruvbox',
        brightness: AppBrightness.night,
        font: EpubFont.sans,
        textScale: 1.4,
        progress: EpubProgressView.book,
      );
      await books.writeLook(look);
      expect(await books.storedLook(), look);
      expect(await books.look(), look);
    });

    test('and the positions keep each other', () async {
      const here = EpubLocation(chapter: 'a.xhtml', line: 2);
      await books.write('id:one', here);
      await books.writeLook(const EpubLook(font: EpubFont.serif));
      await books.write('id:two', here);
      expect((await books.look()).font, EpubFont.serif);
      expect(await books.read('id:one'), here);
      expect(await books.read('id:two'), here);
    });

    test('that does not read is the defaults, field by field', () async {
      file().writeAsStringSync(
        jsonEncode({
          OutsideBooks.lookKey: {EpubLook.fontKey: 'comic', 'epubTextScale': 9},
        }),
      );
      final look = await books.look();
      expect(look.font, EpubFont.literata);
      expect(look.textScale, maxBookTextScale);
    });
  });

  group('a tracker over it', () {
    Future<BookLocation?> settled(String key, BookLocation want) async {
      for (var i = 0; i < 100; i++) {
        final read = await books.read(key);
        if (read == want) return read;
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
      return await books.read(key);
    }

    test('finds where the book was left', () async {
      const left = EpubLocation(chapter: 'a.xhtml', line: 9);
      await books.write('id:one', left);
      expect(await ReadingTracker.keyed(books, 'id:one').read(), left);
    });

    test('writes where the reader moved to, once it flushes', () async {
      final tracker = ReadingTracker.keyed(books, 'id:one')..placed(null);
      const there = EpubLocation(chapter: 'a.xhtml', line: 40);
      tracker
        ..moved(there)
        ..flush();
      expect(await settled('id:one', there), there);
    });

    test('writes nothing for a view that settled, not the reader', () async {
      ReadingTracker.keyed(books, 'id:one')
        ..moved(const EpubLocation(chapter: 'a.xhtml', line: 40))
        ..flush();
      await Future<void>.delayed(const Duration(milliseconds: 100));
      expect(file().existsSync(), isFalse);
    });

    test('keeps nothing with no store or no key', () async {
      final storeless = ReadingTracker.keyed(null, 'id:one')
        ..placed(null)
        ..moved(const EpubLocation(chapter: 'a.xhtml', line: 40))
        ..flush();
      expect(await storeless.read(), isNull);
      final keyless = ReadingTracker.keyed(books, null)
        ..placed(null)
        ..moved(const EpubLocation(chapter: 'a.xhtml', line: 40))
        ..flush();
      expect(await keyless.read(), isNull);
      await Future<void>.delayed(const Duration(milliseconds: 100));
      expect(file().existsSync(), isFalse);
    });

    test("is still the library's from a path", () async {
      final positions = ReadingPositions(dir.path);
      const left = EpubLocation(chapter: 'a.xhtml', line: 9);
      await positions.write('novel.epub', left);
      expect(
        await ReadingTracker(positions, p.join(dir.path, 'novel.epub')).read(),
        left,
      );
      expect(await ReadingTracker(positions, p.join('x', 'y')).read(), isNull);
      expect(positions, isA<PositionStore>());
      expect(books, isA<PositionStore>());
    });
  });
}

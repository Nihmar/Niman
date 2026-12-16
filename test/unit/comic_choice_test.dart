// What the reader chose for one comic (#1420): its JSON, and where it is
// kept — beside the place in a library's `reading.json` and in the device's
// `outside-books.json` — and how the sync merges it.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/comic/comic_choice.dart';
import 'package:niman/src/comic/comic_choice_store.dart';
import 'package:niman/src/comic/comic_options.dart';
import 'package:niman/src/comic/comic_width.dart';
import 'package:niman/src/reading/book_location.dart';
import 'package:niman/src/reading/outside_books.dart';
import 'package:niman/src/reading/reading_positions.dart';
import 'package:niman/src/sync/state_merge.dart';
import 'package:path/path.dart' as p;

void main() {
  const chosen = ComicChoice(
    mode: ComicMode.stream,
    axis: ComicAxis.vertical,
    direction: ComicDirection.rightToLeft,
    spreads: ComicSpreads.never,
    coverAlone: false,
  );
  const spread = ComicChoice(spreads: ComicSpreads.always);

  group('a choice', () {
    test('is empty until something is chosen', () {
      expect(const ComicChoice().isEmpty, isTrue);
      expect(const ComicChoice().toJson(), isEmpty);
      for (final choice in [
        const ComicChoice(mode: ComicMode.pages),
        const ComicChoice(axis: ComicAxis.horizontal),
        const ComicChoice(direction: ComicDirection.leftToRight),
        const ComicChoice(spreads: ComicSpreads.wide),
        const ComicChoice(coverAlone: false),
        const ComicChoice(width: ComicWidth.automatic),
      ]) {
        expect(choice.isEmpty, isFalse, reason: '$choice');
      }
    });

    test('goes to JSON and back, only what was chosen', () {
      expect(chosen.toJson(), {
        'mode': 'stream',
        'axis': 'vertical',
        'direction': 'rightToLeft',
        'spreads': 'never',
        'coverAlone': false,
      });
      expect(ComicChoice.fromJson(chosen.toJson()), chosen);
      expect(spread.toJson(), {'spreads': 'always'});
      expect(ComicChoice.fromJson(spread.toJson()), spread);
      expect(ComicChoice.fromJson(chosen.toJson()).hashCode, chosen.hashCode);
    });

    test('ignores the time a store keeps beside it', () {
      expect(
        ComicChoice.fromJson({
          ...chosen.toJson(),
          'at': '2026-12-01T10:00:00Z',
        }),
        chosen,
      );
      expect(
        ComicChoice.fromJson(const {'at': '2026-12-01T10:00:00Z'}).isEmpty,
        isTrue,
      );
    });

    test('what cannot be read is not chosen', () {
      expect(
        ComicChoice.fromJson(const {
          'mode': 'scroll',
          'axis': 4,
          'direction': null,
          'spreads': 'always',
          'coverAlone': 'yes',
        }),
        spread,
      );
      for (final json in <Object?>[null, 'stream', 3, <Object?>[], {}]) {
        expect(ComicChoice.fromJson(json).isEmpty, isTrue, reason: '$json');
      }
    });

    test('is changed a field at a time, and put back to the default', () {
      final changed = chosen.copyWith(mode: ComicMode.pages);
      expect(changed.mode, ComicMode.pages);
      expect(changed.spreads, ComicSpreads.never);
      expect(chosen.copyWith(clearMode: true).mode, isNull);
      expect(chosen.copyWith(clearAxis: true).axis, isNull);
      expect(chosen.copyWith(clearDirection: true).direction, isNull);
      expect(chosen.copyWith(clearSpreads: true).spreads, isNull);
      expect(chosen.copyWith(clearCoverAlone: true).coverAlone, isNull);
      expect(
        chosen
            .copyWith(
              clearMode: true,
              clearAxis: true,
              clearDirection: true,
              clearSpreads: true,
              clearCoverAlone: true,
            )
            .isEmpty,
        isTrue,
      );
    });
  });

  group('in a library', () {
    late Directory dir;
    late ReadingPositions positions;
    setUp(() {
      dir = Directory.systemTemp.createTempSync('niman_comic_choice_');
      Directory(p.join(dir.path, '.niman')).createSync();
      positions = ReadingPositions(dir.path);
    });
    tearDown(() => dir.deleteSync(recursive: true));

    File file() => File(p.join(dir.path, ReadingPositions.filePath));
    Map<String, Object?> onDisk() =>
        jsonDecode(file().readAsStringSync()) as Map<String, Object?>;

    test('is a store of choices, as the outside books are', () {
      expect(positions, isA<ComicChoiceStore>());
    });

    test('is empty for a comic that has none, whatever file it is', () async {
      expect((await positions.comicChoice('a.cbz')).isEmpty, isTrue);
      await positions.write('a.cbz', const PdfLocation(page: 2));
      expect((await positions.comicChoice('a.cbz')).isEmpty, isTrue);
    });

    test('is kept, and read back', () async {
      await positions.setComicChoice('Saga/1.cbz', chosen);
      expect(await positions.comicChoice('Saga/1.cbz'), chosen);
      final comic = onDisk()['Saga/1.cbz']! as Map<String, Object?>;
      expect(comic.keys, ['comic']);
      final held = comic['comic']! as Map<String, Object?>;
      expect({...held}..remove('at'), chosen.toJson());
      expect(DateTime.parse(held['at']! as String).isUtc, isTrue);
      expect(
        (await positions.comicChoice('other.cbz')).isEmpty,
        isTrue,
        reason: 'the comic of another entry',
      );
    });

    test('is kept across the writes of a place, as a language is', () async {
      await positions.setComicChoice('a.cbz', chosen);
      await positions.setLanguage('a.cbz', 'ja');
      await positions.write(
        'a.cbz',
        const PdfLocation(page: 9, fraction: 0.5),
        at: DateTime.utc(2026, 12),
      );
      await positions.write('a.cbz', const PdfLocation(page: 10));
      expect(await positions.comicChoice('a.cbz'), chosen);
      expect(await positions.language('a.cbz'), 'ja');
      expect(await positions.read('a.cbz'), const PdfLocation(page: 10));
    });

    test('is left as it is by a place already there', () async {
      await positions.write(
        'a.cbz',
        const PdfLocation(page: 4),
        at: DateTime.utc(2026, 11, 3),
      );
      await positions.setComicChoice('a.cbz', spread);
      final entry = onDisk()['a.cbz']! as Map<String, Object?>;
      expect(entry['at'], '2026-11-03T00:00:00.000Z');
      expect(entry['page'], 4);
      expect(entry['comic'], {...spread.toJson(), 'at': isA<String>()});
      expect(await positions.read('a.cbz'), const PdfLocation(page: 4));
    });

    test(
      'has a time of its own, which a place keeps and the choice reads',
      () async {
        await positions.setComicChoice('a.cbz', chosen);
        final first = (onDisk()['a.cbz']! as Map)['comic']! as Map;
        await Future<void>.delayed(const Duration(milliseconds: 5));
        await positions.write('a.cbz', const PdfLocation(page: 3));
        expect((onDisk()['a.cbz']! as Map)['comic'], first);
        await Future<void>.delayed(const Duration(milliseconds: 5));
        await positions.setComicChoice('a.cbz', spread);
        final later = (onDisk()['a.cbz']! as Map)['comic']! as Map;
        expect(
          DateTime.parse(later['at']! as String)
              .isAfter(DateTime.parse(first['at']! as String)),
          isTrue,
        );
        expect(await positions.comicChoice('a.cbz'), spread);
      },
    );

    test('alone in an entry, reads as no place', () async {
      await positions.setComicChoice('a.cbz', chosen);
      expect(await positions.read('a.cbz'), isNull);
    });

    test('an empty choice is kept dated, the place stays', () async {
      await positions.write('a.cbz', const PdfLocation(page: 4));
      await positions.setComicChoice('a.cbz', chosen);
      await positions.setComicChoice('a.cbz', const ComicChoice());
      expect((await positions.comicChoice('a.cbz')).isEmpty, isTrue);
      expect(await positions.read('a.cbz'), const PdfLocation(page: 4));
      expect((onDisk()['a.cbz']! as Map)['comic'], {'at': isA<String>()});
    });

    test('an empty choice alone in an entry reads as no place', () async {
      await positions.setComicChoice('a.cbz', chosen);
      await positions.setComicChoice('a.cbz', const ComicChoice());
      expect(await positions.read('a.cbz'), isNull);
      expect((await positions.comicChoice('a.cbz')).isEmpty, isTrue);
      expect(onDisk()['a.cbz'], {
        'comic': {'at': isA<String>()},
      });
      // One that never was leaves no entry.
      await positions.setComicChoice('b.cbz', const ComicChoice());
      expect(onDisk().containsKey('b.cbz'), isFalse);
    });

    test('keeps the language when it goes', () async {
      await positions.setLanguage('a.cbz', 'ja');
      await positions.setComicChoice('a.cbz', chosen);
      await positions.setComicChoice('a.cbz', const ComicChoice());
      expect(await positions.language('a.cbz'), 'ja');
    });

    test('is not written again when it is the same', () async {
      await positions.setComicChoice('a.cbz', chosen);
      final before = file().lastModifiedSync();
      final text = file().readAsStringSync();
      await Future<void>.delayed(const Duration(milliseconds: 20));
      await positions.setComicChoice('a.cbz', chosen);
      expect(file().readAsStringSync(), text);
      expect(file().lastModifiedSync(), before);
    });

    test('follows the file when it is moved, and goes when it does', () async {
      await positions.setComicChoice('a.cbz', chosen);
      await positions.moved('a.cbz', 'Shelf/b.cbz');
      expect(await positions.comicChoice('Shelf/b.cbz'), chosen);
      expect((await positions.comicChoice('a.cbz')).isEmpty, isTrue);
      await positions.removed(['Shelf/b.cbz']);
      expect((await positions.comicChoice('Shelf/b.cbz')).isEmpty, isTrue);
    });

    test('that does not read is none', () async {
      file().writeAsStringSync(
        jsonEncode({
          'a.cbz': {'page': 3, 'comic': 'stream'},
          'b.cbz': {
            'comic': {'mode': 'scroll'},
          },
        }),
      );
      expect((await positions.comicChoice('a.cbz')).isEmpty, isTrue);
      expect((await positions.comicChoice('b.cbz')).isEmpty, isTrue);
      await positions.write('a.cbz', const PdfLocation(page: 4));
      expect((onDisk()['a.cbz']! as Map).containsKey('comic'), isFalse);
    });
  });

  group('outside any library', () {
    late Directory dir;
    late OutsideBooks books;
    setUp(() {
      dir = Directory.systemTemp.createTempSync('niman_comic_outside_');
      books = OutsideBooks(() async => dir.path);
    });
    tearDown(() => dir.deleteSync(recursive: true));

    File file() => File(p.join(dir.path, OutsideBooks.fileName));
    Map<String, Object?> positionsOnDisk() =>
        (jsonDecode(file().readAsStringSync())
                as Map<String, Object?>)[OutsideBooks.positionsKey]!
            as Map<String, Object?>;

    test('is a store of choices, as the library is', () {
      expect(books, isA<ComicChoiceStore>());
    });

    test('is empty for a comic that has none', () async {
      expect((await books.comicChoice('sha256:a')).isEmpty, isTrue);
      await books.write('sha256:a', const PdfLocation(page: 2));
      expect((await books.comicChoice('sha256:a')).isEmpty, isTrue);
    });

    test('is kept by key, and read back', () async {
      await books.setComicChoice('sha256:a', chosen);
      await books.setComicChoice('sha256:b', spread);
      expect(await books.comicChoice('sha256:a'), chosen);
      expect(await books.comicChoice('sha256:b'), spread);
    });

    test('is kept across the writes of a place', () async {
      await books.setComicChoice('sha256:a', chosen);
      await books.write('sha256:a', const PdfLocation(page: 8));
      await books.write('sha256:a', const PdfLocation(page: 9));
      expect(await books.comicChoice('sha256:a'), chosen);
      expect(await books.read('sha256:a'), const PdfLocation(page: 9));
    });

    test('is left alone by the choice of a place already there', () async {
      await books.write(
        'sha256:a',
        const PdfLocation(page: 6),
        at: DateTime.utc(2026, 11, 3),
      );
      await books.setComicChoice('sha256:a', spread);
      final entry = positionsOnDisk()['sha256:a']! as Map<String, Object?>;
      expect(entry['at'], '2026-11-03T00:00:00.000Z');
      expect(await books.read('sha256:a'), const PdfLocation(page: 6));
    });

    test('alone in an entry, reads as no place, and has a time', () async {
      await books.setComicChoice('sha256:a', chosen);
      expect(await books.read('sha256:a'), isNull);
      expect(
        (positionsOnDisk()['sha256:a']! as Map<String, Object?>)['at'],
        isA<String>(),
      );
    });

    test('an empty choice takes it away, and an empty entry with it', () async {
      await books.write('sha256:a', const PdfLocation(page: 4));
      await books.setComicChoice('sha256:a', chosen);
      await books.setComicChoice('sha256:a', const ComicChoice());
      expect((await books.comicChoice('sha256:a')).isEmpty, isTrue);
      expect(await books.read('sha256:a'), const PdfLocation(page: 4));
      await books.setComicChoice('sha256:b', chosen);
      await books.setComicChoice('sha256:b', const ComicChoice());
      expect(positionsOnDisk().keys, ['sha256:a']);
    });

    test('goes with the oldest entries, past the most kept', () async {
      for (var i = 0; i < OutsideBooks.maxPositions; i++) {
        await books.write(
          'id:$i',
          const PdfLocation(page: 1),
          at: DateTime.utc(2026).add(Duration(minutes: i)),
        );
      }
      await books.setComicChoice('sha256:new', chosen);
      expect(positionsOnDisk().length, OutsideBooks.maxPositions);
      expect(await books.comicChoice('sha256:new'), chosen);
      expect(positionsOnDisk().containsKey('id:0'), isFalse);
    });

    test('and the look of the comics are kept apart from the books', () async {
      await books.setComicChoice('sha256:a', chosen);
      expect(await books.storedComicLook(), isNull);
      expect(await books.storedLook(), isNull);
      expect(await books.read('sha256:a'), isNull);
    });
  });

  group('when the sync merges two devices', () {
    String json(Map<String, Object?> entries) => jsonEncode(entries);
    Map<String, Object?> parsed(String? merged) =>
        jsonDecode(merged!) as Map<String, Object?>;

    Map<String, Object?> entry(int? page, String? at, ComicChoice? choice) => {
      'page': ?page,
      'at': ?at,
      'comic': ?choice?.toJson(),
    };

    test('a choice on one side, a page turned on the other: both land', () {
      final merged = mergeReadingJson(
        base: json({'a.cbz': entry(3, '2026-11-24T10:00:00Z', null)}),
        local: json({'a.cbz': entry(3, '2026-11-24T10:00:00Z', chosen)}),
        remote: json({'a.cbz': entry(9, '2026-11-25T11:00:00Z', null)}),
      );
      expect(parsed(merged)['a.cbz'], entry(9, '2026-11-25T11:00:00Z', chosen));
    });

    test('a choice alone, against a place read elsewhere, keeps both', () {
      final merged = mergeReadingJson(
        base: json({}),
        local: json({'a.cbz': entry(null, null, spread)}),
        remote: json({'a.cbz': entry(7, '2026-11-25T09:00:00Z', null)}),
      );
      expect(parsed(merged)['a.cbz'], entry(7, '2026-11-25T09:00:00Z', spread));
      final other = mergeReadingJson(
        base: json({}),
        local: json({'a.cbz': entry(7, '2026-11-25T09:00:00Z', null)}),
        remote: json({'a.cbz': entry(null, null, spread)}),
      );
      expect(parsed(other)['a.cbz'], entry(7, '2026-11-25T09:00:00Z', spread));
    });

    test('chosen differently on both, the later reading keeps its own', () {
      final merged = mergeReadingJson(
        base: json({'a.cbz': entry(1, '2026-11-24T10:00:00Z', null)}),
        local: json({'a.cbz': entry(3, '2026-11-25T10:00:00Z', chosen)}),
        remote: json({'a.cbz': entry(9, '2026-11-25T11:00:00Z', spread)}),
      );
      expect(parsed(merged)['a.cbz'], entry(9, '2026-11-25T11:00:00Z', spread));
    });

    test('the language and the choice both land', () {
      final merged = mergeReadingJson(
        base: json({}),
        local: json({
          'a.cbz': {
            ...entry(3, '2026-11-24T10:00:00Z', null),
            'language': 'ja',
          },
        }),
        remote: json({'a.cbz': entry(4, '2026-11-25T10:00:00Z', chosen)}),
      );
      expect(parsed(merged)['a.cbz'], {
        ...entry(4, '2026-11-25T10:00:00Z', chosen),
        'language': 'ja',
      });
    });

    group("by the choice's own time", () {
      Map<String, Object?> dated(
        int? page,
        String? at,
        ComicChoice? choice,
        String? choiceAt,
      ) => {
        'page': ?page,
        'at': ?at,
        if (choice != null) 'comic': {...choice.toJson(), 'at': ?choiceAt},
      };

      test('a choice cleared wins over an older one, and is kept', () {
        final cleared = dated(
          3,
          '2026-11-24T10:00:00Z',
          const ComicChoice(),
          '2026-11-26T10:00:00Z',
        );
        final old = dated(
          9,
          '2026-11-25T10:00:00Z',
          chosen,
          '2026-11-25T10:00:00Z',
        );
        // The place that wins is the other device's, the cleared choice
        // still outdates the old one, from either side.
        for (final (local, remote) in [(cleared, old), (old, cleared)]) {
          final merged = mergeReadingJson(
            base: json({}),
            local: json({'a.cbz': local}),
            remote: json({'a.cbz': remote}),
          );
          expect(
            parsed(merged)['a.cbz'],
            dated(
              9,
              '2026-11-25T10:00:00Z',
              const ComicChoice(),
              '2026-11-26T10:00:00Z',
            ),
          );
        }
      });

      test('the newer choice wins whichever place wins', () {
        final newer = dated(
          3,
          '2026-11-24T10:00:00Z',
          spread,
          '2026-11-26T10:00:00Z',
        );
        final read = dated(
          9,
          '2026-11-25T10:00:00Z',
          chosen,
          '2026-11-25T09:00:00Z',
        );
        for (final (local, remote) in [(newer, read), (read, newer)]) {
          final merged = mergeReadingJson(
            base: json({}),
            local: json({'a.cbz': local}),
            remote: json({'a.cbz': remote}),
          );
          expect(
            parsed(merged)['a.cbz'],
            dated(9, '2026-11-25T10:00:00Z', spread, '2026-11-26T10:00:00Z'),
          );
        }
      });

      test('a choice with no time is the epoch: any dated one is later', () {
        final merged = mergeReadingJson(
          base: json({}),
          local: json({
            'a.cbz': dated(9, '2026-11-25T10:00:00Z', chosen, null),
          }),
          remote: json({
            'a.cbz': dated(
              3,
              '2026-11-24T10:00:00Z',
              spread,
              '2026-11-20T10:00:00Z',
            ),
          }),
        );
        expect(
          parsed(merged)['a.cbz'],
          dated(9, '2026-11-25T10:00:00Z', spread, '2026-11-20T10:00:00Z'),
        );
      });

      test("two choices with no time keep the later reading's", () {
        final merged = mergeReadingJson(
          base: json({}),
          local: json({
            'a.cbz': dated(3, '2026-11-24T10:00:00Z', chosen, null),
          }),
          remote: json({
            'a.cbz': dated(9, '2026-11-25T10:00:00Z', spread, null),
          }),
        );
        expect(
          parsed(merged)['a.cbz'],
          dated(9, '2026-11-25T10:00:00Z', spread, null),
        );
      });
    });

    test('an entry with no choice anywhere gains none', () {
      final merged = mergeReadingJson(
        base: json({}),
        local: json({'a.cbz': entry(3, '2026-11-24T10:00:00Z', null)}),
        remote: json({'a.cbz': entry(4, '2026-11-25T10:00:00Z', null)}),
      );
      expect(parsed(merged)['a.cbz'], entry(4, '2026-11-25T10:00:00Z', null));
    });
  });
}

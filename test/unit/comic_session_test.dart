// An open comic end to end: the worker isolate opens the archive, serves a
// page the moment it is asked for, measures the pages in the background,
// keeps a costly archive's pages in the cache and closes it, and a comic
// opened again does not read its archive for what the cache already says.
import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/comic/comic_archive.dart';
import 'package:niman/src/comic/comic_cache.dart';
import 'package:niman/src/comic/comic_manga.dart';
import 'package:niman/src/comic/comic_refused.dart';
import 'package:niman/src/comic/comic_session.dart';
import 'package:niman/src/comic/picture_size.dart';
import 'package:path/path.dart' as p;

import '../fakes/comic_builder.dart';

String _fixture(String name) => p.join('test', 'fixtures', 'comic', name);

void main() {
  late Directory dir;
  late String cache;
  final sessions = <ComicSession>[];
  setUp(() {
    dir = Directory.systemTemp.createTempSync('niman_comic_session_');
    cache = p.join(dir.path, 'cache');
    sessions.clear();
  });
  // Every isolate is ended and every file closed before the folder goes: on
  // Windows a file held open cannot be deleted.
  tearDown(() async {
    for (final session in sessions) {
      await session.close();
    }
    dir.deleteSync(recursive: true);
  });

  Future<ComicSession> open(
    String path, {
    Duration passDelay = Duration.zero,
  }) async {
    final session = await ComicSession.open(path, cache, passDelay: passDelay);
    sessions.add(session);
    return session;
  }

  /// A zip of [count] upright pages, the width of page `i` being `10 + i`.
  File zip(int count, {String name = 'a.cbz', Map<String, Object>? more}) =>
      writeTestComic(p.join(dir.path, name), {
        for (var i = 0; i < count; i++)
          'p${i.toString().padLeft(3, '0')}.png': testPng(10 + i, 20),
        ...?more,
      });

  List<PictureSize?> shapes(int count) => [
    for (var i = 0; i < count; i++) (width: 10 + i, height: 20),
  ];

  Future<void> settles(ComicSession session) =>
      session.settled.timeout(const Duration(seconds: 20));

  String folderOf(File file) {
    final stat = file.statSync();
    return comicFolderOf(cache, file.path, stat.size, stat.modified);
  }

  group('opening', () {
    test(
      'gives the pages, the key and what the comic says of itself',
      () async {
        final file = zip(
          12,
          more: {
            'ComicInfo.xml': testComicInfo(
              '<Series>S</Series><Manga>Yes</Manga>',
            ),
          },
        );
        final session = await open(file.path);
        expect(session.pageCount, 12);
        expect(session.names.first, 'p000.png');
        expect(session.names.last, 'p011.png');
        expect(session.pages, hasLength(12));
        expect(session.info?.series, 'S');
        expect(session.info?.manga, ComicManga.yes);
        expect(session.key, startsWith('sha256:'));
        expect(session.costly, isFalse);
        expect(session.path, file.path);
        expect(session.isClosed, isFalse);
      },
    );

    test('the key is the same for another copy of the same comic', () async {
      final first = await open(zip(5).path);
      final copy = await open(zip(5, name: 'renamed.cbz').path);
      expect(copy.key, first.key);
      expect((await open(zip(6, name: 'six.cbz').path)).key, isNot(first.key));
    });

    test('two sessions have two ids', () async {
      final a = await open(zip(2).path);
      final b = await open(zip(2, name: 'b.cbz').path);
      expect(a.id, isNot(b.id));
    });

    test('refuses what is not a comic', () async {
      final file = File(p.join(dir.path, 'x.cbz'))
        ..writeAsBytesSync(List.filled(300, 5));
      await expectLater(
        ComicSession.open(file.path, cache),
        throwsA(
          isA<ComicRefused>().having(
            (e) => e.reason,
            'reason',
            ComicRefusal.notAComic,
          ),
        ),
      );
      final empty = writeTestComic(p.join(dir.path, 'e.cbz'), {'a.txt': 'x'});
      await expectLater(
        ComicSession.open(empty.path, cache),
        throwsA(
          isA<ComicRefused>().having(
            (e) => e.reason,
            'reason',
            ComicRefusal.noPages,
          ),
        ),
      );
    });

    test('says a file that is not there is not', () async {
      await expectLater(
        ComicSession.open(p.join(dir.path, 'absent.cbz'), cache),
        throwsA(isA<FileSystemException>()),
      );
    });
  });

  group('the pages', () {
    test('are the bytes of their entries', () async {
      final session = await open(zip(8).path);
      for (var i = 0; i < 8; i++) {
        expect(await session.page(i), testPng(10 + i, 20), reason: '$i');
      }
    });

    test('are served in any order, and many at once', () async {
      final session = await open(zip(8).path);
      final pages = await Future.wait([
        for (final i in [6, 0, 7, 3, 3]) session.page(i),
      ]);
      expect(pages[0], testPng(16, 20));
      expect(pages[1], testPng(10, 20));
      expect(pages[2], testPng(17, 20));
      expect(pages[3], testPng(13, 20));
      expect(pages[4], testPng(13, 20));
    });

    test('are bytes that can be kept: each its own', () async {
      final session = await open(zip(3).path);
      final first = await session.page(0);
      final again = await session.page(0);
      expect(identical(first, again), isFalse);
      first[0] = 0;
      expect((await session.page(0))[0], 0x89);
    });

    test('a page out of range is a range error', () async {
      final session = await open(zip(3).path);
      await expectLater(session.page(3), throwsRangeError);
      await expectLater(session.page(-1), throwsRangeError);
    });

    test('a RAR comic gives the bytes of its entries', () async {
      final session = await open(_fixture('synthetic_comic.cbr'));
      final archive = await ComicArchive.open(_fixture('synthetic_comic.cbr'));
      for (var i = 0; i < 3; i++) {
        expect(await session.page(i), await archive.pageBytes(i));
      }
      await archive.close();
      expect(session.costly, isFalse);
      expect(session.info?.series, 'Synthetic');
      await settles(session);
      // Their pictures are not pictures: nothing to measure.
      expect(session.sizes.value, [null, null, null]);
    });
  });

  group('the sizes', () {
    test('fill in as the background pass measures the pages', () async {
      final session = await open(zip(40).path);
      final seen = <int>[];
      session.sizes.addListener(
        () => seen.add(session.sizes.value.whereType<PictureSize>().length),
      );
      await settles(session);
      expect(session.sizes.value, shapes(40));
      expect(seen.last, 40);
      expect(seen, orderedEquals([...seen]..sort()));
    });

    test('a list is a new one at each batch', () async {
      final session = await open(zip(4).path);
      final before = session.sizes.value;
      await settles(session);
      expect(identical(session.sizes.value, before), isFalse);
      expect(before, [null, null, null, null]);
    });

    test('a size a decoded page reports is kept, until the pass has its own '
        '(#1420)', () async {
      final session = await open(
        zip(3).path,
        passDelay: const Duration(milliseconds: 300),
      );
      expect(session.sizes.value, [null, null, null]);
      var heard = 0;
      session.sizes.addListener(() => heard++);
      session.learnSize(2, (width: 12, height: 20));
      expect(session.sizes.value, [null, null, (width: 12, height: 20)]);
      expect(heard, 1);
      // A size known is not replaced, and a page that is not one is none.
      session
        ..learnSize(2, (width: 99, height: 99))
        ..learnSize(7, (width: 1, height: 1))
        ..learnSize(-1, (width: 1, height: 1));
      expect(session.sizes.value, [null, null, (width: 12, height: 20)]);
      expect(heard, 1);
      await settles(session);
      expect(session.sizes.value, shapes(3));
    });

    test('a page that is not a picture has none, and the others do', () async {
      final session = await open(
        writeTestComic(p.join(dir.path, 'm.cbz'), {
          'p1.png': testPng(10, 11),
          'p2.png': const [1, 2, 3, 4],
          'p3.jpg': testJpeg(12, 13),
          'p4.webp': testWebp(14, 15),
        }).path,
      );
      await settles(session);
      expect(session.sizes.value, [
        (width: 10, height: 11),
        null,
        (width: 12, height: 13),
        (width: 14, height: 15),
      ]);
    });

    test('a page asked for jumps the pass', () async {
      // 80 pages, a step every 25 ms: the pass takes two seconds.
      final session = await open(
        zip(80).path,
        passDelay: const Duration(milliseconds: 25),
      );
      expect(await session.page(79), testPng(89, 20));
      final known = session.sizes.value.whereType<PictureSize>().length;
      expect(known, lessThan(40));
      await settles(session);
      expect(session.sizes.value, shapes(80));
    });

    test(
      'a page asked for during the pass is served between two steps',
      () async {
        final session = await open(
          zip(60).path,
          passDelay: const Duration(milliseconds: 20),
        );
        for (final i in [30, 5, 59, 0]) {
          final watch = Stopwatch()..start();
          expect(await session.page(i), testPng(10 + i, 20));
          expect(watch.elapsed, lessThan(const Duration(milliseconds: 500)));
        }
        await settles(session);
        expect(session.sizes.value, shapes(60));
      },
    );
  });

  group('the page the reader is on', () {
    test('is served ahead of the pages asked for before it', () async {
      // Page 0 is too large to be read in one turn of the worker, so the
      // requests waiting behind it are all heard before it is served.
      final session = await open(
        writeTestComic(p.join(dir.path, 'f.cbz'), {
          'p000.bin': Uint8List(40 << 20),
          for (var i = 1; i < 30; i++)
            'p${i.toString().padLeft(3, '0')}.png': testPng(10 + i, 20),
        }).path,
      );
      // The pass first: a step of it in flight when the requests come lets
      // them all in before the focus, and the newest is then served first,
      // as it should be. A worker at rest takes page 0 the moment it comes.
      await settles(session);
      // Paused while it is asked: a loaded machine can stop this isolate
      // between two requests for longer than page 0 takes, and the worker
      // would go on to page 1 before it is told of the focus.
      final paused = session.worker.pause();
      final done = <int>[];
      Future<void> ask(int index) =>
          session.page(index).then<void>((_) => done.add(index));
      final all = [for (var i = 0; i <= 20; i++) ask(i)];
      // Neither the first asked nor the last: first in first out would serve
      // it late, and so would last in first out.
      session.focus(10, 11);
      session.worker.resume(paused);
      await Future.wait(all);
      expect(done, hasLength(21));
      expect(done.indexOf(10), lessThan(done.indexOf(1)));
      expect(done.indexOf(10), lessThan(done.indexOf(20)));
      expect(done.indexOf(11), lessThan(done.indexOf(19)));
    });

    test(
      'is told to a session that is open, and to none that is closed',
      () async {
        final session = await open(zip(5).path);
        session
          ..focus(0, 1)
          ..focus(3, 3);
        expect(await session.page(3), testPng(13, 20));
        await session.close();
        session.focus(0, 0);
      },
    );
  });

  group('the cache of a cheap archive', () {
    test('holds the manifest once the pass is done, and no page', () async {
      final file = zip(6);
      final session = await open(file.path);
      await settles(session);
      final folder = Directory(folderOf(file));
      final names = [for (final e in folder.listSync()) p.basename(e.path)]
        ..sort();
      // The heartbeat of an open comic is there beside them.
      expect(names, ['.open', '.used', 'manifest.json']);
    });

    test('a second open needs no pass and no archive', () async {
      final file = zip(30);
      final first = await open(file.path);
      await settles(first);
      await first.close();

      final second = await open(file.path);
      expect(second.sizes.value, shapes(30));
      expect(second.holdsArchive, isFalse);
      await second.settled.timeout(const Duration(seconds: 2));
      expect(second.key, first.key);
      expect(second.names, first.names);
      // The archive is opened when a page needs it.
      expect(await second.page(7), testPng(17, 20));
      expect(second.holdsArchive, isTrue);
    });

    test('keeps what the comic says of itself', () async {
      final file = zip(
        3,
        more: {
          'ComicInfo.xml': testComicInfo(
            '<Manga>YesAndRightToLeft</Manga>'
            '<Pages><Page Image="1" DoublePage="True"/></Pages>',
          ),
        },
      );
      final first = await open(file.path);
      await settles(first);
      await first.close();
      final second = await open(file.path);
      expect(second.info, first.info);
      expect(second.info?.doublePages, {1});
    });

    test('is not used for a comic that changed', () async {
      final file = zip(3);
      final first = await open(file.path);
      await settles(first);
      await first.close();
      zip(5);
      file.setLastModifiedSync(DateTime.now().add(const Duration(minutes: 1)));
      final second = await open(file.path);
      expect(second.pageCount, 5);
      expect(second.sizes.value, [null, null, null, null, null]);
    });

    test('a manifest that is damaged is read again from the archive', () async {
      final file = zip(4);
      final first = await open(file.path);
      await settles(first);
      await first.close();
      File(p.join(folderOf(file), 'manifest.json')).writeAsStringSync('{"v');
      final second = await open(file.path);
      expect(second.pageCount, 4);
      await settles(second);
      expect(second.sizes.value, shapes(4));
    });
  });

  group('a costly archive', () {
    test('is read once into the cache, then closed', () async {
      final file = File(_fixture('real_pages.cb7'));
      final session = await open(file.path);
      expect(session.costly, isTrue);
      expect(session.pageCount, 3);
      await settles(session);

      expect(session.holdsArchive, isFalse);
      expect(session.sizes.value, [
        (width: 8, height: 12),
        (width: 16, height: 10),
        (width: 6, height: 9),
      ]);
      final folder = folderOf(file);
      for (var i = 0; i < 3; i++) {
        expect(
          cachedPageFile(folder, i).readAsBytesSync(),
          [testPng(8, 12), testPng(16, 10), testPng(6, 9)][i],
        );
      }
      expect(File(p.join(folder, 'manifest.json')).existsSync(), isTrue);
    });

    test(
      'serves its pages from the cache once the archive is closed',
      () async {
        final session = await open(_fixture('real_pages.cb7'));
        await settles(session);
        expect(session.holdsArchive, isFalse);
        expect(await session.page(2), testPng(6, 9));
        expect(await session.page(0), testPng(8, 12));
        // Never reopened: the archive is not what answered.
        expect(session.holdsArchive, isFalse);
      },
    );

    test(
      'a page asked for before the pass reaches it is read, and kept',
      () async {
        final file = File(_fixture('real_pages.cb7'));
        final session = await open(
          file.path,
          passDelay: const Duration(milliseconds: 200),
        );
        expect(session.holdsArchive, isTrue);
        expect(await session.page(2), testPng(6, 9));
        expect(cachedPageFile(folderOf(file), 2).existsSync(), isTrue);
        await settles(session);
        expect(session.holdsArchive, isFalse);
        expect(session.sizes.value[2], (width: 6, height: 9));
      },
    );

    test(
      'a second open reads the manifest and the pages from the cache',
      () async {
        final file = File(_fixture('real_pages.cb7'));
        final first = await open(file.path);
        await settles(first);
        await first.close();

        final second = await open(file.path);
        expect(second.holdsArchive, isFalse);
        expect(second.sizes.value, [
          (width: 8, height: 12),
          (width: 16, height: 10),
          (width: 6, height: 9),
        ]);
        await second.settled.timeout(const Duration(seconds: 2));
        expect(await second.page(1), testPng(16, 10));
        expect(second.holdsArchive, isFalse);
        expect(second.info?.manga, ComicManga.yesAndRightToLeft);
      },
    );

    test(
      'a page missing from the cache is read again, and the rest is not',
      () async {
        final file = File(_fixture('real_pages.cb7'));
        final first = await open(file.path);
        await settles(first);
        await first.close();
        final folder = folderOf(file);
        cachedPageFile(folder, 1).deleteSync();

        final second = await open(file.path);
        expect(second.holdsArchive, isTrue);
        await settles(second);
        expect(cachedPageFile(folder, 1).readAsBytesSync(), testPng(16, 10));
        expect(second.holdsArchive, isFalse);
        expect(await second.page(1), testPng(16, 10));
      },
    );

    test(
      'a comic closed before its pass is done is read on from the cache',
      () async {
        final file = File(_fixture('real_pages.cb7'));
        final first = await open(
          file.path,
          passDelay: const Duration(milliseconds: 300),
        );
        expect(await first.page(0), testPng(8, 12));
        await first.close();
        final folder = folderOf(file);
        expect(cachedPageFile(folder, 0).existsSync(), isTrue);

        final second = await open(file.path);
        await settles(second);
        expect(second.sizes.value, [
          (width: 8, height: 12),
          (width: 16, height: 10),
          (width: 6, height: 9),
        ]);
        for (var i = 0; i < 3; i++) {
          expect(cachedPageFile(folder, i).existsSync(), isTrue);
        }
      },
    );
  });

  group('the cache', () {
    test(
      'keeps its folders within their number, the open one never one taken',
      () async {
        Directory(cache).createSync(recursive: true);
        final now = DateTime.now();
        for (var i = 0; i < comicCacheMaxFolders + 5; i++) {
          final folder = Directory(p.join(cache, 'old$i'))..createSync();
          File(p.join(folder.path, '.used'))
            ..writeAsBytesSync(const [])
            ..setLastModifiedSync(now.subtract(Duration(hours: 1000 - i)));
        }
        final file = zip(3);
        final session = await open(file.path);
        await settles(session);
        final left = [
          for (final entry in Directory(cache).listSync())
            p.basename(entry.path),
        ];
        expect(left, hasLength(comicCacheMaxFolders));
        expect(left, contains(p.basename(folderOf(file))));
        // The oldest went, the newest stayed.
        expect(left, isNot(contains('old0')));
        expect(left, contains('old${comicCacheMaxFolders + 4}'));
      },
    );

    test(
      'marks the folder of an open comic, and unmarks it on close',
      () async {
        final file = zip(3);
        final session = await open(file.path);
        await settles(session);
        expect(comicFolderInUse(folderOf(file)), isTrue);
        await session.close();
        expect(comicFolderInUse(folderOf(file)), isFalse);
        expect(Directory(folderOf(file)).existsSync(), isTrue);
      },
    );

    test(
      'spares the folder of a comic open elsewhere when it prunes',
      () async {
        Directory(cache).createSync(recursive: true);
        final first = zip(3);
        final other = zip(2, name: 'b.cbz');
        final mine = await open(first.path);
        await settles(mine);
        // The one open is the oldest of the cache, and the cache is over its
        // number: it is the one that would go.
        File(p.join(folderOf(first), '.used')).setLastModifiedSync(
          DateTime.now().subtract(const Duration(days: 900)),
        );
        final now = DateTime.now();
        for (var i = 0; i < comicCacheMaxFolders; i++) {
          final folder = Directory(p.join(cache, 'old$i'))..createSync();
          File(p.join(folder.path, '.used'))
            ..writeAsBytesSync(const [])
            ..setLastModifiedSync(now.subtract(Duration(hours: 1000 - i)));
        }
        final session = await open(other.path);
        await settles(session);
        expect(Directory(folderOf(first)).existsSync(), isTrue);
        expect(Directory(folderOf(other)).existsSync(), isTrue);
        expect(Directory(p.join(cache, 'old0')).existsSync(), isFalse);
      },
    );
  });

  group('closing', () {
    test('ends the isolate and lets the file go', () async {
      final file = zip(5);
      final session = await open(file.path);
      await session.page(0);
      await session.close();
      expect(session.isClosed, isTrue);
      // On Windows an archive left open could not be deleted.
      file.deleteSync();
    });

    test('closed completes once the worker of a closing session has ended '
        '(#1446)', () async {
      final file = zip(5);
      final session = await open(file.path);
      await session.page(0);
      // As a pane does on dispose: the close is not awaited.
      unawaited(session.close());
      await ComicSession.closed();
      // The worker has ended, so closing again has nothing to wait for: it
      // completes before a timer of no length fires.
      await session.close().timeout(Duration.zero);
      file.deleteSync();
    });

    test('closing twice is fine', () async {
      final session = await open(zip(2).path);
      await session.close();
      await session.close();
    });

    test('a page asked for after it fails', () async {
      final session = await open(zip(2).path);
      await session.close();
      await expectLater(session.page(0), throwsStateError);
    });

    test('a session closed while the pass runs ends cleanly', () async {
      final file = zip(50);
      final session = await open(
        file.path,
        passDelay: const Duration(milliseconds: 20),
      );
      await session.close();
      expect(session.holdsArchive, isFalse);
      file.deleteSync();
    });

    test('a page asked for is answered, or fails, when the session '
        'closes: it never hangs', () async {
      final session = await open(
        zip(50).path,
        passDelay: const Duration(milliseconds: 100),
      );
      final page = session.page(40).then<void>((_) {}, onError: (_) {});
      await session.close();
      await page.timeout(const Duration(seconds: 5));
    });
  });

  group('a damaged page', () {
    test('has no size, and the pass goes on to the others', () async {
      final good = testPng(30, 40);
      final cut = Uint8List.fromList(good.sublist(0, 12));
      final session = await open(
        writeTestComic(p.join(dir.path, 'd.cbz'), {
          'p1.png': testPng(10, 10),
          'p2.png': cut,
          'p3.png': good,
        }).path,
      );
      await settles(session);
      expect(session.sizes.value, [
        (width: 10, height: 10),
        null,
        (width: 30, height: 40),
      ]);
      expect(await session.page(1), cut);
    });

    test('a page the reader fails on keeps the comic open', () async {
      // The first page says it is packed by a method no reader has: the
      // reader throws where nothing awaits it, which must not end the worker.
      final file = zip(3);
      final bytes = file.readAsBytesSync();
      for (var i = 0; i + 4 < bytes.length; i++) {
        if (bytes[i] == 0x50 &&
            bytes[i + 1] == 0x4B &&
            bytes[i + 2] == 1 &&
            bytes[i + 3] == 2) {
          bytes[i + 10] = 0x88;
          break;
        }
      }
      bytes[8] = 0x88;
      file.writeAsBytesSync(bytes);
      final session = await open(file.path);
      await settles(session);
      expect(session.isClosed, isFalse);
      expect(session.sizes.value, [null, ...shapes(3).skip(1)]);
      await expectLater(session.page(0), throwsA(isA<FormatException>()));
      expect(await session.page(2), testPng(12, 20));
    });
  });
}

// The covers of the library's books (#1522): what is asked of the cache and
// what is made, how many at a time and in which order, what is remembered of
// a book that has none or could not be read, and what close stops.
import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/bounded_folder_cache.dart';
import 'package:niman/src/core/file_holds.dart';
import 'package:niman/src/shelf/book_kind.dart';
import 'package:niman/src/shelf/covers/book_covers.dart';
import 'package:niman/src/shelf/covers/cover_key.dart';
import 'package:niman/src/shelf/covers/cover_maker.dart';
import 'package:niman/src/shelf/covers/cover_outcome.dart';
import 'package:niman/src/shelf/shelf_book.dart';
import 'package:path/path.dart' as p;

/// A maker the test opens and closes: what it was asked for, in order, and
/// the gates the attempts wait at.
final class _Maker {
  final List<String> started = [];
  final Map<String, Completer<CoverOutcome>> gates = {};
  final Map<String, CoverTask> tasks = {};

  Future<CoverOutcome> call(CoverTask task) {
    final name = p.basename(task.path);
    started.add(name);
    tasks[name] = task;
    final gate = Completer<CoverOutcome>();
    gates[name] = gate;
    return gate.future;
  }

  /// Completes when the attempt at [name] has begun.
  Future<void> began(String name) => until(() => gates.containsKey(name));

  /// Ends the attempt at [name] with a cover whose bytes are [bytes].
  void make(String name, [List<int> bytes = const [1, 2, 3]]) =>
      gates[name]!.complete(CoverOutcome.made(Uint8List.fromList(bytes)));
}

/// Lets the event loop run, real file work included, until [condition].
Future<void> until(bool Function() condition) async {
  while (!condition()) {
    await Future<void>.delayed(Duration.zero);
  }
}

ShelfBook _book(
  int id, {
  String? fingerprint = 'x',
  String extension = 'epub',
  String? path,
}) => ShelfBook(
  id: id,
  path: path ?? 'book$id.$extension',
  kind: BookKind.of('x.$extension')!,
  fingerprint: fingerprint == 'x' ? 'fingerprint$id' : fingerprint,
);

void main() {
  late Directory dir;
  late Directory cacheDir;
  late _Maker maker;
  late FileHolds holds;
  var lookups = 0;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('niman_covers_');
    cacheDir = Directory(p.join(dir.path, 'cache'));
    maker = _Maker();
    holds = FileHolds();
    lookups = 0;
  });
  tearDown(() => dir.deleteSync(recursive: true));

  BookCovers covers({
    int concurrency = 2,
    Duration retryAfter = const Duration(minutes: 5),
  }) => BookCovers(
    root: dir.path,
    cacheDirectory: () async {
      lookups++;
      return cacheDir;
    },
    concurrency: concurrency,
    retryAfter: retryAfter,
    maker: maker.call,
    holds: holds,
  );

  Future<void> keep(String key, List<int> bytes) =>
      BoundedFolderCache(cacheDir).write(key, Uint8List.fromList(bytes));

  group('what is kept', () {
    test('a cover that is kept does not open the file', () async {
      await keep(coverKeyOfFingerprint('fingerprint1'), [7, 7]);
      final books = covers();
      final bytes = await books.request(_book(1)).bytes;
      expect(bytes, [7, 7]);
      expect(maker.started, isEmpty);
      books.close();
    });

    test('a cover made is kept for the next time', () async {
      final first = covers();
      final request = first.request(_book(1));
      await maker.began('book1.epub');
      maker.make('book1.epub', [4, 5, 6]);
      expect(await request.bytes, [4, 5, 6]);
      first.close();

      final second = covers();
      expect(await second.request(_book(1)).bytes, [4, 5, 6]);
      expect(maker.started, ['book1.epub']);
      second.close();
    });

    test('a renamed book keeps its cover, an edited one loses it', () async {
      final books = covers();
      final first = books.request(_book(1));
      await maker.began('book1.epub');
      maker.make('book1.epub');
      await first.bytes;

      final renamed = _book(1, path: 'elsewhere/new name.epub');
      expect(await books.request(renamed).bytes, [1, 2, 3]);
      expect(maker.started, ['book1.epub']);

      final edited = books.request(_book(1, fingerprint: 'changed'));
      await until(() => maker.started.length == 2);
      maker.make('book1.epub');
      await edited.bytes;
      books.close();
    });

    test('a book with no cover is remembered, and not opened again', () async {
      final books = covers();
      final first = books.request(_book(1));
      await maker.began('book1.epub');
      maker.gates['book1.epub']!.complete(const CoverOutcome.none());
      expect(await first.bytes, isNull);

      expect(await books.request(_book(1)).bytes, isNull);
      books.close();
      final fresh = covers();
      expect(await fresh.request(_book(1)).bytes, isNull);
      expect(maker.started, ['book1.epub']);
      fresh.close();
    });

    test('a failure that may pass is not remembered', () async {
      final books = covers(retryAfter: Duration.zero);
      final first = books.request(_book(1));
      await maker.began('book1.epub');
      maker.gates['book1.epub']!.complete(const CoverOutcome.failed());
      expect(await first.bytes, isNull);

      final again = books.request(_book(1));
      await until(() => maker.started.length == 2);
      maker.make('book1.epub', [9]);
      expect(await again.bytes, [9]);
      books.close();
    });

    test('a book that failed is left alone for a while', () async {
      final books = covers();
      final first = books.request(_book(1));
      await maker.began('book1.epub');
      maker.gates['book1.epub']!.complete(const CoverOutcome.failed());
      await first.bytes;

      expect(await books.request(_book(1)).bytes, isNull);
      expect(maker.started, ['book1.epub']);
      books.close();
    });

    test('a maker that throws is a failure', () async {
      final books = BookCovers(
        root: dir.path,
        cacheDirectory: () async => cacheDir,
        maker: (_) => throw StateError('boom'),
        holds: holds,
      );
      expect(await books.request(_book(1)).bytes, isNull);
      expect(cacheDir.existsSync() && cacheDir.listSync().isNotEmpty, isFalse);
      books.close();
    });

    test('the folder is looked for and made on first use', () async {
      final books = covers();
      expect(lookups, 0);
      expect(cacheDir.existsSync(), isFalse);
      final request = books.request(_book(1));
      await maker.began('book1.epub');
      maker.make('book1.epub');
      await request.bytes;
      expect(lookups, 1);
      expect(cacheDir.existsSync(), isTrue);
      books.close();
    });
  });

  group('a book that has no fingerprint yet', () {
    test('is kept by its path, size and time', () async {
      final file = File(p.join(dir.path, 'plain.epub'))
        ..writeAsBytesSync([1, 2, 3]);
      final books = covers();
      final book = _book(1, fingerprint: null, path: 'plain.epub');
      final first = books.request(book);
      await maker.began('plain.epub');
      maker.make('plain.epub', [8]);
      expect(await first.bytes, [8]);

      expect(await books.request(book).bytes, [8]);
      expect(maker.started, ['plain.epub']);

      // The file changed: it is another cover.
      file.writeAsBytesSync([1, 2, 3, 4, 5]);
      final changed = books.request(book);
      await until(() => maker.started.length == 2);
      maker.make('plain.epub');
      await changed.bytes;
      books.close();
    });

    test('is kept in a namespace of its own', () async {
      final file = File(p.join(dir.path, 'plain.epub'))
        ..writeAsBytesSync([1, 2, 3]);
      final byFile = await coverKeyOfFile(file.path);
      expect(byFile, startsWith('p'));
      expect(coverKeyOfFingerprint(file.path), startsWith('f'));
      expect(byFile, isNot(coverKeyOfFingerprint(file.path)));
    });

    test('a file that is not there has no cover just now', () async {
      final books = covers();
      final request = books.request(
        _book(1, fingerprint: null, path: 'gone.epub'),
      );
      expect(await request.bytes, isNull);
      expect(maker.started, isEmpty);
      books.close();
    });
  });

  group('a book that gets its fingerprint', () {
    File plain() =>
        File(p.join(dir.path, 'plain.epub'))..writeAsBytesSync([1, 2, 3]);
    ShelfBook without() => _book(1, fingerprint: null, path: 'plain.epub');
    ShelfBook with_() => _book(1, fingerprint: 'arrived', path: 'plain.epub');

    Future<Uint8List?> made(BookCovers books, List<int> bytes) async {
      final request = books.request(without());
      await maker.began('plain.epub');
      maker.make('plain.epub', bytes);
      return await request.bytes;
    }

    test('finds the cover made under its file, without opening it', () async {
      plain();
      final books = covers();
      expect(await made(books, [8]), [8]);

      expect(await books.request(with_()).bytes, [8]);
      expect(maker.started, ['plain.epub']);
      books.close();
    });

    test('keeps it under its fingerprint from then on', () async {
      final file = plain();
      final books = covers();
      await made(books, [8]);
      await books.request(with_()).bytes;
      books.close();

      // The file's own key is gone with the file; the fingerprint's is not.
      file.deleteSync();
      final fresh = covers();
      expect(await fresh.request(with_()).bytes, [8]);
      expect(maker.started, ['plain.epub']);
      fresh.close();
    });

    test('finds that the book has no cover, too', () async {
      plain();
      final books = covers();
      final first = books.request(without());
      await maker.began('plain.epub');
      maker.gates['plain.epub']!.complete(const CoverOutcome.none());
      await first.bytes;

      expect(await books.request(with_()).bytes, isNull);
      expect(maker.started, ['plain.epub']);
      books.close();
      final fresh = covers();
      expect(await fresh.request(with_()).bytes, isNull);
      expect(maker.started, ['plain.epub']);
      fresh.close();
    });

    test('does not take a cover made for the file as it was', () async {
      final file = plain();
      final books = covers();
      await made(books, [8]);
      file.writeAsBytesSync([1, 2, 3, 4, 5, 6]);

      final changed = books.request(with_());
      await until(() => maker.started.length == 2);
      maker.make('plain.epub', [9]);
      expect(await changed.bytes, [9]);
      books.close();
    });

    test(
      'joins the cover being made, and it is kept under the fingerprint',
      () async {
        final file = plain();
        final books = covers();
        final first = books.request(without());
        await maker.began('plain.epub');
        final second = books.request(with_());
        maker.make('plain.epub', [7]);
        expect(await first.bytes, [7]);
        expect(await second.bytes, [7]);
        expect(maker.started, ['plain.epub']);
        books.close();

        file.deleteSync();
        final fresh = covers();
        expect(await fresh.request(with_()).bytes, [7]);
        expect(maker.started, ['plain.epub']);
        fresh.close();
      },
    );

    test('is not given the cover being made of the file as it was', () async {
      final file = plain();
      final old = Completer<CoverOutcome>();
      final begun = Completer<void>();
      var made = 0;
      final books = BookCovers(
        root: dir.path,
        cacheDirectory: () async => cacheDir,
        maker: (_) {
          if (made++ > 0) {
            return Future.value(CoverOutcome.made(Uint8List.fromList([9])));
          }
          begun.complete();
          return old.future;
        },
        holds: holds,
      );
      final first = books.request(without());
      await begun.future;
      // The book is given a cover, and read again, before that one is done.
      file.writeAsBytesSync([1, 2, 3, 4, 5, 6]);
      final changed = books.request(with_());
      old.complete(const CoverOutcome.none());
      expect(await first.bytes, isNull);
      expect(await changed.bytes, [9]);
      books.close();

      final fresh = covers();
      expect(await fresh.request(with_()).bytes, [9]);
      expect(maker.started, isEmpty);
      fresh.close();
    });

    test('joins the cover waiting to be made', () async {
      plain();
      final books = covers(concurrency: 1);
      final blocker = books.request(_book(9));
      await maker.began('book9.epub');
      final first = books.request(without());
      final second = books.request(with_());
      maker.make('book9.epub');
      await blocker.bytes;
      await maker.began('plain.epub');
      maker.make('plain.epub', [7]);
      expect(await first.bytes, [7]);
      expect(await second.bytes, [7]);
      expect(maker.started, ['book9.epub', 'plain.epub']);
      books.close();
    });

    test(
      'is made once when the old request is given up as the new asks',
      () async {
        plain();
        final books = covers(concurrency: 1);
        final blocker = books.request(_book(9));
        await maker.began('book9.epub');
        // A tile whose book got its fingerprint: the old request is given up
        // and the new one asks, in the same frame.
        final old = books.request(without())..cancel();
        final fresh = books.request(with_());
        expect(await old.bytes, isNull);
        maker.make('book9.epub');
        await blocker.bytes;
        await maker.began('plain.epub');
        maker.make('plain.epub', [7]);
        expect(await fresh.bytes, [7]);
        expect(maker.started, ['book9.epub', 'plain.epub']);
        books.close();
      },
    );

    test(
      'is made once when the old request is given up after the new asks',
      () async {
        plain();
        final books = covers();
        final old = books.request(without());
        await maker.began('plain.epub');
        final fresh = books.request(with_());
        old.cancel();
        maker.make('plain.epub', [7]);
        expect(await fresh.bytes, [7]);
        expect(maker.started, ['plain.epub']);
        books.close();
      },
    );

    test(
      'a failure of the file is not retried under its fingerprint',
      () async {
        plain();
        final books = covers();
        final first = books.request(without());
        await maker.began('plain.epub');
        maker.gates['plain.epub']!.complete(const CoverOutcome.failed());
        await first.bytes;
        expect(await books.request(with_()).bytes, isNull);
        expect(maker.started, ['plain.epub']);
        books.close();
      },
    );
  });

  group('what is made at once', () {
    test('two requests for one book share the work', () async {
      final books = covers();
      final a = books.request(_book(1));
      final b = books.request(_book(1, path: 'copy of 1.epub'));
      await maker.began('book1.epub');
      await pumpEventQueue();
      expect(maker.started, hasLength(1));
      maker.make('book1.epub', [5]);
      expect(await a.bytes, [5]);
      expect(await b.bytes, [5]);
      books.close();
    });

    test('one of two askers giving up leaves the work', () async {
      final books = covers(concurrency: 1);
      final blocker = books.request(_book(9));
      await maker.began('book9.epub');
      final a = books.request(_book(1));
      final b = books.request(_book(1));
      a.cancel();
      maker.make('book9.epub');
      await blocker.bytes;
      await maker.began('book1.epub');
      expect(maker.started, ['book9.epub', 'book1.epub']);
      maker.make('book1.epub');
      expect(await b.bytes, [1, 2, 3]);
      books.close();
    });

    test('at most two are made at a time', () async {
      final books = covers();
      final requests = [for (var i = 1; i <= 5; i++) books.request(_book(i))];
      await until(() => maker.started.length == 2 && books.waiting == 3);
      maker.make(maker.started.first);
      await until(() => maker.started.length == 3);
      for (final request in requests) {
        request.cancel();
      }
      books.close();
    });

    test('the one asked for last goes first', () async {
      final books = covers(concurrency: 1);
      final first = books.request(_book(1));
      await maker.began('book1.epub');
      final rest = [
        for (final id in [2, 3, 4]) books.request(_book(id)),
      ];
      await until(() => books.waiting == 3);
      maker.make('book1.epub');
      await first.bytes;
      await maker.began('book4.epub');
      maker.make('book4.epub');
      await maker.began('book3.epub');
      maker.make('book3.epub');
      await maker.began('book2.epub');
      maker.make('book2.epub');
      for (final request in rest) {
        await request.bytes;
      }
      expect(maker.started, [
        'book1.epub',
        'book4.epub',
        'book3.epub',
        'book2.epub',
      ]);
      books.close();
    });

    test('one asked for again is the newest', () async {
      final books = covers(concurrency: 1);
      final first = books.request(_book(1));
      await maker.began('book1.epub');
      final rest = [
        books.request(_book(2)),
        books.request(_book(3)),
        books.request(_book(2)),
      ];
      await until(() => books.waiting == 2);
      maker.make('book1.epub');
      await first.bytes;
      await maker.began('book2.epub');
      expect(maker.started, ['book1.epub', 'book2.epub']);
      maker.make('book2.epub');
      await maker.began('book3.epub');
      maker.make('book3.epub');
      for (final request in rest) {
        await request.bytes;
      }
      books.close();
    });

    test('a cancelled one that has not begun is never made', () async {
      final books = covers(concurrency: 1);
      final blocker = books.request(_book(1));
      await maker.began('book1.epub');
      final waiting = books.request(_book(2))..cancel();
      expect(await waiting.bytes, isNull);
      maker.make('book1.epub');
      await blocker.bytes;
      await pumpEventQueue();
      expect(maker.started, ['book1.epub']);
      books.close();
    });

    test('a cancelled one that has begun is kept all the same', () async {
      final books = covers();
      final request = books.request(_book(1));
      await maker.began('book1.epub');
      request.cancel();
      maker.make('book1.epub', [3]);
      expect(await request.bytes, [3]);
      expect(await books.request(_book(1)).bytes, [3]);
      expect(maker.started, ['book1.epub']);
      books.close();
    });

    test('a comic in a RAR or a 7z is made alone', () async {
      final books = covers()
        ..request(_book(1, extension: 'cb7'))
        ..request(_book(2, extension: 'cbr'))
        ..request(_book(3));
      // The second archive waits for the first; the EPUB does not.
      await until(() => maker.started.length == 2 && books.waiting == 1);
      expect(maker.started, contains('book3.epub'));
      final archive = maker.started.firstWhere((name) => name != 'book3.epub');
      maker.make(archive);
      await until(() => maker.started.length == 3);
      expect(maker.started.toSet(), {'book1.cb7', 'book2.cbr', 'book3.epub'});
      books.close();
    });
  });

  group('the end', () {
    test('close stops the work, and nothing is written after', () async {
      final books = covers();
      final running = books.request(_book(1));
      final waiting = books.request(_book(2));
      await maker.began('book1.epub');
      await maker.began('book2.epub');
      final third = books.request(_book(3));
      await pumpEventQueue();
      books.close();
      expect(await running.bytes, isNull);
      expect(await waiting.bytes, isNull);
      expect(await third.bytes, isNull);
      expect(maker.tasks['book1.epub']!.abort.isRaised, isTrue);

      maker.make('book1.epub');
      await pumpEventQueue();
      expect(cacheDir.existsSync(), isFalse);
      expect(maker.started, hasLength(2));
    });

    test('a request after close is answered with none', () async {
      final books = covers()..close();
      expect(await books.request(_book(1)).bytes, isNull);
      expect(maker.started, isEmpty);
    });

    test('a rename waits for the file to be let go of', () async {
      final books = covers();
      final request = books.request(_book(1));
      await maker.began('book1.epub');
      final path = maker.tasks['book1.epub']!.path;

      var moved = false;
      final operation = holds.around([path], () async => moved = true);
      await pumpEventQueue();
      // The word is raised; the file is still being read.
      expect(maker.tasks['book1.epub']!.abort.isRaised, isTrue);
      expect(moved, isFalse);

      maker.gates['book1.epub']!.complete(const CoverOutcome.failed());
      await operation;
      expect(moved, isTrue);

      // Given back, the cover is made again.
      await until(() => maker.started.length == 2);
      maker.make('book1.epub', [6]);
      expect(await request.bytes, [6]);
      books.close();
    });

    test('a cover finished when the file is asked for is kept', () async {
      final books = covers();
      final request = books.request(_book(1));
      await maker.began('book1.epub');
      final path = maker.tasks['book1.epub']!.path;
      final operation = holds.around([path], () async {});
      await pumpEventQueue();
      maker.make('book1.epub', [2]);
      await operation;
      expect(await request.bytes, [2]);
      expect(maker.started, ['book1.epub']);
      books.close();
    });

    test('a book read is no longer held', () async {
      final books = covers();
      final request = books.request(_book(1));
      await maker.began('book1.epub');
      final path = maker.tasks['book1.epub']!.path;
      maker.make('book1.epub');
      await request.bytes;
      expect(holds.holding(path), isEmpty);
      books.close();
    });
  });
}

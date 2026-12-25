// The thumbnails of the attachments (#1580): which files have one, what is
// asked of the cache and what is made, how many at a time and in which order,
// what gives the file back, what is remembered of a picture that has none, and
// what a thumbnail is.
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:niman/src/attachments/attachment.dart';
import 'package:niman/src/attachments/attachment_kind.dart';
import 'package:niman/src/attachments/thumbnails/attachment_thumbnails.dart';
import 'package:niman/src/attachments/thumbnails/thumbnail_maker.dart';
import 'package:niman/src/core/file_holds.dart';
import 'package:niman/src/shelf/covers/cover_abort.dart';
import 'package:niman/src/shelf/covers/cover_outcome.dart';
import 'package:path/path.dart' as p;

import '../fakes/cover_pictures.dart';

/// A maker the test opens and closes: the names asked for, in order, and the
/// gates the attempts wait at.
final class _Maker {
  final List<String> started = [];
  final Map<String, Completer<CoverOutcome>> gates = {};
  final Map<String, CoverAbort> aborts = {};

  Future<CoverOutcome> call(String path, CoverAbort abort) {
    final name = p.basename(path);
    started.add(name);
    aborts[name] = abort;
    return (gates[name] = Completer<CoverOutcome>()).future;
  }

  void make(String name, List<int> bytes) =>
      gates[name]!.complete(CoverOutcome.made(Uint8List.fromList(bytes)));
}

/// Lets the event loop run, real file work included, until [condition].
Future<void> _until(bool Function() condition) async {
  while (!condition()) {
    await Future<void>.delayed(Duration.zero);
  }
}

void main() {
  late Directory dir;
  late Directory cacheDir;
  late _Maker maker;
  late FileHolds holds;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('niman_thumbs_');
    cacheDir = Directory(p.join(dir.path, 'cache'));
    maker = _Maker();
    holds = FileHolds();
  });
  tearDown(() => dir.deleteSync(recursive: true));

  AttachmentThumbnails thumbnails({
    ThumbnailMaker? by,
    int concurrency = 2,
    Duration retryAfter = const Duration(minutes: 5),
  }) {
    final made = AttachmentThumbnails(
      root: dir.path,
      cacheDirectory: () async => cacheDir,
      concurrency: concurrency,
      retryAfter: retryAfter,
      maker: by ?? maker.call,
      holds: holds,
    );
    addTearDown(made.close);
    return made;
  }

  /// The row of the file at [path], as the disk has it when it is there.
  Attachment row(String path) {
    final stat = File(p.joinAll([dir.path, ...p.url.split(path)])).statSync();
    return Attachment(
      id: 1,
      path: path,
      kind: AttachmentKind.of(path),
      isBook: false,
      uses: 0,
      size: stat.size,
      modified: stat.modified,
    );
  }

  Attachment put(String path, [List<int> bytes = const [1, 2, 3]]) {
    File(p.joinAll([dir.path, ...p.url.split(path)]))
      ..createSync(recursive: true)
      ..writeAsBytesSync(bytes);
    return row(path);
  }

  group('the files that have one', () {
    test('are told by the extension, whatever its case', () {
      expect(AttachmentThumbnails.canShow(put('a/IMG.JPG')), isTrue);
      expect(AttachmentThumbnails.canShow(put('drawing.svg')), isTrue);
      expect(AttachmentThumbnails.canShow(put('scan.tiff')), isFalse);
      expect(AttachmentThumbnails.canShow(put('png')), isFalse);
    });

    test('a file that is no picture is not read', () async {
      final thumbs = thumbnails();
      expect(await thumbs.request(put('song.mp3')).bytes, isNull);
      expect(maker.started, isEmpty);
      expect(cacheDir.existsSync(), isFalse);
    });
  });

  group('what is kept', () {
    test('a thumbnail is made once, then read from the cache', () async {
      final file = put('photos/a.png');
      final first = thumbnails();
      final request = first.request(file);
      await _until(() => maker.started.isNotEmpty);
      maker.make('a.png', [7, 8]);
      expect(await request.bytes, [7, 8]);
      expect(await first.request(file).bytes, [7, 8]);
      first.close();

      expect(await thumbnails().request(file).bytes, [7, 8]);
      expect(maker.started, ['a.png']);
    });

    test('a file of another size or another date gets its own', () async {
      final thumbs = thumbnails();
      Future<void> remade(Attachment file, int times, int byte) async {
        final request = thumbs.request(file);
        await _until(() => maker.started.length == times);
        maker.make('a.png', [byte]);
        expect(await request.bytes, [byte]);
      }

      await remade(put('a.png'), 1, 1);
      final longer = put('a.png', [1, 2, 3, 4]);
      await remade(longer, 2, 2);
      File(p.join(dir.path, 'a.png'))
          .setLastModifiedSync(longer.modified.add(const Duration(hours: 1)));
      await remade(row('a.png'), 3, 3);
    });

    test('a changed file does not take the work begun before', () async {
      final thumbs = thumbnails();
      final before = thumbs.request(put('a.png'));
      await _until(() => maker.started.length == 1);
      final gate = maker.gates['a.png']!;
      final after = thumbs.request(put('a.png', [1, 2, 3, 4]));
      await _until(() => maker.started.length == 2);
      maker.make('a.png', [2]);
      expect(await after.bytes, [2]);
      gate.complete(CoverOutcome.made(Uint8List.fromList([1])));
      expect(await before.bytes, [1]);
    });

    test('a failure is left alone for a while, then tried again', () async {
      final file = put('a.png');
      Future<void> fails(AttachmentThumbnails thumbs, int times) async {
        final request = thumbs.request(file);
        await _until(() => maker.started.length == times);
        maker.gates['a.png']!.complete(const CoverOutcome.failed());
        expect(await request.bytes, isNull);
      }

      final patient = thumbnails();
      await fails(patient, 1);
      expect(await patient.request(file).bytes, isNull);
      expect(maker.started, hasLength(1));

      final prompt = thumbnails(retryAfter: Duration.zero);
      await fails(prompt, 2);
      final again = prompt.request(file);
      await _until(() => maker.started.length == 3);
      maker.make('a.png', [9]);
      expect(await again.bytes, [9]);
    });

    test('a file that is gone has none just now', () async {
      final file = put('a.png');
      File(p.join(dir.path, 'a.png')).deleteSync();
      expect(await thumbnails().request(file).bytes, isNull);
      expect(maker.started, isEmpty);
    });
  });

  group('what is made at once', () {
    test('two requests for one file share the work', () async {
      final file = put('a.png');
      final thumbs = thumbnails();
      final requests = [thumbs.request(file), thumbs.request(file)];
      await _until(() => maker.started.isNotEmpty);
      maker.make('a.png', [5]);
      for (final request in requests) {
        expect(await request.bytes, [5]);
      }
      expect(maker.started, ['a.png']);
    });

    test('at most two are made at a time', () async {
      final thumbs = thumbnails();
      for (var i = 0; i < 5; i++) {
        thumbs.request(put('$i.png'));
      }
      await _until(() => maker.started.length + thumbs.waiting == 5);
      expect(maker.started, hasLength(2));
      maker.make(maker.started.first, [1]);
      await _until(() => maker.started.length == 3);
      expect(thumbs.waiting, 2);
    });

    test('the one asked for last goes first, and a cancelled one never '
        'begins', () async {
      final thumbs = thumbnails(concurrency: 1);
      final first = thumbs.request(put('0.png'));
      await _until(() => maker.started.isNotEmpty);
      final rest = [for (var i = 1; i < 5; i++) thumbs.request(put('$i.png'))];
      await _until(() => thumbs.waiting == 4);
      rest[2].cancel();
      expect(await rest[2].bytes, isNull);

      maker.make('0.png', [1]);
      await first.bytes;
      for (final (name, request) in [
        ('4.png', rest[3]),
        ('2.png', rest[1]),
        ('1.png', rest[0]),
      ]) {
        await _until(() => maker.gates.containsKey(name));
        maker.make(name, [1]);
        await request.bytes;
      }
      expect(maker.started, ['0.png', '4.png', '2.png', '1.png']);
    });

    test('a rename waits for the read to end, and the thumbnail is made once '
        'the file is given back', () async {
      final thumbs = thumbnails();
      final request = thumbs.request(put('a.png'));
      await _until(() => maker.started.isNotEmpty);

      var ran = false;
      final operation = holds.around([
        p.join(dir.path, 'a.png'),
      ], () async => ran = true);
      await maker.aborts['a.png']!.whenRaised;
      expect(ran, isFalse);
      maker.gates['a.png']!.complete(const CoverOutcome.failed());
      await operation;
      expect(ran, isTrue);

      await _until(() => maker.started.length == 2);
      maker.make('a.png', [6]);
      expect(await request.bytes, [6]);
      expect(holds.holding(dir.path), isEmpty);
    });

    test('close gives up what is under way and what waits', () async {
      final thumbs = thumbnails(concurrency: 1);
      final running = thumbs.request(put('a.png'));
      await _until(() => maker.started.isNotEmpty);
      final waiting = thumbs.request(put('b.png'));
      await _until(() => thumbs.waiting == 1);

      thumbs.close();
      expect(await running.bytes, isNull);
      expect(await waiting.bytes, isNull);
      expect(maker.aborts['a.png']!.isRaised, isTrue);
      expect(await thumbs.request(put('c.png')).bytes, isNull);

      // The hold goes when the work under way has ended; nothing is kept.
      maker.make('a.png', [1]);
      await _until(() => holds.holding(dir.path).isEmpty);
      expect(maker.started, ['a.png']);
      expect(cacheDir.existsSync(), isFalse);
    });
  });

  group('a thumbnail', () {
    test('fits a square, the aspect kept, and is never larger: a narrow one '
        'keeps enough of its short side', () {
      expect(thumbnailSizeFor(4000, 3000), (width: 640, height: 480));
      expect(thumbnailSizeFor(3000, 4000), (width: 480, height: 640));
      expect(thumbnailSizeFor(30, 20), (width: 30, height: 20));
      expect(thumbnailSizeFor(1080, 5400), (width: 320, height: 1600));
      expect(thumbnailSizeFor(1, 20000), (width: 1, height: 2048));
    });

    Future<Uint8List?> made(List<int> bytes, [String name = 'a.png']) =>
        thumbnails(by: makeThumbnail).request(put(name, bytes)).bytes;

    test('is a small JPEG of the picture', () async {
      final jpeg = await made(solidPng(1280, 960));
      expect(jpegSize(jpeg!), (640, 480));
      final (red, green, _) = jpegPixel(jpeg, 300, 200);
      expect(red, closeTo(200, 4));
      expect(green, closeTo(40, 4));
    });

    test('of an SVG is as sharp as a large picture, however small', () async {
      final jpeg = await made(
        utf8.encode(
          '<svg xmlns="http://www.w3.org/2000/svg" width="24" height="12"> '
          '<rect width="24" height="12" fill="#c82828"/></svg>',
        ),
        'a.svg',
      );
      expect(jpegSize(jpeg!), (640, 320));
      expect(jpegPixel(jpeg, 300, 200).$1, closeTo(200, 4));
      expect(jpegPixel(jpeg, 300, 200).$2, closeTo(40, 4));
    });

    test('has white behind what is transparent', () async {
      final jpeg = await made(solidPng(20, 20, alpha: 0));
      expect(jpegSize(jpeg!), (20, 20));
      expect(jpegPixel(jpeg, 10, 10).$1, greaterThan(250));
      expect(jpegPixel(jpeg, 10, 10).$2, greaterThan(250));
    });

    test('is the first frame of an animation', () async {
      img.Image frame(int red, int blue) =>
          img.Image(width: 16, height: 16)..clear(img.ColorRgb8(red, 0, blue));
      final moving = frame(250, 0)..addFrame(frame(0, 250));
      final jpeg = await made(img.encodeGif(moving), 'a.gif');
      final (red, _, blue) = jpegPixel(jpeg!, 8, 8);
      expect(red, greaterThan(200));
      expect(blue, lessThan(50));
    });

    test('stands as the photo does, by its orientation', () async {
      final photo = img.Image(width: 80, height: 40)
        ..clear(img.ColorRgb8(10, 200, 10));
      photo.exif.imageIfd.orientation = 6;
      final jpeg = await made(img.encodeJpg(photo), 'a.jpg');
      expect(jpegSize(jpeg!), (40, 80));
    });

    for (final (what, bytes) in [
      ('does not decode', Uint8List(200)),
      ('declares gigabytes', hostilePng(30000, 30000)),
      ('is empty', Uint8List(0)),
    ]) {
      test('is none for a picture that $what, read once', () async {
        final file = put('a.png', bytes);
        var reads = 0;
        final thumbs = thumbnails(
          by: (path, abort) {
            reads++;
            return makeThumbnail(path, abort);
          },
        );
        expect(await thumbs.request(file).bytes, isNull);
        expect(await thumbs.request(file).bytes, isNull);
        expect(reads, 1);
      });
    }

    test('is none for a file over the bound, read once', () async {
      File(p.join(dir.path, 'a.bmp')).openSync(mode: FileMode.write)
        ..truncateSync(thumbnailSourceMaxBytes + 1)
        ..closeSync();
      var reads = 0;
      final thumbs = thumbnails(
        by: (path, abort) {
          reads++;
          return makeThumbnail(path, abort);
        },
      );
      expect(await thumbs.request(row('a.bmp')).bytes, isNull);
      expect(await thumbs.request(row('a.bmp')).bytes, isNull);
      expect(reads, 1);
    });

    test('a file within the bound is read whole', () async {
      put('a.bmp', [1, 2, 3]);
      final path = p.join(dir.path, 'a.bmp');
      expect(await readThumbnailSource(path, maxBytes: 3), [1, 2, 3]);
      expect(await readThumbnailSource(path, maxBytes: 2), isNull);
    });

    test('a file that cannot be read is a failure, not a none', () async {
      final outcome = await makeThumbnail(
        p.join(dir.path, 'gone.png'),
        CoverAbort(),
      );
      expect(outcome.didFail, isTrue);
    });
  });
}

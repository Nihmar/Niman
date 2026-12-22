// Setting the cover of a library's book: any picture made one a book can
// have, and the book written, put in its place and indexed — or left alone,
// with the reason.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:niman/src/comic/picture_size.dart';
import 'package:niman/src/core/disk_stamp.dart';
import 'package:niman/src/epub/cover/epub_cover_picture.dart';
import 'package:niman/src/epub/cover/epub_cover_prepare.dart';
import 'package:niman/src/epub/cover/epub_cover_save.dart';
import 'package:niman/src/epub/draft/epub_draft.dart';
import 'package:niman/src/epub/edit/epub_edit_refusal.dart';
import 'package:niman/src/epub/editing/epub_edit_session.dart';
import 'package:niman/src/epub/rewrite/epub_rewrite_result.dart';
import 'package:niman/src/library/note_op_seams.dart' show FileReplacement;
import 'package:niman/src/library/session.dart' show NoteOperations;
import 'package:niman/src/reading/book_location.dart';
import 'package:niman/src/shelf/covers/epub_cover.dart';
import 'package:path/path.dart' as p;

import '../fakes/cover_pictures.dart';
import '../fakes/epub_library.dart';
import '../fakes/epub_zip.dart';
import '../fakes/zip_builder.dart';

/// A WebP of one pixel.
final Uint8List _webp = base64.decode(
  'UklGRhoAAABXRUJQVlA4TA0AAAAvAAAAEAcQERGIiP4HAA==',
);

Matcher _refusedFor(EpubCoverPictureProblem problem) => throwsA(
  isA<EpubCoverPictureRefused>().having((e) => e.problem, 'problem', problem),
);

/// Operations that cannot write.
final class _FullDisk implements NoteOperations {
  @override
  Future<FileReplacement> replaceFileWith(
    String path,
    File temp, {
    DiskStamp? unchanged,
  }) => throw FileSystemException('no space left', path);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  group('the picture', () {
    test(
      'a JPEG, a PNG and a GIF of a fair size are taken as they are',
      () async {
        final gif = Uint8List.fromList(
          img.encodeGif(img.Image(width: 30, height: 40)),
        );
        for (final (bytes, extension, size) in [
          (solidJpeg(300, 480), '.jpg', (300, 480)),
          (solidPng(200, 320), '.png', (200, 320)),
          (gif, '.gif', (30, 40)),
        ]) {
          final cover = await prepareEpubCover(bytes);
          expect(cover.bytes, bytes, reason: extension);
          expect(cover.extension, extension);
          expect((cover.width, cover.height), size);
        }
      },
    );

    test('one that is too large is scaled to fit, as a JPEG', () async {
      final cover = await prepareEpubCover(solidPng(2000, 6400));
      expect(cover.extension, '.jpg');
      expect(cover.mediaType, 'image/jpeg');
      expect((cover.width, cover.height), (800, 2560));
      expect(jpegSize(cover.bytes), (800, 2560));
      final wide = await prepareEpubCover(solidJpeg(3200, 1000));
      expect((wide.width, wide.height), (1600, 500));
    });

    test('a WebP and a BMP become a JPEG', () async {
      final bmp = Uint8List.fromList(
        img.encodeBmp(img.Image(width: 30, height: 40)),
      );
      for (final (bytes, size) in [(_webp, (1, 1)), (bmp, (30, 40))]) {
        final cover = await prepareEpubCover(bytes);
        expect(cover.extension, '.jpg');
        expect(jpegSize(cover.bytes), size);
      }
    });

    test('a JPEG lying on its side is stood up', () async {
      // Blue on the left and red on the right, to be turned a quarter
      // clockwise: blue is then at the top.
      final picture = img.Image(width: 80, height: 40);
      for (final pixel in picture) {
        pixel.setRgb(pixel.x < 40 ? 0 : 250, 0, pixel.x < 40 ? 250 : 0);
      }
      picture.exif.imageIfd.orientation = 6;
      final bytes = Uint8List.fromList(img.encodeJpg(picture, quality: 95));
      expect(pictureSizeOf(bytes), (width: 80, height: 40));
      final cover = await prepareEpubCover(bytes);
      expect((cover.width, cover.height), (40, 80));
      expect(jpegSize(cover.bytes), (40, 80));
      final (_, _, top) = jpegPixel(cover.bytes, 20, 10);
      final (bottom, _, _) = jpegPixel(cover.bytes, 20, 70);
      expect(top, greaterThan(200));
      expect(bottom, greaterThan(200));
      expect(img.decodeJpg(cover.bytes)!.exif.imageIfd.hasOrientation, isFalse);
    });

    test('what is no picture is refused, whatever it says it is', () async {
      final torn = solidPng(300, 400);
      for (final bytes in [
        Uint8List(0),
        utf8.encode('<html><body>Not found</body></html>'),
        utf8.encode('<svg xmlns="http://www.w3.org/2000/svg"/>'),
        Uint8List.sublistView(torn, 0, 40),
      ]) {
        await expectLater(
          prepareEpubCover(bytes),
          _refusedFor(EpubCoverPictureProblem.notAPicture),
        );
      }
    });

    test(
      'one that declares too much is refused before it is decoded',
      () async {
        await expectLater(
          prepareEpubCover(hostilePng(30000, 30000)),
          _refusedFor(EpubCoverPictureProblem.tooLarge),
        );
      },
    );

    test('a file that weighs too much is not read', () async {
      final dir = Directory.systemTemp.createTempSync('niman_cover_file_');
      addTearDown(() => dir.deleteSync(recursive: true));
      final file = File(p.join(dir.path, 'a.jpg'));
      file.openSync(mode: FileMode.write)
        ..truncateSync(epubCoverSourceBytes + 1)
        ..closeSync();
      await expectLater(
        readCoverFile(file.path),
        _refusedFor(EpubCoverPictureProblem.tooLarge),
      );
    });
  });

  group('the book', () {
    late EpubTestLibrary lib;
    late EpubCoverPicture cover;

    setUp(() async {
      lib = await EpubTestLibrary.make();
      cover = await prepareEpubCover(solidJpeg(300, 480));
    });
    tearDown(() => lib.dispose());

    Future<EpubRewriteResult> set({NoteOperations? ops}) => setEpubCover(
      root: lib.root.path,
      relativePath: epubTestRel,
      picture: cover,
      ops: ops ?? lib.ops,
      drafts: lib.drafts,
    );

    /// The book is the bytes it was, with nothing left beside it.
    Future<void> expectUntouched(Future<void> Function() act) async {
      final before = File(lib.bookPath).readAsBytesSync();
      await act();
      expect(File(lib.bookPath).readAsBytesSync(), before);
      expect(
        Directory(p.dirname(lib.bookPath))
            .listSync()
            .map((f) => p.basename(f.path)),
        ['Dune.epub'],
      );
    }

    Matcher failsFor(EpubRewriteProblem problem, [EpubEditRefusal? refusal]) =>
        isA<EpubNotRewritten>()
            .having((r) => r.problem, 'problem', problem)
            .having((r) => r.refusal, 'refusal', refusal);

    test('it has the cover; the old one is in the trash', () async {
      final before = File(lib.bookPath).readAsBytesSync();
      expect(
        await set(),
        isA<EpubRewritten>().having((r) => r.trashed, 'trashed', isTrue),
      );
      expect(await epubCoverPicture(lib.bookPath), cover.bytes);
      final trash = Directory(p.join(lib.root.path, '.trash'))
          .listSync()
          .whereType<File>()
          .where((file) => file.path.endsWith('.epub'))
          .single;
      expect(trash.readAsBytesSync(), before);
      expect(
        Directory(p.dirname(lib.bookPath))
            .listSync()
            .map((f) => p.basename(f.path)),
        ['Dune.epub'],
      );
    });

    test('where the reader is and the highlights stay', () async {
      const place = EpubLocation(chapter: epubTestOne, line: 2);
      await lib.positions.write(epubTestRel, place);
      final note = File(p.join(lib.root.path, 'Dune - Annotation.md'))
        ..writeAsStringSync(
          '> long sentence about quokkas\n\n'
          '[Dune](Books/Dune.epub#${place.toFragment()})\n',
        );
      final text = note.readAsStringSync();
      expect(await set(), isA<EpubRewritten>());
      expect(await lib.positions.read(epubTestRel), place);
      expect(note.readAsStringSync(), text);
    });

    test('a book being edited is left alone', () async {
      final session = EpubEditSession(
        path: lib.bookPath,
        root: lib.root.path,
        relativePath: epubTestRel,
        chapters: const [epubTestOne, epubTestTwo],
        cacheDir: p.join(lib.device.path, 'cache'),
        drafts: lib.drafts,
      )..editing = true;
      addTearDown(() => session.editing = false);
      await expectUntouched(() async {
        expect(await set(), failsFor(EpubRewriteProblem.unsavedChanges));
      });
    });

    test('so is one with changes kept and not saved', () async {
      await lib.drafts.write(
        EpubDraft(
          root: lib.root.path,
          path: epubTestRel,
          size: 1,
          modifiedMs: 1,
          chapters: const {
            epubTestOne: DraftChapter(original: 'a\n', edited: 'b\n'),
          },
          savedAt: DateTime.now(),
        ),
      );
      await expectUntouched(() async {
        expect(await set(), failsFor(EpubRewriteProblem.unsavedChanges));
      });
    });

    test('a book with DRM is refused', () async {
      buildZip(
        epubParts(
          metaInf: {
            'encryption.xml': encryptionXml({
              'OEBPS/c1.xhtml': 'http://www.w3.org/2001/04/xmlenc#aes256-cbc',
            }),
          },
        ),
      ).writeTo(lib.bookPath);
      await expectUntouched(() async {
        expect(
          await set(),
          failsFor(EpubRewriteProblem.refused, EpubEditRefusal.protected),
        );
      });
    });

    test('a damaged book is refused', () async {
      final bytes = File(lib.bookPath).readAsBytesSync();
      File(lib.bookPath).writeAsBytesSync(bytes.sublist(0, bytes.length ~/ 2));
      await expectUntouched(() async {
        expect(
          await set(),
          failsFor(EpubRewriteProblem.refused, EpubEditRefusal.notABook),
        );
      });
    });

    test('a book that cannot be written says so, and is as it was', () async {
      await expectUntouched(() async {
        expect(
          await set(ops: _FullDisk()),
          failsFor(EpubRewriteProblem.unwritable),
        );
      });
    });
  });
}

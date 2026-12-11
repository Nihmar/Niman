// Rotating and cropping a picture (#1480): the pixels that come of an edit,
// the formats it is written in, and the frame that is dragged to crop.
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:niman/src/core/picture_changes.dart';
import 'package:niman/src/ui/picture_crop_overlay.dart';
import 'package:niman/src/ui/picture_edit.dart';
import 'package:niman/src/ui/picture_edit_save.dart';
import 'package:path/path.dart' as p;

import '../fakes/fake_library_session.dart';

/// A picture 4 wide and 2 high: a red pixel at the top left, a blue one at
/// the bottom right, every other one white.
Uint8List _picture({String format = 'png'}) {
  final image = img.Image(width: 4, height: 2);
  img.fill(image, color: img.ColorRgb8(255, 255, 255));
  image
    ..setPixelRgb(0, 0, 255, 0, 0)
    ..setPixelRgb(3, 1, 0, 0, 255);
  return switch (format) {
    'jpg' => Uint8List.fromList(img.encodeJpg(image)),
    'gif' => Uint8List.fromList(img.encodeGif(image)),
    'bmp' => Uint8List.fromList(img.encodeBmp(image)),
    _ => Uint8List.fromList(img.encodePng(image)),
  };
}

img.Image _decode(Uint8List bytes) => img.decodeImage(bytes)!;

bool _is(img.Pixel pixel, int r, int g, int b) =>
    pixel.r == r && pixel.g == g && pixel.b == b;

void main() {
  group('rotating', () {
    test('a quarter turn clockwise puts the top left at the top right', () {
      final turned = _decode(
        applyPictureEdit(
          _picture(),
          const PictureEdit(quarterTurns: 1),
          extension: '.png',
        ),
      );
      expect((turned.width, turned.height), (2, 4));
      expect(_is(turned.getPixel(1, 0), 255, 0, 0), isTrue);
      expect(_is(turned.getPixel(0, 3), 0, 0, 255), isTrue);
    });

    test('a quarter turn the other way, and a half turn', () {
      final left = _decode(
        applyPictureEdit(
          _picture(),
          const PictureEdit(quarterTurns: -1),
          extension: '.png',
        ),
      );
      expect(_is(left.getPixel(0, 3), 255, 0, 0), isTrue);
      final half = _decode(
        applyPictureEdit(
          _picture(),
          const PictureEdit(quarterTurns: 2),
          extension: '.png',
        ),
      );
      expect((half.width, half.height), (4, 2));
      expect(_is(half.getPixel(3, 1), 255, 0, 0), isTrue);
    });
  });

  group('cropping', () {
    test('keeps the part the fractions name, of the turned picture', () {
      final cut = _decode(
        applyPictureEdit(
          _picture(),
          const PictureEdit(crop: Rect.fromLTRB(0.5, 0, 1, 1)),
          extension: '.png',
        ),
      );
      expect((cut.width, cut.height), (2, 2));
      expect(_is(cut.getPixel(1, 1), 0, 0, 255), isTrue);

      final both = _decode(
        applyPictureEdit(
          _picture(),
          const PictureEdit(quarterTurns: 1, crop: Rect.fromLTRB(0, 0.5, 1, 1)),
          extension: '.png',
        ),
      );
      // Turned it is 2 by 4; its lower half is 2 by 2, the blue pixel at its
      // bottom left.
      expect((both.width, both.height), (2, 2));
      expect(_is(both.getPixel(0, 1), 0, 0, 255), isTrue);
    });

    test('with nothing left is refused', () {
      expect(
        () => applyPictureEdit(
          _picture(),
          const PictureEdit(crop: Rect.fromLTRB(0.5, 0.5, 0.5, 0.9)),
          extension: '.png',
        ),
        throwsFormatException,
      );
    });

    test('that is the whole picture, or no turn, changes nothing to it', () {
      expect(const PictureEdit().isIdentity, isTrue);
      expect(const PictureEdit(quarterTurns: 4).isIdentity, isTrue);
      expect(
        const PictureEdit(crop: Rect.fromLTRB(0, 0, 1, 1)).isIdentity,
        isTrue,
      );
      expect(const PictureEdit(quarterTurns: 1).isIdentity, isFalse);
      expect(
        const PictureEdit(crop: Rect.fromLTRB(0, 0, 0.5, 1)).isIdentity,
        isFalse,
      );
    });
  });

  group('the format', () {
    test('a PNG, a JPEG and a BMP are written back as they are', () {
      for (final (format, ext, first) in [
        ('png', '.png', 0x89),
        ('jpg', '.jpg', 0xFF),
        ('bmp', '.bmp', 0x42),
      ]) {
        expect(keepsFormat(ext), isTrue);
        final out = applyPictureEdit(
          _picture(format: format),
          const PictureEdit(quarterTurns: 1),
          extension: ext,
        );
        expect(out.first, first, reason: format);
        expect(_decode(out).width, 2, reason: format);
      }
    });

    test('a GIF or a WebP is written as a PNG', () {
      expect(keepsFormat('.gif'), isFalse);
      expect(keepsFormat('.webp'), isFalse);
      expect(editedExtension('.gif'), '.png');
      final out = applyPictureEdit(
        _picture(format: 'gif'),
        const PictureEdit(quarterTurns: 1),
        extension: '.gif',
      );
      expect(out.sublist(0, 4), [0x89, 0x50, 0x4E, 0x47]);
    });

    test('bytes that are no picture are refused', () {
      expect(
        () => applyPictureEdit(
          Uint8List.fromList([1, 2, 3]),
          const PictureEdit(quarterTurns: 1),
          extension: '.png',
        ),
        throwsFormatException,
      );
    });

    test('a picture on disk is edited on an isolate', () async {
      final dir = Directory.systemTemp.createTempSync('niman_pic_edit_');
      addTearDown(() => dir.deleteSync(recursive: true));
      final file = File(p.join(dir.path, 'a.png'))
        ..writeAsBytesSync(_picture());
      final out = await editPicture(
        file.path,
        const PictureEdit(quarterTurns: 1),
      );
      expect(_decode(out).height, 4);
    });
  });

  group('the frame', () {
    const whole = Rect.fromLTRB(0, 0, 1, 1);
    const size = Size(200, 100);

    test('takes the corner a touch is near, else the body, else nothing', () {
      const frame = Rect.fromLTRB(0.25, 0.25, 0.75, 0.75);
      expect(cropGripAt(frame, size, const Offset(52, 27)), CropGrip.topLeft);
      expect(
        cropGripAt(frame, size, const Offset(148, 74)),
        CropGrip.bottomRight,
      );
      expect(cropGripAt(frame, size, const Offset(100, 50)), CropGrip.body);
      expect(cropGripAt(frame, size, const Offset(5, 5)), isNull);
    });

    test('a corner moves its two edges, kept in the picture', () {
      final moved = dragCrop(whole, CropGrip.topLeft, const Offset(0.2, 0.3));
      expect(moved, const Rect.fromLTRB(0.2, 0.3, 1, 1));
      final past = dragCrop(
        whole,
        CropGrip.bottomRight,
        const Offset(0.5, 0.5),
      );
      expect(past, whole);
    });

    test('is never thinner than the least side', () {
      final squeezed = dragCrop(whole, CropGrip.topLeft, const Offset(2, 2));
      expect(squeezed.width, closeTo(minCropSide, 1e-9));
      expect(squeezed.height, closeTo(minCropSide, 1e-9));
      expect(squeezed.right, 1);
      expect(squeezed.bottom, 1);
    });

    test('moves whole by its body, and stays inside the picture', () {
      const frame = Rect.fromLTRB(0.2, 0.2, 0.6, 0.6);
      final moved = dragCrop(frame, CropGrip.body, const Offset(0.1, -0.1));
      expect(moved.left, closeTo(0.3, 1e-9));
      expect(moved.top, closeTo(0.1, 1e-9));
      expect(moved.right, closeTo(0.7, 1e-9));
      expect(moved.bottom, closeTo(0.5, 1e-9));
      final far = dragCrop(frame, CropGrip.body, const Offset(5, 5));
      expect(far.right, closeTo(1, 1e-9));
      expect(far.bottom, closeTo(1, 1e-9));
      expect(far.width, closeTo(0.4, 1e-9));
    });
  });

  group('saving into the library', () {
    TestWidgetsFlutterBinding.ensureInitialized();
    late Directory dir;
    late FakeLibrarySession session;
    setUp(() async {
      dir = Directory.systemTemp.createTempSync('niman_pic_save_');
      session = FakeLibrarySession();
      await session.open(dir.path, create: false);
      File(p.join(dir.path, 'pic.png')).writeAsBytesSync(_picture());
      await session.seedFile('pic.png');
    });
    tearDown(() => dir.deleteSync(recursive: true));

    test('a copy takes the first free name beside the original', () async {
      final bytes = Uint8List.fromList([1, 2, 3]);
      final saver = PictureSaver(session);
      final first = await saver.saveCopy(
        p.join(dir.path, 'pic.png'),
        bytes,
        '.png',
      );
      final second = await saver.saveCopy(
        p.join(dir.path, 'pic.png'),
        bytes,
        '.png',
      );
      expect([first, second], ['pic_1.png', 'pic_2.png']);
      expect(File(p.join(dir.path, 'pic_1.png')).readAsBytesSync(), bytes);
      // The original is left as it was, and the index is told of the copies.
      expect(File(p.join(dir.path, 'pic.png')).readAsBytesSync(), _picture());
      expect(session.writtenFiles, [
        p.join(dir.path, 'pic_1.png'),
        p.join(dir.path, 'pic_2.png'),
      ]);
    });

    test("a GIF's copy is a PNG, under its own name", () async {
      File(p.join(dir.path, 'anim.gif'))
          .writeAsBytesSync(_picture(format: 'gif'));
      final name = await PictureSaver(session).saveCopy(
        p.join(dir.path, 'anim.gif'),
        Uint8List.fromList([9]),
        editedExtension('.gif'),
      );
      expect(name, 'anim.png');
    });

    test('a replacement keeps the name and puts the old one in the trash '
        'under its own name', () async {
      final bytes = Uint8List.fromList([7, 7, 7]);
      expect(await PictureSaver(session).canReplace(), isTrue);
      await PictureSaver(session).replace(p.join(dir.path, 'pic.png'), bytes);
      expect(File(p.join(dir.path, 'pic.png')).readAsBytesSync(), bytes);
      // No copy was made in the library to be deleted: the trash holds the
      // original, which a restore puts back at its own path.
      expect(await session.find('pic.png'), isNotNull);
      expect(await session.find('pic_1.png'), isNull);
      final item = (await session.trashItems()).single;
      expect(item.originalPath, 'pic.png');
    });

    test('says the picture changed, for the views that show it', () async {
      final before = PictureChanges.revision.value;
      await PictureSaver(session)
          .replace(p.join(dir.path, 'pic.png'), Uint8List.fromList([1]));
      expect(PictureChanges.revision.value, before + 1);
    });

    test('is not offered with no trash to keep the old one in', () async {
      await session.setTrashEnabled(enabled: false);
      expect(await PictureSaver(session).canReplace(), isFalse);
    });
  });
}

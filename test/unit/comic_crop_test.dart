// The picture an annotation of a comic carries (#1420): the area of a page, or
// the whole page, cut from its pixels, scaled to at most 1600 on its long side
// and encoded as a JPEG, on an isolate.
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:niman/src/comic/comic_crop.dart';

import '../fakes/comic_builder.dart';

void main() {
  /// A PNG of [width] by [height], red in its left half and blue in its right.
  Uint8List twoColours(int width, int height) {
    final picture = img.Image(width: width, height: height);
    for (final pixel in picture) {
      pixel.setRgb(
        pixel.x < width ~/ 2 ? 255 : 0,
        0,
        pixel.x < width ~/ 2 ? 0 : 255,
      );
    }
    return img.encodePng(picture);
  }

  group('the pixels of an area', () {
    test('the whole page for no area', () {
      expect(cropRectOf(400, 600, null), (x: 0, y: 0, width: 400, height: 600));
    });

    test('an area is its percents of the page', () {
      expect(cropRectOf(400, 600, (left: 25, top: 10, right: 75, bottom: 50)), (
        x: 100,
        y: 60,
        width: 200,
        height: 240,
      ));
    });

    test('an area stays inside the page, and keeps a pixel each way', () {
      expect(
        cropRectOf(10, 10, (left: 99.9, top: 0, right: 100, bottom: 0.1)),
        (x: 9, y: 0, width: 1, height: 1),
      );
    });
  });

  group('the size of the picture', () {
    test('a picture that fits is left as it is', () {
      expect(pictureSizeWithin(800, 1200, 1600), (width: 800, height: 1200));
    });

    test('a longer one is scaled down to the side, its shape kept', () {
      expect(pictureSizeWithin(2000, 3200, 1600), (width: 1000, height: 1600));
      expect(pictureSizeWithin(4000, 1000, 1600), (width: 1600, height: 400));
    });
  });

  group('the crop', () {
    test('the whole page is a JPEG of its size', () {
      final jpeg = cropPageBytes(twoColours(120, 200), null);
      final out = img.decodeJpg(jpeg)!;
      expect((out.width, out.height), (120, 200));
    });

    test('an area is cut from the pixels it covers', () {
      // The left half is red: the right half of the area is blue.
      final jpeg = cropPageBytes(twoColours(200, 100), (
        left: 40,
        top: 0,
        right: 100,
        bottom: 50,
      ));
      final out = img.decodeJpg(jpeg)!;
      expect((out.width, out.height), (120, 50));
      final left = out.getPixel(10, 25);
      final right = out.getPixel(110, 25);
      expect(left.r, greaterThan(200));
      expect(left.b, lessThan(60));
      expect(right.b, greaterThan(200));
      expect(right.r, lessThan(60));
    });

    test('a page taller than 1600 is scaled to it', () {
      final jpeg = cropPageBytes(twoColours(1000, 2400), null);
      final out = img.decodeJpg(jpeg)!;
      expect((out.width, out.height), (667, 1600));
    });

    test('what is transparent is laid on white', () {
      final clear = img.Image(width: 20, height: 20, numChannels: 4);
      final out = img.decodeJpg(cropPageBytes(img.encodePng(clear), null))!;
      expect(out.getPixel(10, 10).r, greaterThan(240));
      expect(out.getPixel(10, 10).g, greaterThan(240));
    });

    test('a picture the fixtures build is read too', () {
      final out = img.decodeJpg(cropPageBytes(testPng(40, 60), null))!;
      expect((out.width, out.height), (40, 60));
    });

    test('runs on an isolate and answers the same bytes', () async {
      final page = twoColours(200, 100);
      const area = (left: 0.0, top: 0.0, right: 50.0, bottom: 100.0);
      expect(await cropPage(page, area), cropPageBytes(page, area));
    });

    test('says so for what is not a picture', () async {
      expect(
        () => cropPageBytes(Uint8List.fromList([1, 2, 3]), null),
        throwsFormatException,
      );
      await expectLater(
        cropPage(Uint8List.fromList([1, 2, 3]), null),
        throwsFormatException,
      );
    });
  });
}

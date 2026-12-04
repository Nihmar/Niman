// A picture's size from the first bytes of its file.
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/comic/picture_size.dart';

import '../fakes/comic_builder.dart';

void main() {
  group('picture size', () {
    test('a PNG, from its IHDR', () {
      expect(pictureSizeOf(testPng(120, 3400)), (width: 120, height: 3400));
    });

    test('a JPEG, from its frame and not its Exif thumbnail', () {
      expect(pictureSizeOf(testJpeg(1600, 2400)), (width: 1600, height: 2400));
    });

    test('a progressive JPEG', () {
      expect(pictureSizeOf(testJpeg(900, 700, progressive: true)), (
        width: 900,
        height: 700,
      ));
    });

    test('a GIF', () {
      expect(pictureSizeOf(testGif(320, 200)), (width: 320, height: 200));
    });

    test('a BMP, its height positive or negative', () {
      expect(pictureSizeOf(testBmp(64, 48)), (width: 64, height: 48));
      expect(pictureSizeOf(testBmp(64, 48, topDown: true)), (
        width: 64,
        height: 48,
      ));
    });

    test('a lossy WebP', () {
      expect(pictureSizeOf(testWebp(800, 1200)), (width: 800, height: 1200));
    });

    test('a lossless WebP', () {
      expect(pictureSizeOf(testWebpLossless(801, 1201)), (
        width: 801,
        height: 1201,
      ));
    });

    test('an extended WebP', () {
      expect(pictureSizeOf(testWebpExtended(5000, 70000)), (
        width: 5000,
        height: 70000,
      ));
    });

    test('only the head is needed', () {
      final png = testPng(300, 400);
      expect(pictureSizeOf(Uint8List.sublistView(png, 0, 24)), (
        width: 300,
        height: 400,
      ));
    });

    test('a head that stops before the size says nothing', () {
      expect(
        pictureSizeOf(Uint8List.sublistView(testPng(3, 4), 0, 20)),
        isNull,
      );
      expect(
        pictureSizeOf(Uint8List.sublistView(testJpeg(3, 4), 0, 30)),
        isNull,
      );
      expect(pictureSizeOf(Uint8List(0)), isNull);
    });

    test('bytes that are not a picture say nothing', () {
      expect(pictureSizeOf(Uint8List.fromList(List.filled(64, 7))), isNull);
      expect(
        pictureSizeOf(Uint8List.fromList('hello world, text'.codeUnits)),
        isNull,
      );
    });

    test('a size of zero says nothing', () {
      expect(pictureSizeOf(testPng(0, 10)), isNull);
      expect(pictureSizeOf(testGif(10, 0)), isNull);
    });
  });
}

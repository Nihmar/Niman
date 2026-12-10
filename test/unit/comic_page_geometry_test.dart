// What the comic's pages are drawn at (#1420): the box a page is decoded in,
// where each page of a stream sits, and the zoom's arithmetic.
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/ui/comic_page_image.dart';
import 'package:niman/src/ui/comic_progress_line.dart';
import 'package:niman/src/ui/comic_stream_geometry.dart';
import 'package:niman/src/ui/comic_zoom.dart';

void main() {
  group('the size a page is decoded at', () {
    test('is the page itself when it fits the box', () {
      expect(pageDecodeSize(800, 1200, 1024, 2048), (width: 800, height: 1200));
    });

    test('is scaled down to fit the box, keeping its shape', () {
      expect(pageDecodeSize(3000, 4500, 750, 1500), (width: 750, height: 1125));
      expect(pageDecodeSize(3000, 4500, 1500, 1000), (
        width: 667,
        height: 1000,
      ));
    });

    test('is bound on one side only when the other has no bound', () {
      expect(pageDecodeSize(800, 12000, 400, 0), (width: 400, height: 6000));
      expect(pageDecodeSize(800, 1200, 0, 600), (width: 400, height: 600));
    });

    test('never holds more pixels than the cap, however deep the zoom', () {
      final size = pageDecodeSize(8000, 16000, 0, 0);
      expect(size.width * size.height, lessThanOrEqualTo(maxPagePixels));
      expect(size.height / size.width, closeTo(2, 0.01));
    });
  });

  group('the geometry of a stream', () {
    test('lays pages one under the other at their own shape', () {
      final geometry = ComicStreamGeometry.of(3, const [
        (width: 100, height: 200),
        (width: 100, height: 100),
        null,
      ], 100);
      expect(geometry.startOf(0), 0);
      expect(geometry.extentOf(0), 200);
      expect(geometry.startOf(1), 200);
      expect(geometry.extentOf(1), 100);
      // The page not measured yet takes the last shape known.
      expect(geometry.extentOf(2), 100);
      expect(geometry.total, 400);
    });

    test('takes a portrait 3:2 for pages with no shape known yet', () {
      final geometry = ComicStreamGeometry.of(2, const [], 200);
      expect(geometry.extentOf(0), 300);
      expect(geometry.total, 600);
    });

    test('finds the page at an offset and how far down it that is', () {
      final geometry = ComicStreamGeometry.of(3, const [], 100);
      expect(geometry.placeAt(0), (page: 0, fraction: 0.0));
      expect(geometry.placeAt(225), (page: 1, fraction: 0.5));
      expect(geometry.placeAt(150), (page: 1, fraction: 0.0));
      expect(geometry.placeAt(-5).page, 0);
      expect(geometry.placeAt(10000).page, 2);
    });

    test('finds the last page that starts above an offset', () {
      // Pages at 0, 150 and 300, each 150 high.
      final geometry = ComicStreamGeometry.of(3, const [], 100);
      expect(geometry.lastStartingBefore(-5), 0);
      expect(geometry.lastStartingBefore(0), 0);
      expect(geometry.lastStartingBefore(1), 0);
      // The page that ends right at the offset, as a list lays it out.
      expect(geometry.lastStartingBefore(150), 0);
      expect(geometry.lastStartingBefore(151), 1);
      expect(geometry.lastStartingBefore(450), 2);
      expect(geometry.lastStartingBefore(10000), 2);
    });

    test('of a zero-width column has no extent, so it finds the first page '
        'and no more (#1439)', () {
      final geometry = ComicStreamGeometry.of(5000, const [], 0);
      expect(geometry.total, 0);
      expect(geometry.placeAt(0), (page: 0, fraction: 0.0));
      expect(geometry.placeAt(800), (page: 0, fraction: 0.0));
      expect(geometry.lastStartingBefore(0), 0);
      expect(geometry.lastStartingBefore(800), 0);
      expect(geometry.offsetOf((page: 0, fraction: 0.5)), 0);
    });

    test('is the inverse of finding the place', () {
      final geometry = ComicStreamGeometry.of(4, const [
        (width: 10, height: 30),
        null,
        (width: 10, height: 5),
      ], 120);
      for (final offset in [0.0, 17.0, 360.0, 500.0, 700.0]) {
        final place = geometry.placeAt(offset);
        expect(geometry.offsetOf(place), closeTo(offset, 1e-9));
      }
    });

    test('is equal to another of the same extents', () {
      final a = ComicStreamGeometry.of(2, const [], 100);
      expect(a, ComicStreamGeometry.of(2, const [], 100));
      expect(a, isNot(ComicStreamGeometry.of(2, const [], 101)));
      expect(
        a,
        isNot(ComicStreamGeometry.of(2, const [(width: 1, height: 1)], 100)),
      );
    });
  });

  group('the zoom', () {
    const room = Size(400, 600);

    test('keeps the point under the fingers where it was', () {
      final zoomed = comicZoomedAt(
        comicZoomMatrix(1, Offset.zero, room),
        const Offset(300, 200),
        2,
        room,
      );
      expect(zoomed.getMaxScaleOnAxis(), 2);
      // The point at (300, 200) of the room is at (300, 200) of the screen
      // again: scale 2 with a translation of -(300, 200).
      expect(zoomed.storage[12], -300);
      expect(zoomed.storage[13], -200);
    });

    test('never shows beyond the room, nor zooms past its limits', () {
      final corner = comicZoomedAt(
        comicZoomMatrix(1, Offset.zero, room),
        const Offset(400, 600),
        100,
        room,
      );
      expect(corner.getMaxScaleOnAxis(), comicMaxZoom);
      expect(corner.storage[12], room.width * (1 - comicMaxZoom));
      final out = comicZoomedAt(corner, const Offset(10, 10), 0.1, room);
      expect(out.getMaxScaleOnAxis(), 1);
      expect(out.storage[12], 0);
      expect(out.storage[13], 0);
    });

    test('pans only inside the room', () {
      final panned = comicZoomMatrix(2, const Offset(50, -900), room);
      expect(panned.storage[12], 0);
      expect(panned.storage[13], -600);
    });
  });

  group('the progress line', () {
    test('says how far, counted by the last page in view', () {
      expect(ComicProgressLine.percentOf(11, 48), 25);
      expect(ComicProgressLine.percentOf(12, 180), 7);
      expect(ComicProgressLine.percentOf(47, 48), 100);
      expect(ComicProgressLine.percentOf(0, 0), 0);
    });

    test('maps a point of the track to a page, from the right when the '
        'comic is read from right to left', () {
      int at(double dx, {bool rtl = false}) =>
          ComicProgressLine.pageAt(dx, 100, 11, rightToLeft: rtl);
      expect(at(0), 0);
      expect(at(100), 10);
      expect(at(50), 5);
      expect(at(0, rtl: true), 10);
      expect(at(100, rtl: true), 0);
      expect(at(-20), 0);
      expect(at(500), 10);
      expect(ComicProgressLine.pageAt(10, 100, 1, rightToLeft: false), 0);
    });
  });
}

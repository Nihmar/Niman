// An area drawn on a comic's page (#1420): the rectangle of fractions a drag
// makes, the percents a link carries, and where a stream shows the page.
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/comic/comic_area.dart';
import 'package:niman/src/reading/book_location.dart';
import 'package:niman/src/ui/comic_places.dart';

void main() {
  test('a drag makes the area between its ends, whichever way it went', () {
    expect(
      areaBetween(const Offset(0.8, 0.9), const Offset(0.2, 0.3)),
      const Rect.fromLTRB(0.2, 0.3, 0.8, 0.9),
    );
  });

  test('a drag that leaves the page stops at its edge', () {
    expect(
      areaBetween(const Offset(0.5, 0.5), const Offset(1.4, -0.2)),
      const Rect.fromLTRB(0.5, 0, 1, 0.5),
    );
  });

  test('an area is one when it spans enough of the page both ways', () {
    expect(isUsableArea(const Rect.fromLTRB(0.1, 0.1, 0.5, 0.5)), isTrue);
    expect(isUsableArea(const Rect.fromLTRB(0.1, 0.1, 0.11, 0.5)), isFalse);
    expect(isUsableArea(const Rect.fromLTRB(0.1, 0.1, 0.5, 0.105)), isFalse);
  });

  test('the percents of a link are the fractions to one decimal', () {
    expect(pageAreaOf(const Rect.fromLTRB(0.52, 0.27, 0.96, 0.5)), (
      left: 52.0,
      top: 27.0,
      right: 96.0,
      bottom: 50.0,
    ));
    expect(pageAreaOf(const Rect.fromLTRB(0.1234, 0.2, 0.5678, 0.9)), (
      left: 12.3,
      top: 20.0,
      right: 56.8,
      bottom: 90.0,
    ));
  });

  test('an area that rounds to nothing is none', () {
    expect(pageAreaOf(const Rect.fromLTRB(0.5, 0.5, 0.5004, 0.8)), isNull);
  });

  test('the percents read back as the fractions they came from', () {
    const area = (left: 52.0, top: 27.0, right: 96.0, bottom: 50.0);
    expect(unitRectOf(area), const Rect.fromLTRB(0.52, 0.27, 0.96, 0.5));
  });

  test('a corner is held while the one across stays where it is', () {
    const rect = Rect.fromLTRB(0.2, 0.3, 0.6, 0.8);
    expect(ComicCorner.topLeft.of(rect), const Offset(0.2, 0.3));
    expect(ComicCorner.topLeft.oppositeOf(rect), const Offset(0.6, 0.8));
    expect(ComicCorner.bottomRight.oppositeOf(rect), const Offset(0.2, 0.3));
    expect(ComicCorner.topRight.oppositeOf(rect), const Offset(0.2, 0.8));
    expect(ComicCorner.bottomLeft.oppositeOf(rect), const Offset(0.6, 0.3));
  });

  group('where a stream shows a place', () {
    test('a page is shown from its top, as it was', () {
      expect(comicFractionOf(const PdfLocation(page: 3)), 0);
      expect(comicFractionOf(const PdfLocation(page: 3, fraction: 0.4)), 0.4);
    });

    test('an area is shown from a little above it', () {
      const area = (left: 10.0, top: 40.0, right: 50.0, bottom: 60.0);
      expect(
        comicFractionOf(const PdfLocation(page: 3, area: area)),
        closeTo(0.37, 1e-9),
      );
      const high = (left: 10.0, top: 1.0, right: 50.0, bottom: 60.0);
      expect(comicFractionOf(const PdfLocation(page: 3, area: high)), 0);
    });

    test('a comic opens on the page of the link, with its area', () {
      const area = (left: 10.0, top: 40.0, right: 50.0, bottom: 60.0);
      final place = comicStartOf(
        9,
        const PdfLocation(page: 4, area: area),
        null,
      );
      expect(place.page, 4);
      expect(place.area, area);
      expect(place.fraction, closeTo(0.37, 1e-9));
    });
  });
}

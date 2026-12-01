// What the overview ruler marks, a pixel row at a time (#1402): the pixel rows
// are held to a slow version that places each marked line by its row, over
// random notes, tracks and folds, and the cost is the track's.
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/markdown/render/ruler_pixels.dart';
import 'package:niman/src/markdown/render/source_folds.dart';

/// The pixel row each row of a note lands on when its rows are [heights] tall
/// and the track is [height] pixels for the note's whole [extent], and the
/// first row at or below each pixel row.
({List<int> pixelOf, int Function(int) rowAt}) _placed(
  List<double> heights,
  int height,
  double extent,
) {
  final pixelOf = <int>[];
  var top = 0.0;
  for (final each in heights) {
    pixelOf.add((top * height / extent).floor().clamp(0, height - 1));
    top += each;
  }
  int rowAt(int pixel) {
    var row = 0;
    while (row < pixelOf.length && pixelOf[row] < pixel) {
      row++;
    }
    return row;
  }

  return (pixelOf: pixelOf, rowAt: rowAt);
}

void main() {
  test('a line is marked where its row stands, folds taking no room', () {
    final random = math.Random(1402);
    for (var round = 0; round < 300; round++) {
      final lines = 1 + random.nextInt(400);
      final folds = SourceFolds();
      for (var i = 0; i < random.nextInt(4); i++) {
        final heading = random.nextInt(lines);
        if (!folds.isHidden(heading) && heading + 2 <= lines) {
          folds.fold(
            heading,
            heading + 1 + random.nextInt(lines - heading - 1),
          );
        }
      }
      final rows = folds.rowCount(lines);
      final height = 1 + random.nextInt(600);
      // Rows of every height: a heading, a paragraph of several wrapped rows.
      final heights = [
        for (var r = 0; r < rows; r++) 21.0 * (1 + random.nextInt(15)),
      ];
      final extent = heights.fold<double>(0, (a, b) => a + b) + 40;
      final marked = <int>{
        for (var i = 0; i < random.nextInt(30); i++) random.nextInt(lines),
      };
      final sorted = marked.toList()..sort();
      final placed = _placed(heights, height, extent);
      final pixels = rulerPixels(
        height: height,
        rows: rows,
        lines: lines,
        lineOfRow: folds.lineOf,
        rowAt: (pixel) => pixel >= height ? rows : placed.rowAt(pixel),
        layers: {RulerKind.find: (from, to) => anyLineIn(sorted, from, to)},
      );
      final expected = <int>{
        for (final line in marked) placed.pixelOf[folds.rowOf(line)],
      };
      expect(pixels.length, height);
      expect(
        <int>{
          for (var p = 0; p < height; p++)
            if (pixels[p] & RulerKind.find.bit != 0) p,
        },
        expected,
        reason: 'lines $lines rows $rows height $height marks $sorted',
      );
    }
  });

  test('each kind has its bit, and a pixel row can hold several', () {
    final pixels = rulerPixels(
      height: 4,
      rows: 4,
      lines: 4,
      lineOfRow: (row) => row,
      rowAt: (pixel) => pixel,
      layers: {
        RulerKind.heading: (from, to) => from <= 1 && 1 < to,
        RulerKind.caret: (from, to) => from <= 1 && 1 < to,
        RulerKind.spelling: (from, to) => from <= 3 && 3 < to,
      },
    );
    expect(pixels, [
      0,
      RulerKind.heading.bit | RulerKind.caret.bit,
      0,
      RulerKind.spelling.bit,
    ]);
  });

  test('a note with fewer rows than the track has pixels marks one each', () {
    final pixels = rulerPixels(
      height: 10,
      rows: 2,
      lines: 2,
      lineOfRow: (row) => row,
      rowAt: (pixel) => (pixel * 2 + 9) ~/ 10,
      layers: {RulerKind.find: (from, to) => to > from},
    );
    expect(pixels.where((mask) => mask != 0).length, 2);
    expect(pixels[0], isNot(0));
    expect(pixels[5], isNot(0));
  });

  test(
    'a million lines are asked about as many times as the track is tall',
    () {
      var asked = 0;
      final pixels = rulerPixels(
        height: 800,
        rows: 1000000,
        lines: 1000000,
        lineOfRow: (row) => row,
        rowAt: (pixel) => (pixel * 1000000 + 799) ~/ 800,
        layers: {
          RulerKind.find: (from, to) {
            asked++;
            return from.isEven;
          },
        },
      );
      expect(asked, 800);
      expect(pixels.length, 800);
    },
  );

  test('anyLineIn is a lower bound over the sorted lines', () {
    const lines = [3, 7, 7, 20];
    expect(anyLineIn(lines, 0, 3), isFalse);
    expect(anyLineIn(lines, 0, 4), isTrue);
    expect(anyLineIn(lines, 4, 7), isFalse);
    expect(anyLineIn(lines, 7, 8), isTrue);
    expect(anyLineIn(lines, 21, 99), isFalse);
    expect(anyLineIn(const <int>[], 0, 99), isFalse);
  });
}

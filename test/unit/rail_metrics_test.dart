// The rail is measured in one place — its width in each of its states,
// where the panels start and where the title bar's toggle is centred.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/ui/island.dart';
import 'package:niman/src/ui/rail/rail_metrics.dart';

void main() {
  final pointer = ThemeData(visualDensity: VisualDensity.compact);
  final touch = ThemeData();

  test("a pointer's rail is 80 px with its names and 42 without", () {
    const labelled = RailMetrics(touch: false, labelled: true);
    const compact = RailMetrics(touch: false, labelled: false);
    expect(labelled.width, 80);
    expect(compact.width, 42);
    expect(labelled.panelStart, 80 + Island.gap);
    expect(compact.panelStart, 42 + Island.gap);
    // The glyphs sit in the middle of what the items take, past the margin.
    expect(labelled.glyphCentre, 4 + 76 / 2);
    expect(compact.glyphCentre, 4 + 38 / 2);
  });

  test("a thumb's rail keeps its width with the names and without", () {
    const labelled = RailMetrics(touch: true, labelled: true);
    const compact = RailMetrics(touch: true, labelled: false);
    expect(labelled.width, 88);
    expect(compact.width, 88);
    expect(labelled.glyphCentre, 44);
  });

  test("the window's height alone decides the names of a pointer's rail", () {
    const places = 9;
    final need = RailMetrics.labelledHeight(places);
    RailMetrics at(double height) =>
        RailMetrics.of(pointer, windowHeight: height, destinations: places);
    expect(at(need).labelled, isTrue);
    expect(at(need - 1).labelled, isFalse);
    expect(at(need - 1).width, 42);
    // Fewer places need less room.
    expect(RailMetrics.labelledHeight(5), lessThan(need));
  });

  test("a touch device is a thumb's whatever the height", () {
    final short = RailMetrics.of(touch, windowHeight: 200, destinations: 9);
    expect(short.touch, isTrue);
    expect(short.width, 88);
  });
}

// The phone's two columns (#535): where the order puts each tile, and which
// place a dragged one is nearest to.
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/home/home_column_placement.dart';

const double _gap = 10;

HomeColumnBox _full(double height) => (columns: 2, height: height);
HomeColumnBox _half(double height) => (columns: 1, height: height);

List<(int, double)> _place(List<HomeColumnBox> boxes) => [
  for (final p in placeHomeColumn(boxes, gap: _gap).places) (p.column, p.top),
];

void main() {
  group('placeHomeColumn', () {
    test('full tiles stand one under the other', () {
      expect(_place([_full(100), _full(50), _full(20)]), [
        (0, 0),
        (0, 110),
        (0, 170),
      ]);
      expect(
        placeHomeColumn([_full(100), _full(50)], gap: _gap).height,
        160,
        reason: 'no gap under the last',
      );
      expect(placeHomeColumn(const [], gap: _gap).height, 0);
    });

    test('two halves stand side by side, the first on the left', () {
      expect(_place([_half(100), _half(100), _full(50)]), [
        (0, 0),
        (1, 0),
        (0, 110),
      ]);
    });

    test('a half goes where it is free higher up', () {
      // The right one is shorter: the third stands under it.
      expect(_place([_half(210), _half(100), _half(100), _half(100)]), [
        (0, 0),
        (1, 0),
        (1, 110),
        (0, 220),
      ]);
    });

    test('a lone half leaves its other half empty, a full one under it', () {
      expect(_place([_full(50), _half(100), _full(50), _half(20)]), [
        (0, 0),
        (0, 60),
        (0, 170),
        (0, 230),
      ]);
      expect(placeHomeColumn([_half(100)], gap: _gap).height, 100);
    });

    test('a full one starts under the taller of the two columns', () {
      expect(_place([_half(100), _half(250), _full(50)]).last, (0, 260));
    });

    test('no tile starts above one before it, whatever the sizes', () {
      // Every mix of six tiles of four kinds.
      final kinds = [_full(100), _half(100), _half(210), _half(145.5)];
      for (var mix = 0; mix < 4096; mix++) {
        final boxes = [for (var i = 0; i < 6; i++) kinds[(mix >> (2 * i)) & 3]];
        final places = placeHomeColumn(boxes, gap: _gap).places;
        for (var i = 1; i < places.length; i++) {
          expect(
            places[i].top,
            greaterThanOrEqualTo(places[i - 1].top),
            reason: '$boxes at $i',
          );
        }
        // And none covers another.
        for (var i = 0; i < boxes.length; i++) {
          for (var j = 0; j < i; j++) {
            final aside =
                boxes[i].columns + boxes[j].columns == 2 &&
                places[i].column != places[j].column;
            expect(
              aside || places[i].top >= places[j].top + boxes[j].height + _gap,
              isTrue,
              reason: '$boxes: $j and $i',
            );
          }
        }
      }
    });
  });

  group('nearestHomePlace', () {
    int nearest(
      List<HomeColumnBox> others,
      HomeColumnBox moved,
      double left,
      double top, {
      int from = 0,
    }) => nearestHomePlace(
      others,
      moved,
      left: left,
      top: top,
      width: 310,
      gap: _gap,
      from: from,
    );

    test('a full tile goes where it is dragged up or down', () {
      final others = [_full(100), _full(100), _full(100)];
      expect(nearest(others, _full(100), 0, 0), 0);
      expect(nearest(others, _full(100), 0, 40), 0, reason: 'not half way');
      expect(nearest(others, _full(100), 0, 70), 1);
      expect(nearest(others, _full(100), 0, 230), 2);
      expect(nearest(others, _full(100), 0, 2000), 3, reason: 'past the last');
      expect(nearest(others, _full(100), 0, -500, from: 3), 0);
    });

    test('sideways does not matter to a full tile', () {
      final others = [_full(100), _full(100)];
      expect(nearest(others, _full(100), 200, 0), 0);
      expect(nearest(others, _full(100), -200, 110, from: 1), 1);
    });

    test('a half goes to the side it is held over', () {
      final others = [_half(100), _full(100)];
      expect(nearest(others, _half(100), 160, 0), 1, reason: 'right of it');
      expect(nearest(others, _half(100), 0, 0, from: 1), 0);
    });

    test('a tile not moved stays where it is', () {
      // Two halves of one size: before or after a full one, the place it
      // was taken from wins.
      final others = [_half(100), _half(100), _half(100)];
      for (var from = 0; from <= 3; from++) {
        final place = placeHomeColumn([
          ...others,
          _half(100),
        ], gap: _gap).places[from];
        expect(
          nearest(
            others,
            _half(100),
            place.column * 160,
            place.top,
            from: from,
          ),
          from,
        );
      }
    });
  });
}

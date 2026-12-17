// The views a comic is read in (#1420): its pages, each alone or paired with
// the next.
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/comic/comic_layout.dart';
import 'package:niman/src/comic/comic_options.dart';
import 'package:niman/src/comic/comic_spreads.dart';
import 'package:niman/src/comic/comic_view.dart';
import 'package:niman/src/comic/comic_width.dart';
import 'package:niman/src/comic/picture_size.dart';

void main() {
  ComicLayout layout({
    ComicMode mode = ComicMode.pages,
    ComicSpreads spreads = ComicSpreads.wide,
    bool coverAlone = true,
    ComicDirection direction = ComicDirection.leftToRight,
  }) => ComicLayout(
    mode: mode,
    axis: ComicAxis.horizontal,
    direction: direction,
    spreads: spreads,
    coverAlone: coverAlone,
    width: ComicWidth.automatic,
  );

  /// The views as lists of pages, as a test reads them best.
  List<List<int>> views(
    int count, {
    ComicLayout? by,
    bool wide = true,
    List<PictureSize?> sizes = const [],
    Set<int> doublePages = const {},
  }) => [
    for (final view in comicViews(
      pageCount: count,
      layout: by ?? layout(),
      wide: wide,
      sizes: sizes,
      doublePages: doublePages,
    ))
      view.pages,
  ];

  const upright = (width: 100, height: 150);
  const landscape = (width: 300, height: 150);

  group('pairs', () {
    test('the cover alone, then two by two', () {
      expect(views(7), [
        [0],
        [1, 2],
        [3, 4],
        [5, 6],
      ]);
    });

    test('an odd count leaves the last page alone', () {
      expect(views(6), [
        [0],
        [1, 2],
        [3, 4],
        [5],
      ]);
    });

    test('with no cover alone, from the first page', () {
      expect(views(5, by: layout(coverAlone: false)), [
        [0, 1],
        [2, 3],
        [4],
      ]);
    });

    test('one page is one view, none are none', () {
      expect(views(1), [
        [0],
      ]);
      expect(views(1, by: layout(coverAlone: false)), [
        [0],
      ]);
      expect(views(0), isEmpty);
    });

    test('are in reading order, whatever the direction', () {
      final rtl = views(4, by: layout(direction: ComicDirection.rightToLeft));
      expect(rtl, [
        [0],
        [1, 2],
        [3],
      ]);
    });
  });

  group('a spread', () {
    test('a page wider than tall stands alone', () {
      final sizes = [upright, upright, upright, landscape, upright, upright];
      expect(views(6, sizes: sizes), [
        [0],
        [1, 2],
        [3],
        [4, 5],
      ]);
    });

    test('restarts the pairing, leaving the page before it alone', () {
      final sizes = [upright, upright, upright, upright, landscape, upright];
      expect(views(6, by: layout(coverAlone: false), sizes: sizes), [
        [0, 1],
        [2, 3],
        [4],
        [5],
      ]);
      expect(views(6, sizes: sizes), [
        [0],
        [1, 2],
        [3],
        [4],
        [5],
      ]);
    });

    test('a page marked as a double page does the same', () {
      expect(views(6, doublePages: {2}), [
        [0],
        [1],
        [2],
        [3, 4],
        [5],
      ]);
    });

    test('is the cover, when it is the cover', () {
      expect(views(4, sizes: [landscape], doublePages: {}), [
        [0],
        [1, 2],
        [3],
      ]);
      expect(views(4, by: layout(coverAlone: false), doublePages: {0}), [
        [0],
        [1, 2],
        [3],
      ]);
    });

    test('a page of an unknown size is taken as upright', () {
      expect(views(5, sizes: [null, null, null]), [
        [0],
        [1, 2],
        [3, 4],
      ]);
      // Sizes known as far as they go: the rest are not wide.
      expect(views(5, sizes: [upright, upright]), views(5));
    });

    test('a square page is not wide', () {
      expect(views(3, sizes: [upright, (width: 100, height: 100), upright]), [
        [0],
        [1, 2],
      ]);
    });
  });

  group('the setting', () {
    test('never keeps every page alone', () {
      expect(views(4, by: layout(spreads: ComicSpreads.never)), [
        [0],
        [1],
        [2],
        [3],
      ]);
    });

    test('wide pairs on a wide screen only', () {
      expect(views(3, wide: false), [
        [0],
        [1],
        [2],
      ]);
      expect(views(3), [
        [0],
        [1, 2],
      ]);
    });

    test('always pairs on a narrow screen too', () {
      expect(views(3, by: layout(spreads: ComicSpreads.always), wide: false), [
        [0],
        [1, 2],
      ]);
    });

    test('a stream has no pairs, whatever it says', () {
      expect(
        views(
          4,
          by: layout(mode: ComicMode.stream, spreads: ComicSpreads.always),
        ),
        [
          [0],
          [1],
          [2],
          [3],
        ],
      );
    });
  });

  group('a view', () {
    test('says its pages and whether it is a pair', () {
      const single = ComicView(4);
      const pair = ComicView(4, 5);
      expect(single.isPair, isFalse);
      expect(pair.isPair, isTrue);
      expect(single.pages, [4]);
      expect(pair.pages, [4, 5]);
      expect(pair.contains(5), isTrue);
      expect(pair.contains(6), isFalse);
      expect(single.contains(5), isFalse);
      expect(const ComicView(4, 5), pair);
      expect(const ComicView(4), isNot(pair));
    });
  });

  group('viewOf', () {
    final list = comicViews(pageCount: 7, layout: layout(), wide: true);

    test('finds the view a page is in, either page of a pair', () {
      expect(comicViewOf(list, 0), 0);
      expect(comicViewOf(list, 1), 1);
      expect(comicViewOf(list, 2), 1);
      expect(comicViewOf(list, 3), 2);
      expect(comicViewOf(list, 6), 3);
    });

    test('the nearest view for a page out of range', () {
      expect(comicViewOf(list, -3), 0);
      expect(comicViewOf(list, 99), 3);
    });

    test('is nothing when there are no views', () {
      expect(comicViewOf(const [], 0), isNull);
    });

    test('agrees with every view of a long comic', () {
      final long = comicViews(
        pageCount: 1500,
        layout: layout(),
        wide: true,
        doublePages: {10, 11, 400, 999},
      );
      for (var i = 0; i < long.length; i++) {
        for (final page in long[i].pages) {
          expect(comicViewOf(long, page), i, reason: 'page $page');
        }
      }
    });
  });
}

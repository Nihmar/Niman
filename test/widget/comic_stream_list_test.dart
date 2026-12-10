// The scrolling list of a comic read as a stream (#1420): the pages it builds
// where the stream's geometry puts them.
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/ui/comic_stream_geometry.dart';
import 'package:niman/src/ui/comic_stream_list.dart';

void main() {
  /// Pumps a list of [pages] pages [width] wide on a screen 400 by 800, and
  /// says which pages it built.
  Future<Set<int>> built(
    WidgetTester tester,
    int pages,
    double width, {
    ScrollController? controller,
  }) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final seen = <int>{};
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: ComicStreamList(
          controller: controller,
          stream: ComicStreamGeometry.of(pages, const [], width),
          itemBuilder: (context, page) {
            seen.add(page);
            return SizedBox(key: ValueKey(page), height: 100);
          },
        ),
      ),
    );
    return seen;
  }

  /// What the scrolling node says to a screen reader.
  SemanticsData scrollData() => find.semantics
      .byAction(SemanticsAction.scrollUp)
      .evaluate()
      .single
      .getSemanticsData();

  group('a column with no width', () {
    testWidgets('lays out one page at most, not every page (#1439)', (
      tester,
    ) async {
      final seen = await built(tester, 5000, 0);
      expect(seen.length, lessThanOrEqualTo(1));
    });

    testWidgets('lays out one page at most when it is scrolled, too', (
      tester,
    ) async {
      final scroll = ScrollController();
      addTearDown(scroll.dispose);
      final seen = await built(tester, 5000, 0, controller: scroll);
      scroll.jumpTo(scroll.offset + 10);
      await tester.pump();
      expect(seen.length, lessThanOrEqualTo(1));
    });
  });

  group('to a screen reader', () {
    testWidgets('the list says how many pages there are, and which is first '
        'in view (#1440)', (tester) async {
      final handle = tester.ensureSemantics();
      await built(tester, 12, 400);
      final data = scrollData();
      expect(data.scrollChildCount, 12);
      expect(data.scrollIndex, 0);
      handle.dispose();
    });

    testWidgets('each page has its index, so "page 3 of 12" can be said', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await built(tester, 12, 400);
      final indexes = find.byType(IndexedSemantics);
      expect(indexes, findsWidgets);
      expect(
        tester.widget<IndexedSemantics>(indexes.first).index,
        0,
        reason: 'the first page built is the first',
      );
      handle.dispose();
    });
  });

  testWidgets('a column of pages lays out the ones in view and its '
      'margin', (tester) async {
    final seen = await built(tester, 5000, 400);
    // Pages 600 high on a screen 800 high, with a cache beyond it.
    expect(seen, contains(0));
    expect(seen, contains(1));
    expect(seen.length, lessThan(10));
  });
}

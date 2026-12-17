// The length of a comic read as a stream (#1420), whose pages are not all
// of one height, as a webtoon's slices are not.
//
// Flutter's list of pages of varied heights took its length from the pages
// it had laid out, their mean height times the pages left: here it said
// 1,199,200 pixels of a column 534,200 high, and changed whenever a page
// came into its reach, three times in one fling. The length is now the
// column's, from the first frame and all through a scroll.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/comic/comic_session.dart';
import 'package:niman/src/comic/comic_width.dart';
import 'package:niman/src/editor/note_column.dart';
import 'package:niman/src/ui/comic_areas.dart';
import 'package:niman/src/ui/comic_stream_geometry.dart';
import 'package:niman/src/ui/comic_stream_view.dart';
import 'package:path/path.dart' as p;

import '../fakes/comic_builder.dart';

/// How many pages the comic has.
const int _pages = 400;

void main() {
  late Directory dir;
  late ComicSession session;

  setUpAll(() async {
    dir = Directory.systemTemp.createTempSync('niman_comic_length_');
    final short = testPng(40, 50);
    final tall = testPng(40, 300);
    final path = writeTestComic(p.join(dir.path, 'strip.cbz'), {
      for (var i = 0; i < _pages; i++)
        'p${i.toString().padLeft(4, '0')}.png': i % 3 == 0 ? tall : short,
    }).path;
    session = await ComicSession.open(path, p.join(dir.path, 'cache'));
    await session.settled;
  });

  tearDownAll(() async {
    await session.close();
    try {
      dir.deleteSync(recursive: true);
    } on FileSystemException {
      // The worker let go of the file a moment late; the temp folder stays.
    }
  });

  /// The stream on a screen 400 wide, and the furthest it scrolls to: its
  /// column's height less the screen's.
  Future<(ScrollPosition, double)> stream(WidgetTester tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final areas = ComicAreas();
    addTearDown(areas.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: ComicStreamView(
          session: session,
          width: ComicWidth.window,
          column: NoteColumn.off,
          initial: (page: 0, fraction: 0),
          onPlace: (_) {},
          onWidth: (_) {},
          onTap: () {},
          areas: areas,
          layer: (_, _) => const SizedBox.shrink(),
        ),
      ),
    );
    final scroll = tester
        .state<ScrollableState>(find.byType(Scrollable).last)
        .position;
    final column = ComicStreamGeometry.of(
      session.pageCount,
      session.sizes.value,
      400,
    );
    return (scroll, column.total - scroll.viewportDimension);
  }

  testWidgets('the stream is as long as its pages from the first frame', (
    tester,
  ) async {
    final (scroll, end) = await stream(tester);
    expect(scroll.maxScrollExtent, moreOrLessEquals(end));
  });

  testWidgets('the length stays the same all through a fling', (tester) async {
    final (scroll, end) = await stream(tester);
    await tester.fling(
      find.byType(ComicStreamView),
      const Offset(0, -400),
      6000,
    );
    final lengths = <double>{};
    for (var frame = 0; frame < 60; frame++) {
      await tester.pump(const Duration(milliseconds: 16));
      lengths.add(scroll.maxScrollExtent);
    }
    expect(scroll.pixels, greaterThan(2000), reason: 'the fling went far');
    expect(lengths, hasLength(1));
    expect(lengths.single, moreOrLessEquals(end));
    await tester.pumpAndSettle();
  });

  testWidgets('the last key goes to the end of the last page', (tester) async {
    final (scroll, end) = await stream(tester);
    final view = tester.state<ComicStreamViewState>(
      find.byType(ComicStreamView),
    )..scrollToEdge(end: true);
    await tester.pump();
    expect(scroll.pixels, moreOrLessEquals(end));
    expect(view.place.page, _pages - 1);
  });
}

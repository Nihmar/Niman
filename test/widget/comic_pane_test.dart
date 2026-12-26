// A comic archive picked in the tree is read in the note pane (#1420): its
// pages turned by a tap on the sides, a swipe or a key in the direction it is
// read in, along the axis it asks for, or scrolled as one column; zoomed by
// a double tap, a pinch or Control and the wheel; opened where it was left or
// where a link points; read over the whole screen as a book is.
//
// The comics are built here — a zip of tiny PNGs — and read on the worker's
// isolate, which fake time never lets finish: the pane is pumped in real time
// until it has opened.
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/comic/comic_choice.dart';
import 'package:niman/src/comic/comic_choice_store.dart';
import 'package:niman/src/comic/comic_look.dart';
import 'package:niman/src/comic/comic_looks.dart';
import 'package:niman/src/comic/comic_options.dart';
import 'package:niman/src/comic/comic_recognised.dart';
import 'package:niman/src/comic/comic_session.dart';
import 'package:niman/src/comic/picture_size.dart';
import 'package:niman/src/core/settings/features.dart';
import 'package:niman/src/core/settings/library_features.dart';
import 'package:niman/src/core/theme.dart';
import 'package:niman/src/reading/book_location.dart';
import 'package:niman/src/reading/incognito_reading.dart';
import 'package:niman/src/reading/outside_place.dart';
import 'package:niman/src/reading/position_store.dart';
import 'package:niman/src/reading/reading_chapter.dart';
import 'package:niman/src/reading/reading_positions.dart';
import 'package:niman/src/reading/reading_tracker.dart';
import 'package:niman/src/ui/attachment_view.dart';
import 'package:niman/src/ui/comic_look_target.dart';
import 'package:niman/src/ui/comic_page_image.dart';
import 'package:niman/src/ui/comic_pane.dart';
import 'package:niman/src/ui/comic_reading.dart';
import 'package:niman/src/ui/comic_stream_view.dart';
import 'package:niman/src/ui/comic_zoom.dart';
import 'package:niman/src/ui/full_screen.dart';
import 'package:niman/src/ui/reader_contents/reader_contents.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:path/path.dart' as p;

import '../fakes/comic_builder.dart';

/// Where a test keeps the place and the choice, as the device would.
final class _Store implements PositionStore, ComicChoiceStore {
  final Map<String, BookLocation> places = {};
  final Map<String, ComicChoice> choices = {};
  final List<BookLocation> writes = [];

  @override
  Future<BookLocation?> read(String key) async => places[key];

  @override
  Future<void> write(
    String key,
    BookLocation location, {
    double? progress,
    ReadingChapter? chapter,
  }) async {
    places[key] = location;
    writes.add(location);
  }

  @override
  Future<ComicChoice> comicChoice(String key) async =>
      choices[key] ?? const ComicChoice();

  @override
  Future<void> setComicChoice(String key, ComicChoice choice) async =>
      choices[key] = choice;
}

void main() {
  late Directory dir;
  setUp(() {
    dir = Directory.systemTemp.createTempSync('niman_comic_pane_');
    ComicLooks.reset();
    ReaderContents.forget();
  });
  // The worker lets go of the archive a moment after its pane is gone; on
  // Windows the folder cannot be removed while it holds it.
  tearDown(() async {
    ComicLooks.reset();
    for (var i = 0; i < 60; i++) {
      try {
        dir.deleteSync(recursive: true);
        return;
      } on FileSystemException {
        await Future<void>.delayed(const Duration(milliseconds: 50));
      }
    }
  });

  /// A comic of [count] upright pages, each 40 by 60.
  String comic(
    int count, {
    String name = 'story.cbz',
    Map<int, ({int width, int height})> shapes = const {},
    String? info,
  }) => writeTestComic(p.join(dir.path, name), {
    for (var i = 0; i < count; i++)
      'p${i.toString().padLeft(2, '0')}.png': testPng(
        shapes[i]?.width ?? 40,
        shapes[i]?.height ?? 60,
      ),
    'ComicInfo.xml': ?info,
  }).path;

  /// Runs [body] on a screen of [size], and lets the pane go at its end, so
  /// the worker lets go of the archive.
  void comicTest(
    String name,
    Future<void> Function(WidgetTester tester) body, {
    Size size = const Size(400, 800),
  }) {
    testWidgets(name, (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await body(tester);
      await tester.pumpWidget(const SizedBox());
      await tester.runAsync(ComicSession.closed);
      await tester.pump();
    });
  }

  Widget pane(
    String path, {
    ComicLookRequest? onEditLook,
    OutsidePlace? outside,
    String? anchor,
    ReadingPositions? positions,
    int reloadToken = 0,
    ValueNotifier<BookScreen?>? fullScreen,
  }) => MaterialApp(
    home: Scaffold(
      appBar: AppBar(title: const Text('chrome')),
      body: ComicPane(
        path: path,
        cacheDir: () async => p.join(dir.path, 'cache'),
        onEditLook: onEditLook,
        outside: outside,
        positions: positions,
        anchor: anchor,
        reloadToken: reloadToken,
        fullScreen: fullScreen,
      ),
    ),
  );

  Future<ComicPaneState> pump(
    WidgetTester tester,
    String path, {
    ComicLookRequest? onEditLook,
    OutsidePlace? outside,
    String? anchor,
    ReadingPositions? positions,
    ValueNotifier<BookScreen?>? fullScreen,
    bool measured = false,
  }) async {
    late ComicPaneState state;
    await tester.runAsync(() async {
      await tester.pumpWidget(
        pane(
          path,
          onEditLook: onEditLook,
          outside: outside,
          positions: positions,
          anchor: anchor,
          fullScreen: fullScreen,
        ),
      );
      state = tester.state<ComicPaneState>(find.byType(ComicPane));
      for (var i = 0; i < 250 && state.session == null && !state.failed; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
      // Every page measured, which a stream's extents wait for.
      if (measured) await (state.session as ComicSession?)?.settled;
    });
    await tester.pumpAndSettle();
    return state;
  }

  void look({
    ComicMode mode = ComicMode.pages,
    ComicAxis axis = ComicAxis.horizontal,
    ComicDirection direction = ComicDirection.leftToRight,
    ComicSpreads spreads = ComicSpreads.never,
    bool showClock = false,
  }) => ComicLooks.apply(
    ComicLook(
      mode: mode,
      axis: axis,
      direction: direction,
      spreads: spreads,
      showClock: showClock,
    ),
  );

  /// What the progress line says for [page] of [count].
  Finder pageText(int page, int count) => find.text(
    AppStrings.comicPageOf(page, count, (page * 100 / count).round()),
  );

  /// A tap, with the wait a double tap is given to be a double tap.
  Future<void> tapAt(WidgetTester tester, Offset at) async {
    await tester.tapAt(at);
    await tester.pump(kDoubleTapTimeout + const Duration(milliseconds: 20));
    await tester.pumpAndSettle();
  }

  /// A point of the page area: [x] and [y] as fractions of it.
  Offset inPage(WidgetTester tester, double x, double y) {
    final rect = tester.getRect(find.byType(ComicReading));
    return rect.topLeft + Offset(rect.width * x, rect.height * y);
  }

  Finder pictureOf(int page) => find.byWidgetPredicate(
    (widget) =>
        widget is Image &&
        widget.image is ComicPageImage &&
        (widget.image as ComicPageImage).index == page,
  );

  testWidgets('the attachment view hands a comic to the pane', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AttachmentView(path: p.join(dir.path, 'missing.cbz')),
        ),
      ),
    );
    expect(find.byType(ComicPane), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  test('a comic is a shown attachment, behind the readers like a PDF', () {
    final off = const Features().withSwitch(LibraryFeature.readers, on: false);
    for (final name in ['a.cbz', 'B.CBR', 'c.cb7', 'd.cbt']) {
      expect(isShownAttachment(name), isTrue, reason: name);
      expect(isShownAttachment(name, off), isFalse, reason: name);
    }
    expect(const Features().isOn(LibraryFeature.readers), isTrue);
    expect(isShownAttachment('e.zip'), isFalse);
  });

  group('opening', () {
    comicTest('shows the first page, with its progress on the row', (
      tester,
    ) async {
      look();
      final state = await pump(tester, comic(5));
      expect(state.failed, isFalse);
      expect(state.page, 1);
      expect(pageText(1, 5), findsOneWidget);
      expect(pictureOf(0), findsOneWidget);
      expect(find.text('chrome'), findsOneWidget);
    });

    comicTest('says so for a file that is not a comic', (tester) async {
      final path = p.join(dir.path, 'bad.cbz');
      File(path).writeAsStringSync('not an archive');
      final state = await pump(tester, path);
      expect(state.failed, isTrue);
      expect(find.byKey(const Key('attachment-unreadable')), findsOneWidget);
    });

    comicTest('draws a pair side by side on a wide screen, the cover alone', (
      tester,
    ) async {
      look(spreads: ComicSpreads.wide);
      await pump(tester, comic(5));
      // Landscape: the cover, then the pairs.
      expect(pageText(1, 5), findsOneWidget);
      expect(pictureOf(1), findsNothing);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect(
        find.text(AppStrings.comicPagesOf(2, 3, 5, 60)),
        findsOneWidget,
        reason: 'two pages in a view, the line counts the second',
      );
      expect(
        tester.getCenter(pictureOf(1)).dx,
        lessThan(tester.getCenter(pictureOf(2)).dx),
        reason: 'the first of the pair on the left',
      );
    }, size: const Size(1000, 700));

    comicTest('mirrors a pair when it is read from right to left', (
      tester,
    ) async {
      look(spreads: ComicSpreads.always, direction: ComicDirection.rightToLeft);
      await pump(tester, comic(5));
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.comicPagesOf(2, 3, 5, 60)), findsOneWidget);
      expect(
        tester.getCenter(pictureOf(1)).dx,
        greaterThan(tester.getCenter(pictureOf(2)).dx),
        reason: 'the first of the pair on the right',
      );
    }, size: const Size(1000, 700));

    comicTest('goes by what the comic says of itself: a manga reads from '
        'the right', (tester) async {
      look();
      final state = await pump(
        tester,
        comic(5, info: testComicInfo('<Manga>YesAndRightToLeft</Manga>')),
      );
      expect(state.page, 1);
      await tapAt(tester, inPage(tester, 0.1, 0.5));
      expect(pageText(2, 5), findsOneWidget, reason: 'the left forward');
    });
  });

  group('turning pages', () {
    comicTest('a tap on the right third goes forward, on the left third '
        'back', (tester) async {
      look();
      final state = await pump(tester, comic(5));
      await tapAt(tester, inPage(tester, 0.9, 0.5));
      expect(state.page, 2);
      expect(pageText(2, 5), findsOneWidget);
      await tapAt(tester, inPage(tester, 0.9, 0.5));
      expect(state.page, 3);
      await tapAt(tester, inPage(tester, 0.1, 0.5));
      expect(state.page, 2);
    });

    comicTest('read from right to left, the left third goes forward', (
      tester,
    ) async {
      look(direction: ComicDirection.rightToLeft);
      final state = await pump(tester, comic(5));
      await tapAt(tester, inPage(tester, 0.1, 0.5));
      expect(state.page, 2);
      await tapAt(tester, inPage(tester, 0.9, 0.5));
      expect(state.page, 1, reason: 'the right third goes back');
    });

    comicTest('along the vertical axis the bottom third goes forward', (
      tester,
    ) async {
      look(axis: ComicAxis.vertical);
      final state = await pump(tester, comic(5));
      await tapAt(tester, inPage(tester, 0.5, 0.9));
      expect(state.page, 2);
      await tapAt(tester, inPage(tester, 0.5, 0.1));
      expect(state.page, 1);
    });

    comicTest('a swipe turns the page, in the direction it is read in', (
      tester,
    ) async {
      look(direction: ComicDirection.rightToLeft);
      final state = await pump(tester, comic(5));
      // Read from the right, the next page is where the finger came from.
      await tester.dragFrom(inPage(tester, 0.2, 0.5), const Offset(300, 0));
      await tester.pumpAndSettle();
      expect(state.page, 2);
    });

    comicTest('does not go past either end', (tester) async {
      look();
      final state = await pump(tester, comic(2));
      await tapAt(tester, inPage(tester, 0.1, 0.5));
      expect(state.page, 1);
      await tapAt(tester, inPage(tester, 0.9, 0.5));
      await tapAt(tester, inPage(tester, 0.9, 0.5));
      expect(state.page, 2);
    });

    group('by key', () {
      Future<void> press(WidgetTester tester, LogicalKeyboardKey key) async {
        await tester.sendKeyEvent(key);
        await tester.pumpAndSettle();
      }

      comicTest('the arrows follow the direction: left to right', (
        tester,
      ) async {
        look();
        final state = await pump(tester, comic(5));
        await press(tester, LogicalKeyboardKey.arrowRight);
        expect(state.page, 2);
        await press(tester, LogicalKeyboardKey.arrowDown);
        expect(state.page, 3);
        await press(tester, LogicalKeyboardKey.arrowLeft);
        expect(state.page, 2);
        await press(tester, LogicalKeyboardKey.arrowUp);
        expect(state.page, 1);
      });

      comicTest('the arrows follow the direction: right to left', (
        tester,
      ) async {
        look(direction: ComicDirection.rightToLeft);
        final state = await pump(tester, comic(5));
        await press(tester, LogicalKeyboardKey.arrowLeft);
        expect(state.page, 2);
        await press(tester, LogicalKeyboardKey.arrowRight);
        expect(state.page, 1);
      });

      comicTest('the arrows follow the direction on the vertical axis', (
        tester,
      ) async {
        look(axis: ComicAxis.vertical);
        final state = await pump(tester, comic(5));
        await press(tester, LogicalKeyboardKey.arrowDown);
        expect(state.page, 2);
        await press(tester, LogicalKeyboardKey.arrowUp);
        expect(state.page, 1);
      });

      comicTest('Page Down and Page Up, Space and Shift + Space, End and '
          'Home', (tester) async {
        look(direction: ComicDirection.rightToLeft);
        final state = await pump(tester, comic(6));
        await press(tester, LogicalKeyboardKey.pageDown);
        expect(state.page, 2, reason: 'forward whatever the direction');
        await press(tester, LogicalKeyboardKey.space);
        expect(state.page, 3);
        await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
        await tester.sendKeyEvent(LogicalKeyboardKey.space);
        await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
        await tester.pumpAndSettle();
        expect(state.page, 2);
        await press(tester, LogicalKeyboardKey.pageUp);
        expect(state.page, 1);
        await press(tester, LogicalKeyboardKey.end);
        expect(state.page, 6);
        await press(tester, LogicalKeyboardKey.home);
        expect(state.page, 1);
      });
    });

    comicTest('the wheel without Control turns pages', (tester) async {
      look();
      final state = await pump(tester, comic(5));
      final mouse = TestPointer(1, PointerDeviceKind.mouse);
      final at = inPage(tester, 0.5, 0.5);
      await tester.sendEventToBinding(mouse.hover(at));
      await tester.sendEventToBinding(mouse.scroll(const Offset(0, 100)));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();
      expect(state.page, 2);
      await tester.sendEventToBinding(mouse.scroll(const Offset(0, -100)));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();
      expect(state.page, 1);
    });

    comicTest('a pair that splits as a wide page is found keeps the page '
        'being read', (tester) async {
      look(spreads: ComicSpreads.always);
      // Page 4 (counted from 1) is a double page, found by the pass.
      final path = comic(6, shapes: {3: (width: 120, height: 60)});
      final state = await pump(tester, path, measured: true);
      await tester.pumpAndSettle();
      // The cover, then (2, 3), then the wide page alone, then (5, 6).
      await tester.sendKeyEvent(LogicalKeyboardKey.end);
      await tester.pumpAndSettle();
      expect(state.page, 5);
      expect(find.text(AppStrings.comicPagesOf(5, 6, 6, 100)), findsOneWidget);
    }, size: const Size(1000, 700));
  });

  group('zoom', () {
    ComicZoomState active(WidgetTester tester) => tester.state<ComicZoomState>(
      find.byWidgetPredicate((widget) => widget is ComicZoom && widget.active),
    );

    Future<void> doubleTap(WidgetTester tester, Offset at) async {
      await tester.tapAt(at);
      await tester.pump(const Duration(milliseconds: 50));
      await tester.tapAt(at);
      await tester.pumpAndSettle();
    }

    comicTest('a double tap zooms in to twice, and the next one out', (
      tester,
    ) async {
      look();
      await pump(tester, comic(5));
      final at = inPage(tester, 0.5, 0.5);
      expect(active(tester).scale, 1);
      await doubleTap(tester, at);
      expect(active(tester).scale, 2);
      await doubleTap(tester, at);
      expect(active(tester).scale, 1);
    });

    comicTest('a zoomed page is panned, not turned; at its edge a drag '
        'turns it, and the zoom starts again', (tester) async {
      look();
      final state = await pump(tester, comic(5));
      await doubleTap(tester, inPage(tester, 0.5, 0.5));
      // A drag inside the page pans it.
      await tester.dragFrom(inPage(tester, 0.5, 0.5), const Offset(-40, 0));
      await tester.pumpAndSettle();
      expect(state.page, 1);
      expect(active(tester).scale, 2);
      // A drag that goes on past its edge turns to the next.
      await tester.dragFrom(inPage(tester, 0.9, 0.5), const Offset(-380, 0));
      await tester.pumpAndSettle();
      expect(state.page, 2);
      expect(active(tester).scale, 1, reason: 'the next page is whole');
    });

    comicTest('a pinch zooms a page, which is then panned, not turned', (
      tester,
    ) async {
      look();
      final state = await pump(tester, comic(5));
      final centre = inPage(tester, 0.5, 0.5);
      final left = await tester.startGesture(centre - const Offset(20, 0));
      final right = await tester.startGesture(centre + const Offset(20, 0));
      // A frame between the second finger landing and the first moves.
      await tester.pump(const Duration(milliseconds: 50));
      await left.moveBy(const Offset(-30, 0));
      await right.moveBy(const Offset(30, 0));
      await left.moveBy(const Offset(-30, 0));
      await right.moveBy(const Offset(30, 0));
      await left.up();
      await right.up();
      await tester.pumpAndSettle();
      expect(active(tester).scale, greaterThan(1.5));
      await tester.dragFrom(centre, const Offset(-40, 0));
      await tester.pumpAndSettle();
      expect(state.page, 1);
    });

    comicTest('Control and the wheel zoom, and the wheel then pans', (
      tester,
    ) async {
      look();
      final state = await pump(tester, comic(5));
      final mouse = TestPointer(1, PointerDeviceKind.mouse);
      final at = inPage(tester, 0.5, 0.5);
      await tester.sendEventToBinding(mouse.hover(at));
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendEventToBinding(mouse.scroll(const Offset(0, -300)));
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pumpAndSettle();
      expect(active(tester).scale, greaterThan(1.5));
      expect(state.page, 1, reason: 'zooming is not turning');
      await tester.sendEventToBinding(mouse.scroll(const Offset(0, 100)));
      await tester.pumpAndSettle();
      expect(state.page, 1, reason: 'zoomed, the wheel pans');
    });
  });

  group('a stream', () {
    Offset scrolled(WidgetTester tester) => Offset(
      0,
      tester
          .state<ScrollableState>(
            find
                .descendant(
                  of: find.byType(ComicStreamView),
                  matching: find.byType(Scrollable),
                )
                .last,
          )
          .position
          .pixels,
    );

    comicTest('shows the pages one under the other, from the first', (
      tester,
    ) async {
      look(mode: ComicMode.stream);
      final state = await pump(tester, comic(5), measured: true);
      await tester.pumpAndSettle();
      expect(find.byType(ComicStreamView), findsOneWidget);
      expect(pictureOf(0), findsOneWidget);
      expect(
        tester.getTopLeft(pictureOf(0)).dy,
        lessThan(tester.getTopLeft(pictureOf(1)).dy),
      );
      expect(state.page, 1);
      expect(pageText(1, 5), findsOneWidget);
    });

    comicTest('goes by what the comic says of itself: a webtoon is a '
        'stream', (tester) async {
      look();
      await pump(
        tester,
        comic(3, info: testComicInfo('<Format>Webtoon</Format>')),
      );
      expect(find.byType(ComicStreamView), findsOneWidget);
    });

    comicTest('reports the page at the top as it is scrolled, and how far '
        'down it', (tester) async {
      look(mode: ComicMode.stream);
      final state = await pump(tester, comic(5), measured: true);
      await tester.pumpAndSettle();
      // 400 wide pages of 3:2: 600 high each.
      await tester.drag(find.byType(ComicStreamView), const Offset(0, -700));
      await tester.pumpAndSettle();
      expect(state.page, 2);
      expect(pageText(2, 5), findsOneWidget);
      final reading = tester.state<ComicReadingState>(
        find.byType(ComicReading),
      );
      final place = reading.stream!.place;
      expect(place.page, 1);
      expect(place.fraction, closeTo((700 - 18) / 600 - 1, 0.1));
    });

    comicTest('the keys scroll a screen, a few lines, and to either end', (
      tester,
    ) async {
      look(mode: ComicMode.stream);
      final state = await pump(tester, comic(5), measured: true);
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.pageDown);
      await tester.pumpAndSettle();
      final screen = scrolled(tester).dy;
      expect(screen, greaterThan(400));
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      expect(scrolled(tester).dy, closeTo(screen + comicStreamLine, 0.5));
      await tester.sendKeyEvent(LogicalKeyboardKey.end);
      await tester.pumpAndSettle();
      expect(state.page, 5);
      await tester.sendKeyEvent(LogicalKeyboardKey.home);
      await tester.pumpAndSettle();
      expect(state.page, 1);
    });

    comicTest('Control and the wheel widen the column, and it scrolls '
        'across', (tester) async {
      look(mode: ComicMode.stream);
      await pump(tester, comic(5), measured: true);
      final view = tester.state<ComicStreamViewState>(
        find.byType(ComicStreamView),
      );
      expect(view.zoom, 1);
      final mouse = TestPointer(1, PointerDeviceKind.mouse);
      await tester.sendEventToBinding(
        mouse.hover(tester.getCenter(find.byType(ComicStreamView))),
      );
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendEventToBinding(mouse.scroll(const Offset(0, -300)));
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pumpAndSettle();
      expect(view.zoom, greaterThan(1.5));
      expect(
        tester.getSize(pictureOf(0)).width,
        greaterThan(400),
        reason: 'wider than the screen',
      );
    });

    comicTest('a pinch widens the column', (tester) async {
      look(mode: ComicMode.stream);
      await pump(tester, comic(5), measured: true);
      final view = tester.state<ComicStreamViewState>(
        find.byType(ComicStreamView),
      );
      final centre = tester.getCenter(find.byType(ComicStreamView));
      final left = await tester.startGesture(centre - const Offset(20, 0));
      final right = await tester.startGesture(centre + const Offset(20, 0));
      await left.moveBy(const Offset(-30, 0));
      await right.moveBy(const Offset(30, 0));
      await left.moveBy(const Offset(-30, 0));
      await right.moveBy(const Offset(30, 0));
      await left.up();
      await right.up();
      await tester.pumpAndSettle();
      expect(view.zoom, greaterThan(1.5));
      expect(tester.getSize(pictureOf(0)).width, greaterThan(400));
    });

    comicTest('keeps the page at the top where it is as sizes arrive above '
        'it', (tester) async {
      look(mode: ComicMode.stream);
      // Page 1 is three times as high as the others, which only the pass
      // finds out; until then every page is a 3:2.
      final path = comic(5, shapes: {0: (width: 40, height: 120)});
      late ComicPaneState state;
      await tester.runAsync(() async {
        await tester.pumpWidget(pane(path, anchor: 'page=3'));
        state = tester.state<ComicPaneState>(find.byType(ComicPane));
        for (var i = 0; i < 250 && state.session == null; i++) {
          await Future<void>.delayed(const Duration(milliseconds: 20));
        }
        await (state.session as ComicSession?)?.settled;
      });
      await tester.pumpAndSettle();
      expect(state.page, 3);
      final view = tester.state<ComicStreamViewState>(
        find.byType(ComicStreamView),
      );
      expect(view.place.page, 2);
      // 400 wide: page 1 is 1200 high, pages 2 and on 600: page 3 starts at
      // 1800.
      expect(scrolled(tester).dy, closeTo(1800, 1));
    });

    comicTest('a batch of sizes that makes the comic a stream keeps the page '
        'read to, not the one the pane last built with', (tester) async {
      look();
      final state = await pump(tester, comic(12), measured: true);
      expect(find.byType(ComicStreamView), findsNothing);
      tester.state<ComicReadingState>(find.byType(ComicReading)).jumpTo(7);
      await tester.pumpAndSettle();
      expect(state.page, 8);
      // The pane was built with the first page, and follows the reader
      // without rebuilding. Ten tall pages are what a strip is; the pass is
      // done, so the batch is made here.
      (state.session!.sizes as ValueNotifier<List<PictureSize?>>).value =
          List.filled(12, (width: 40, height: 200));
      await tester.pumpAndSettle();
      expect(find.byType(ComicStreamView), findsOneWidget);
      final view = tester.state<ComicStreamViewState>(
        find.byType(ComicStreamView),
      );
      expect(view.place.page, 7);
      expect(state.page, 8);
      expect(pictureOf(7), findsOneWidget);
    });
  });

  group('the place', () {
    late _Store store;
    setUp(() => store = _Store());

    OutsidePlace home() => OutsidePlace(store, 'sha256:story');

    comicTest('is written once the reader rests', (tester) async {
      look();
      await pump(tester, comic(5), outside: home());
      await tapAt(tester, inPage(tester, 0.9, 0.5));
      await tapAt(tester, inPage(tester, 0.9, 0.5));
      expect(store.writes, isEmpty, reason: 'not while it is turned');
      await tester.pump(ReadingTracker.restDelay + const Duration(seconds: 1));
      expect(store.places['sha256:story'], const PdfLocation(page: 3));
    });

    comicTest('is not written for a comic opened and not moved', (
      tester,
    ) async {
      look();
      await pump(tester, comic(5), outside: home());
      await tester.pump(ReadingTracker.restDelay + const Duration(seconds: 1));
      expect(store.writes, isEmpty);
    });

    comicTest('is written when the pane is closed before the rest', (
      tester,
    ) async {
      look();
      await pump(tester, comic(5), outside: home());
      await tapAt(tester, inPage(tester, 0.9, 0.5));
      await tester.pumpWidget(const SizedBox());
      expect(store.places['sha256:story'], const PdfLocation(page: 2));
    });

    comicTest('stays as it was in incognito, which is over with its pane', (
      tester,
    ) async {
      look();
      store.places['sha256:story'] = const PdfLocation(page: 2);
      final screen = ValueNotifier<BookScreen?>(null);
      addTearDown(screen.dispose);
      final state = await pump(
        tester,
        comic(5),
        outside: home(),
        fullScreen: screen,
      );
      await tester.tap(find.byKey(const Key('comic-more-button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('comic-incognito')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('incognito-strip')), findsOneWidget);
      await tapAt(tester, inPage(tester, 0.9, 0.5));
      expect(state.page, 3);
      await tester.pump(ReadingTracker.restDelay);
      await tester.tap(find.byKey(const Key('comic-full-screen-button')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('incognito-badge')), findsOneWidget);
      expect(state.page, 3);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      await tester.pumpWidget(const SizedBox());
      expect(store.writes, isEmpty);
      const ReadingId id = (root: null, key: 'sha256:story');
      expect(IncognitoReading.shared.isOn(id), isFalse);
    });

    comicTest('is where the comic was left, once back from incognito', (
      tester,
    ) async {
      look();
      store.places['sha256:story'] = const PdfLocation(page: 2);
      final state = await pump(tester, comic(5), outside: home());
      IncognitoReading.shared.start((root: null, key: 'sha256:story'));
      await tester.pumpAndSettle();
      for (var i = 0; i < 2; i++) {
        await tapAt(tester, inPage(tester, 0.9, 0.5));
      }
      expect(state.page, 4);
      await tester.tap(find.byKey(const Key('incognito-stop')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('incognito-back')));
      await tester.pumpAndSettle();
      expect(state.page, 2);
      expect(find.byKey(const Key('incognito-strip')), findsNothing);
      expect(store.writes, isEmpty);
    });

    comicTest('is where the comic opens again', (tester) async {
      look();
      store.places['sha256:story'] = const PdfLocation(page: 4);
      final state = await pump(tester, comic(5), outside: home());
      expect(state.page, 4);
      expect(pageText(4, 5), findsOneWidget);
    });

    comicTest('a page the comic lost opens at its last', (tester) async {
      look();
      store.places['sha256:story'] = const PdfLocation(page: 90);
      final state = await pump(tester, comic(5), outside: home());
      expect(state.page, 5);
    });

    comicTest("is the link's page, over where the comic was left", (
      tester,
    ) async {
      look();
      store.places['sha256:story'] = const PdfLocation(page: 2);
      final state = await pump(
        tester,
        comic(5),
        outside: home(),
        anchor: 'page=4',
      );
      expect(state.page, 4);
    });

    comicTest('follows a new link, and the same one again after a reload', (
      tester,
    ) async {
      look();
      final path = comic(5);
      final state = await pump(tester, path, outside: home());
      await tester.pumpWidget(pane(path, outside: home(), anchor: 'page=3'));
      await tester.pumpAndSettle();
      expect(state.page, 3);
      await tapAt(tester, inPage(tester, 0.9, 0.5));
      expect(state.page, 4);
      // The same link handed again — a tab coming back — does not move it.
      await tester.pumpWidget(pane(path, outside: home(), anchor: 'page=3'));
      await tester.pumpAndSettle();
      expect(state.page, 4);
      // Followed again, it does.
      await tester.pumpWidget(
        pane(path, outside: home(), anchor: 'page=3', reloadToken: 1),
      );
      await tester.pumpAndSettle();
      expect(state.page, 3);
    });

    comicTest('is a page of a stream, read back as the page at the top', (
      tester,
    ) async {
      look(mode: ComicMode.stream);
      store.places['sha256:story'] = const PdfLocation(page: 3, fraction: 0.5);
      final state = await pump(
        tester,
        comic(5),
        outside: home(),
        measured: true,
      );
      expect(state.page, 3);
      final view = tester.state<ComicStreamViewState>(
        find.byType(ComicStreamView),
      );
      expect(view.place.page, 2);
      expect(view.place.fraction, closeTo(0.5, 0.01));
    });

    comicTest('keeps what the reader chose for the comic, and lays out by '
        'it', (tester) async {
      look();
      store.choices['sha256:story'] = const ComicChoice(
        direction: ComicDirection.rightToLeft,
      );
      final state = await pump(tester, comic(5), outside: home());
      expect(state.choice.direction, ComicDirection.rightToLeft);
      await tapAt(tester, inPage(tester, 0.1, 0.5));
      expect(state.page, 2, reason: 'the left third goes forward now');
      await state.setChoice(const ComicChoice(mode: ComicMode.stream));
      await tester.pumpAndSettle();
      expect(store.choices['sha256:story']?.mode, ComicMode.stream);
      expect(find.byType(ComicStreamView), findsOneWidget);
      expect(state.page, 2, reason: 'the page being read is kept');
    });

    comicTest('has no place to link to outside a library', (tester) async {
      look();
      await pump(tester, comic(5), outside: home());
      await tester.tap(find.byKey(const Key('comic-more-button')));
      await tester.pumpAndSettle();
      final link = tester.widget<ListTile>(
        find.byKey(const Key('comic-copyLink')),
      );
      expect(link.enabled, isFalse);
    });
  });

  group('the pages panel', () {
    comicTest('lists the pages beside the page, the one being read '
        'outlined, and a click jumps and leaves it open', (tester) async {
      look();
      final state = await pump(tester, comic(8));
      final button = find.byKey(const Key('comic-pages-button'));
      expect(tester.widget<IconButton>(button).isSelected, isFalse);
      await tester.tap(button);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('reader-pages')), findsOneWidget);
      expect(tester.widget<IconButton>(button).isSelected, isTrue);
      expect(find.byKey(const Key('comic-page-0')), findsOneWidget);
      expect(find.text('1 / 8'), findsOneWidget);
      await tester.tap(find.byKey(const Key('comic-page-3')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('reader-pages')), findsOneWidget);
      expect(state.page, 4);
      expect(pageText(4, 8), findsOneWidget);
      expect(find.text('4 / 8'), findsOneWidget, reason: 'it follows');

      await tester.tap(button);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('reader-pages')), findsNothing);
      expect(state.page, 4, reason: 'the page read stays as the panel goes');
    }, size: const Size(1200, 800));

    comicTest('opens on the page being read', (tester) async {
      look();
      final store = _Store()..places['k'] = const PdfLocation(page: 60);
      final state = await pump(
        tester,
        comic(90),
        outside: OutsidePlace(store, 'k'),
      );
      expect(state.page, 60);
      await tester.tap(find.byKey(const Key('comic-pages-button')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('comic-page-59')),
        findsOneWidget,
        reason: 'scrolled to it, and only the thumbnails in view are built',
      );
      expect(find.byKey(const Key('comic-page-0')), findsNothing);
      expect(state.page, 60, reason: 'the panel took room, not the place');
    }, size: const Size(1200, 800));

    comicTest('a stream keeps the place read as the panel comes and goes', (
      tester,
    ) async {
      look(mode: ComicMode.stream);
      final state = await pump(tester, comic(5), measured: true);
      await tester.pumpAndSettle();
      await tester.drag(find.byType(ComicStreamView), const Offset(0, -900));
      await tester.pumpAndSettle();
      final reading = tester.state<ComicReadingState>(
        find.byType(ComicReading),
      );
      final before = reading.stream!.place;
      expect(before.fraction, greaterThan(0.2), reason: 'part way down');

      final button = find.byKey(const Key('comic-pages-button'));
      for (final _ in [0, 1]) {
        final wide = tester.getSize(find.byType(ComicReading)).width;
        await tester.tap(button);
        await tester.pumpAndSettle();
        expect(tester.getSize(find.byType(ComicReading)).width, isNot(wide));
        final now = reading.stream!.place;
        expect(now.page, before.page);
        expect(now.fraction, closeTo(before.fraction, 0.05));
        expect(state.page, before.page + 1);
      }
    }, size: const Size(1200, 800));

    comicTest('beside the page it leaves the keyboard with the comic', (
      tester,
    ) async {
      look();
      // A pointer's density is what takes the keyboard into a panel.
      debugDefaultTargetPlatformOverride = TargetPlatform.windows;
      final state = await pump(tester, comic(8));
      await tester.tap(find.byKey(const Key('comic-pages-button')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('reader-pages')), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect(state.page, 2);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect(state.page, 3);
      debugDefaultTargetPlatformOverride = null;
    }, size: const Size(1200, 800));

    comicTest('a phone has the sheet', (tester) async {
      look();
      final state = await pump(tester, comic(8));
      await tester.tap(find.byKey(const Key('comic-pages-button')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('comic-pages-sheet')), findsOneWidget);
      expect(find.byKey(const Key('reader-pages')), findsNothing);
      await tester.tap(find.byKey(const Key('comic-page-3')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('comic-pages-sheet')), findsNothing);
      expect(state.page, 4);
    });
  });

  group('full screen', () {
    late ValueNotifier<BookScreen?> screen;
    setUp(() => screen = ValueNotifier<BookScreen?>(null));
    tearDown(() => screen.dispose());

    comicTest('a tap in the middle takes the shell, the next gives it '
        'back', (tester) async {
      look();
      await pump(tester, comic(5), fullScreen: screen);
      final state = tester.state<ComicPaneState>(find.byType(ComicPane));
      expect(find.byKey(const Key('comic-more-button')), findsOneWidget);
      await tapAt(tester, inPage(tester, 0.5, 0.5));
      expect(screen.value?.owner, same(state));
      expect(screen.value?.immersive, isFalse, reason: 'the first level');
      expect(find.byKey(const Key('comic-more-button')), findsNothing);
      expect(pageText(1, 5), findsOneWidget, reason: 'the hairline');
      await tapAt(tester, inPage(tester, 0.5, 0.5));
      expect(screen.value, isNull);
      expect(find.byKey(const Key('comic-more-button')), findsOneWidget);
    });

    comicTest('the button takes the whole screen on black, the page keeps '
        'its place, and Esc leaves', (tester) async {
      look();
      final state = await pump(tester, comic(5), fullScreen: screen);
      await tapAt(tester, inPage(tester, 0.9, 0.5));
      final reading = tester.state<ComicReadingState>(
        find.byType(ComicReading),
      );
      await tester.tap(find.byKey(const Key('comic-full-screen-button')));
      await tester.pumpAndSettle();
      expect(screen.value?.immersive, isTrue);
      expect(state.fullScreen, isTrue);
      expect(state.page, 2);
      expect(
        tester.state<ComicReadingState>(find.byType(ComicReading)),
        same(reading),
        reason: 'moved, not opened again',
      );
      expect(tester.getTopLeft(find.byType(ComicReading)).dy, 0);
      expect(
        tester
            .widget<ColoredBox>(
              find
                  .ancestor(
                    of: find.byType(ComicReading),
                    matching: find.byType(ColoredBox),
                  )
                  .first,
            )
            .color,
        Colors.black,
      );
      // The keys still turn the page there.
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect(state.page, 3);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(screen.value, isNull);
      expect(state.page, 3);
      expect(tester.getTopLeft(find.byType(ComicReading)).dy, greaterThan(0));
    });

    comicTest('a tap in the middle floats the row over the page, and a '
        'drag of the page hides it', (tester) async {
      look();
      await pump(tester, comic(5), fullScreen: screen);
      await tester.tap(find.byKey(const Key('comic-full-screen-button')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('comic-more-button')), findsNothing);
      await tapAt(tester, inPage(tester, 0.5, 0.5));
      expect(find.byKey(const Key('comic-more-button')), findsOneWidget);
      await tester.dragFrom(inPage(tester, 0.5, 0.5), const Offset(-300, 0));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('comic-more-button')), findsNothing);
    });

    comicTest('a scrub of the track that drifts off the floating row keeps it, '
        'and it hides on release (#1437)', (tester) async {
      look();
      await pump(tester, comic(5), fullScreen: screen);
      await tester.tap(find.byKey(const Key('comic-full-screen-button')));
      await tester.pumpAndSettle();
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: inPage(tester, 0.5, 0.5));
      await mouse.moveTo(const Offset(200, 790));
      await tester.pump();
      final more = find.byKey(const Key('comic-more-button'));
      expect(more, findsOneWidget);

      final box = tester.getRect(find.byKey(const Key('comic-scrubber')));
      await mouse.moveTo(box.center);
      await mouse.down(box.center);
      await mouse.moveBy(const Offset(10, 0));
      await tester.pump();
      await mouse.moveTo(Offset(box.center.dx + 20, 100));
      await tester.pump();
      expect(more, findsOneWidget, reason: 'the scrub goes on out of the row');

      await mouse.up();
      await tester.pump();
      expect(more, findsNothing, reason: 'let go outside the row');
    });

    comicTest('the clock rides over the page when the look asks for it', (
      tester,
    ) async {
      look(showClock: true);
      await pump(tester, comic(5), fullScreen: screen);
      expect(find.byKey(const Key('epub-status-line')), findsNothing);
      await tester.tap(find.byKey(const Key('comic-full-screen-button')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('epub-status-clock')), findsOneWidget);
    });

    comicTest("the shell's Back leaves, and a comic closed takes it along", (
      tester,
    ) async {
      look();
      await pump(tester, comic(5), fullScreen: screen);
      await tester.tap(find.byKey(const Key('comic-full-screen-button')));
      await tester.pumpAndSettle();
      screen.value = null;
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(find.byType(ComicReading)).dy, greaterThan(0));
      await tester.tap(find.byKey(const Key('comic-full-screen-button')));
      await tester.pumpAndSettle();
      await tester.pumpWidget(const SizedBox());
      expect(screen.value, isNull);
    });

    comicTest('without the shell, the button is there, disabled, and a tap '
        'in the middle hides the row in place', (tester) async {
      look();
      await pump(tester, comic(5));
      expect(
        tester
            .widget<IconButton>(
              find.byKey(const Key('comic-full-screen-button')),
            )
            .onPressed,
        isNull,
      );
      await tapAt(tester, inPage(tester, 0.5, 0.5));
      expect(find.byKey(const Key('comic-more-button')), findsNothing);
      await tapAt(tester, inPage(tester, 0.5, 0.5));
      expect(find.byKey(const Key('comic-more-button')), findsOneWidget);
    });
  });

  group('the row', () {
    comicTest('its look button opens the sheet, handed its place', (
      tester,
    ) async {
      look();
      Rect? asked;
      ComicLookTarget? target;
      await pump(
        tester,
        comic(5, info: '<ComicInfo><Manga>Yes</Manga></ComicInfo>'),
        onEditLook: (anchor, comic) {
          asked = anchor;
          target = comic;
        },
      );
      final look0 = find.byKey(const Key('comic-look-button'));
      expect(look0, findsOneWidget);
      await tester.tap(look0);
      expect(asked, isNotNull);
      // The sheet is handed the comic: its name, what it says of itself and
      // what was chosen, and a way to keep a new choice.
      expect(target?.name, 'story.cbz');
      expect(target?.hints.rightToLeft, isTrue);
      expect(target?.recognised, {ComicRecognised.manga});
      expect(target?.choice.isEmpty, isTrue);
    }, size: const Size(900, 800));

    comicTest('keeps the look button, disabled, with no sheet to open', (
      tester,
    ) async {
      look();
      await pump(tester, comic(5));
      expect(
        tester
            .widget<IconButton>(find.byKey(const Key('comic-look-button')))
            .onPressed,
        isNull,
      );
    }, size: const Size(900, 800));

    comicTest("wears the comics' look, not the app's", (tester) async {
      ComicLooks.apply(const ComicLook(brightness: AppBrightness.night));
      await pump(tester, comic(5));
      final context = tester.element(find.byType(ComicReading));
      expect(Theme.of(context).brightness, Brightness.dark);
    });
  });

  comicTest('read again from its start, it goes there (#1524)', (tester) async {
    final positions = ReadingPositions(dir.path);
    await tester.runAsync(
      () => positions.write('story.cbz', const PdfLocation(page: 5)),
    );
    final state = await pump(tester, comic(8), positions: positions);
    expect(state.page, 5);
    await tester.runAsync(() => positions.startOver('story.cbz'));
    await tester.pumpAndSettle();
    expect(state.page, 1);
    expect(pageText(1, 8), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    expect(await tester.runAsync(() => positions.read('story.cbz')), isNull);
  });
}

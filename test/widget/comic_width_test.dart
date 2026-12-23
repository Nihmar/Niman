// The width of a comic's pages in a stream: the one it opens at, the place
// kept while it changes, Control and the wheel, and the pictures decoded
// once it has rested.
//
// The comics are built here and read on the worker's isolate, which fake
// time never lets finish: the pane is pumped in real time until it is open.
import 'dart:io';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/comic/comic_choice.dart';
import 'package:niman/src/comic/comic_choice_store.dart';
import 'package:niman/src/comic/comic_look.dart';
import 'package:niman/src/comic/comic_looks.dart';
import 'package:niman/src/comic/comic_options.dart';
import 'package:niman/src/comic/comic_session.dart';
import 'package:niman/src/comic/comic_width.dart';
import 'package:niman/src/reading/book_location.dart';
import 'package:niman/src/reading/outside_place.dart';
import 'package:niman/src/reading/position_store.dart';
import 'package:niman/src/reading/reading_chapter.dart';
import 'package:niman/src/ui/comic_choice_keeper.dart';
import 'package:niman/src/ui/comic_page_image.dart';
import 'package:niman/src/ui/comic_page_layer.dart';
import 'package:niman/src/ui/comic_pane.dart';
import 'package:niman/src/ui/comic_stream_view.dart';
import 'package:niman/src/ui/comic_stream_width.dart';
import 'package:path/path.dart' as p;

import '../fakes/comic_builder.dart';

/// Where a test keeps the place and the choice, as the device would.
final class _Store implements PositionStore, ComicChoiceStore {
  final Map<String, BookLocation> places = {};
  final List<ComicChoice> kept = [];
  ComicChoice choice = const ComicChoice();

  @override
  Future<BookLocation?> read(String key) async => places[key];

  @override
  Future<void> write(
    String key,
    BookLocation location, {
    double? progress,
    ReadingChapter? chapter,
  }) async => places[key] = location;

  @override
  Future<ComicChoice> comicChoice(String key) async => choice;

  @override
  Future<void> setComicChoice(String key, ComicChoice choice) async {
    this.choice = choice;
    kept.add(choice);
  }
}

const Size _desktop = Size(1920, 1000);
const int _pages = 41;

void main() {
  late Directory dir;
  late _Store store;
  setUp(() {
    dir = Directory.systemTemp.createTempSync('niman_comic_width_');
    store = _Store();
    ComicLooks.apply(const ComicLook(mode: ComicMode.stream));
  });
  tearDown(() {
    ComicLooks.reset();
    try {
      dir.deleteSync(recursive: true);
    } on FileSystemException {
      // The worker let go of the file a moment late; the temp folder stays.
    }
  });

  void comicTest(
    String name,
    Future<void> Function(WidgetTester tester) body, {
    Size size = _desktop,
  }) => testWidgets(name, (tester) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await body(tester);
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(ComicSession.closed);
    await tester.pump();
  });

  /// The comic open on [page], its pages measured: 2:3, every third one
  /// half as high again, so a page is found by where it is and not by count.
  Future<ComicPaneState> open(WidgetTester tester, {int page = 1}) async {
    final path = writeTestComic(p.join(dir.path, 'strip.cbz'), {
      for (var i = 0; i < _pages; i++)
        'p${i.toString().padLeft(2, '0')}.png': testPng(
          40,
          i % 3 == 0 ? 90 : 60,
        ),
    }).path;
    late ComicPaneState state;
    await tester.runAsync(() async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ComicPane(
              path: path,
              cacheDir: () async => p.join(dir.path, 'cache'),
              outside: OutsidePlace(store, 'sha256:strip'),
              anchor: 'page=$page',
            ),
          ),
        ),
      );
      state = tester.state<ComicPaneState>(find.byType(ComicPane));
      for (var i = 0; i < 250 && state.session == null && !state.failed; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
      await (state.session as ComicSession?)?.settled;
    });
    await tester.pumpAndSettle();
    return state;
  }

  Finder pictureOf(int page) => find.byWidgetPredicate(
    (widget) =>
        widget is Image &&
        widget.image is ComicPageImage &&
        (widget.image as ComicPageImage).index == page,
  );

  ComicStreamViewState stream(WidgetTester tester) =>
      tester.state<ComicStreamViewState>(find.byType(ComicStreamView));

  /// The page drawn at the top of the view and how far down it the top is,
  /// read off the screen.
  (int, double) top(WidgetTester tester) {
    final view = tester.getRect(find.byType(ComicStreamView));
    for (var page = 0; page < _pages; page++) {
      final picture = pictureOf(page);
      if (picture.evaluate().isEmpty) continue;
      final rect = tester.getRect(picture);
      if (rect.top <= view.top + 0.01 && rect.bottom > view.top + 0.01) {
        return (page, (view.top - rect.top) / rect.height);
      }
    }
    fail('no page is at the top');
  }

  Future<void> wheel(WidgetTester tester, double by) async {
    final mouse = TestPointer(1, PointerDeviceKind.mouse);
    await tester.sendEventToBinding(
      mouse.hover(tester.getCenter(find.byType(ComicStreamView))),
    );
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendEventToBinding(mouse.scroll(Offset(0, by)));
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pump();
  }

  comicTest('outside any library the pages are a column, in the middle of a '
      'wide window', (tester) async {
    await open(tester);
    final page = tester.getRect(pictureOf(0));
    expect(page.width, 700);
    expect(page.center.dx, _desktop.width / 2);
  });

  comicTest('the width chosen for the comic is the one it opens at', (
    tester,
  ) async {
    store.choice = ComicChoice(width: ComicWidth.custom(900));
    await open(tester);
    expect(tester.getSize(pictureOf(0)).width, 900);
  });

  comicTest('the whole window is filled when it is asked for', (tester) async {
    store.choice = const ComicChoice(width: ComicWidth.window);
    await open(tester);
    expect(tester.getSize(pictureOf(0)).width, _desktop.width);
  });

  comicTest(
    'a phone is filled, and its other way round has the column, at '
    'the same place',
    size: const Size(390, 844),
    (tester) async {
      store.choice = ComicChoice(width: ComicWidth.custom(600));
      await open(tester, page: 12);
      await tester.drag(find.byType(ComicStreamView), const Offset(0, -200));
      await tester.pumpAndSettle();
      expect(tester.getSize(pictureOf(11)).width, 390);
      final (page, fraction) = top(tester);
      tester.view.physicalSize = const Size(844, 390);
      await tester.pumpAndSettle();
      expect(tester.getSize(pictureOf(page)).width, 600);
      expect(top(tester).$1, page);
      expect(top(tester).$2, closeTo(fraction, 0.001));
    },
  );

  comicTest('a slider dragged through every width keeps the point at the top, '
      'and is written once it rests', (tester) async {
    final state = await open(tester, page: 20);
    await tester.drag(find.byType(ComicStreamView), const Offset(0, -333));
    await tester.pumpAndSettle();
    final (page, fraction) = top(tester);
    expect(fraction, greaterThan(0.1));
    for (final width in [720.0, 900.0, 1600.0, 1200.0, 400.0, 560.0]) {
      state.adjustChoice(ComicChoice(width: ComicWidth.custom(width)));
      await tester.pump();
      expect(tester.getSize(pictureOf(page)).width, width);
      expect(top(tester).$1, page, reason: '$width');
      expect(top(tester).$2, closeTo(fraction, 0.001), reason: '$width');
      // What is drawn over the page, its marks and areas, is where it is.
      expect(
        tester.getRect(
          find.byWidgetPredicate((w) => w is ComicPageLayer && w.page == page),
        ),
        tester.getRect(pictureOf(page)),
      );
    }
    expect(state.page, page + 1);
    expect(store.kept, isEmpty);
    await tester.pump(ComicChoiceKeeper.rest);
    expect(store.kept, [ComicChoice(width: ComicWidth.custom(560))]);
  });

  comicTest('at the end of the comic, wider keeps the point at the top, and '
      'narrower and back is where it was', (tester) async {
    store.choice = ComicChoice(width: ComicWidth.custom(500));
    final state = await open(tester);
    stream(tester).scrollToEdge(end: true);
    await tester.pumpAndSettle();
    // The place is the last page, which is shorter than the window.
    expect(state.page, _pages);
    final before = top(tester);
    expect(before.$1, _pages - 2);
    state.adjustChoice(ComicChoice(width: ComicWidth.custom(640)));
    await tester.pumpAndSettle();
    expect(top(tester).$1, before.$1);
    expect(top(tester).$2, closeTo(before.$2, 0.001));
    state.adjustChoice(ComicChoice(width: ComicWidth.custom(400)));
    await tester.pumpAndSettle();
    final view = tester.getRect(find.byType(ComicStreamView));
    expect(
      tester.getRect(pictureOf(_pages - 1)).bottom,
      closeTo(view.bottom, 0.01),
      reason: 'no further than the end',
    );
    state.adjustChoice(ComicChoice(width: ComicWidth.custom(500)));
    await tester.pumpAndSettle();
    expect(top(tester).$1, before.$1);
    expect(top(tester).$2, closeTo(before.$2, 0.001));
  });

  comicTest('Control and the wheel set the width, for this comic', (
    tester,
  ) async {
    final state = await open(tester, page: 5);
    await wheel(tester, -30);
    final width = tester.getSize(pictureOf(4)).width;
    expect(width, closeTo(700 * 1.105, 1));
    expect(stream(tester).zoom, 1);
    expect(state.choice.width, ComicWidth.custom(width));
    expect(store.kept, isEmpty);
    await tester.pump(ComicChoiceKeeper.rest);
    expect(store.kept.single.width, ComicWidth.custom(width));
    // Two turns before a frame are two turns.
    final mouse = TestPointer(1, PointerDeviceKind.mouse);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    GestureBinding.instance
      ..handlePointerEvent(
        mouse.hover(tester.getCenter(find.byType(ComicStreamView))),
      )
      ..handlePointerEvent(mouse.scroll(const Offset(0, -30)))
      ..handlePointerEvent(mouse.scroll(const Offset(0, -30)));
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pump();
    expect(
      tester.getSize(pictureOf(4)).width,
      closeTo(width * 1.105 * 1.105, 2),
    );
    await wheel(tester, 60);
    // A wheel that turns by less than a pixel at a time gets there too.
    for (var i = 0; i < 60; i++) {
      await wheel(tester, 0.1);
    }
    expect(tester.getSize(pictureOf(4)).width, lessThan(width - 5));
  });

  comicTest('past the window the wheel zooms, and what is kept is the window', (
    tester,
  ) async {
    final state = await open(tester, page: 5);
    await wheel(tester, -600);
    expect(stream(tester).zoom, greaterThan(1.5));
    expect(tester.getSize(pictureOf(4)).width, greaterThan(_desktop.width));
    // A width picked then is shown as it is.
    state.adjustChoice(ComicChoice(width: ComicWidth.custom(800)));
    await tester.pump();
    expect(tester.getSize(pictureOf(4)).width, 800);
    await wheel(tester, -600);
    // Closed before it rested: it is kept all the same.
    await tester.pumpWidget(const SizedBox());
    expect(store.kept.single.width, ComicWidth.window);
  });

  comicTest('the pages are decoded again once the width rests, and never go '
      'blank for it', (tester) async {
    final state = await open(tester, page: 5);
    RawImage raw() => tester.widget<RawImage>(
      find.descendant(of: pictureOf(4), matching: find.byType(RawImage)),
    );
    int asked() =>
        (tester.widget<Image>(pictureOf(4)).image as ComicPageImage).width;
    await tester.runAsync(() async {
      for (var i = 0; i < 250 && raw().image == null; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
        await tester.pump();
      }
    });
    expect(raw().image, isNotNull);
    final before = asked();
    for (final width in [900.0, 1200.0, 1500.0]) {
      state.adjustChoice(ComicChoice(width: ComicWidth.custom(width)));
      await tester.pump();
      expect(asked(), before, reason: 'not while it moves');
    }
    await tester.pump(ComicDecodeWidth.rest);
    await tester.pump();
    expect(asked(), greaterThanOrEqualTo(1500));
    expect(raw().image, isNotNull, reason: 'the picture it had stays');
  });
}

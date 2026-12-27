// Annotating a comic from its pane (#1420): a page, from the row; an area,
// drawn by a long press and a drag with a finger or by a drag with a mouse,
// adjusted by its handles, and offered Annotate and a link to it; where the
// notes annotated the comic, marked on its pages; a link that names an area,
// which outlines it; and its bookmarks (#1574).
//
// The comics are built here and read on the worker's isolate, which fake time
// never lets finish: the pane is pumped in real time until it has opened, and
// the crop that makes the annotation's picture is waited for the same way.
import 'dart:async';
import 'dart:io';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:niman/src/annotations/annotation.dart';
import 'package:niman/src/annotations/annotation_mark.dart';
import 'package:niman/src/annotations/annotation_mark_source.dart';
import 'package:niman/src/comic/comic_look.dart';
import 'package:niman/src/comic/comic_looks.dart';
import 'package:niman/src/comic/comic_options.dart';
import 'package:niman/src/comic/comic_session.dart';
import 'package:niman/src/markdown/render/mark_highlight.dart';
import 'package:niman/src/reading/book_location.dart';
import 'package:niman/src/reading/reading_positions.dart';
import 'package:niman/src/ui/attachment_view.dart';
import 'package:niman/src/ui/comic_areas.dart' show comicFlashDuration;
import 'package:niman/src/ui/comic_pane.dart';
import 'package:niman/src/ui/comic_zoom.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:path/path.dart' as p;

import '../fakes/comic_builder.dart';
import '../fakes/kept_bookmarks.dart';

/// Marks set by the test, the one opened recorded.
final class _Marks with KeptBookmarks implements AnnotationMarkSource {
  @override
  List<AnnotationMark> marks = const [];
  final List<AnnotationMark> opened = [];

  @override
  Future<List<AnnotationMark>> marksOf(String path) async => marks;

  @override
  Stream<Object?> get changes => const Stream.empty();

  @override
  void open(AnnotationMark mark) => opened.add(mark);

  @override
  Future<HighlightColour> get colour async => HighlightColour.yellow;

  @override
  Future<void> highlight(
    Annotation annotation, {
    HighlightColour? colour,
  }) async {}

  @override
  Future<void> recolour(AnnotationMark mark, HighlightColour colour) async {}

  @override
  Future<void> removeHighlight(AnnotationMark mark) async {}

  @override
  Future<void> annotateHighlight(AnnotationMark mark, String comment) async {}

  @override
  Future<String> keepGathered(String path, String section) async => '';
}

void main() {
  late Directory dir;
  late _Marks marks;
  late List<Annotation> annotated;
  setUp(() {
    dir = Directory.systemTemp.createTempSync('niman_comic_annotate_');
    ComicLooks.reset();
    marks = _Marks();
    annotated = [];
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
  String comic(int count, {Map<int, Object> pages = const {}}) =>
      writeTestComic(p.join(dir.path, 'story.cbz'), {
        for (var i = 0; i < count; i++)
          if (pages[i] == null)
            'p${i.toString().padLeft(2, '0')}.png': testPng(40, 60)
          else
            'p${i.toString().padLeft(2, '0')}.gif': pages[i]!,
      }).path;

  void annotateTest(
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
    ReadingPositions? positions,
    String? anchor,
    bool annotates = true,
  }) => MaterialApp(
    home: Scaffold(
      body: ComicPane(
        path: path,
        cacheDir: () async => p.join(dir.path, 'cache'),
        positions: positions,
        anchor: anchor,
        onAnnotate: annotates ? annotated.add : null,
        marks: marks,
      ),
    ),
  );

  Future<ComicPaneState> pump(
    WidgetTester tester,
    String path, {
    bool library = true,
    String? anchor,
    bool measured = true,
    bool annotates = true,
  }) async {
    late ComicPaneState state;
    await tester.runAsync(() async {
      await tester.pumpWidget(
        pane(
          path,
          positions: library ? ReadingPositions(dir.path) : null,
          anchor: anchor,
          annotates: annotates,
        ),
      );
      state = tester.state<ComicPaneState>(find.byType(ComicPane));
      for (var i = 0; i < 250 && state.session == null && !state.failed; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
      if (measured) await (state.session as ComicSession?)?.settled;
      // The marks are asked for as the pane opens.
      await Future<void>.delayed(const Duration(milliseconds: 20));
    });
    await tester.pumpAndSettle();
    return state;
  }

  void look({
    ComicMode mode = ComicMode.pages,
    ComicSpreads spreads = ComicSpreads.never,
  }) => ComicLooks.apply(ComicLook(mode: mode, spreads: spreads));

  /// Where page [page] (from 0) is on screen.
  Rect surface(WidgetTester tester, [int page = 0]) =>
      tester.getRect(find.byKey(Key('comic-page-surface-$page')));

  /// A point of the page, [x] and [y] as fractions of it.
  Offset onPage(WidgetTester tester, double x, double y, [int page = 0]) {
    final rect = surface(tester, page);
    return rect.topLeft + Offset(rect.width * x, rect.height * y);
  }

  /// Draws an area from [from] to [to], with a finger: a long press, then a
  /// drag.
  Future<void> drawWithFinger(
    WidgetTester tester,
    Offset from,
    Offset to,
  ) async {
    final touch = await tester.startGesture(from);
    await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
    await touch.moveTo(to);
    await touch.up();
    await tester.pumpAndSettle();
  }

  /// Draws an area from [from] to [to], with a mouse: a drag.
  Future<void> drawWithMouse(
    WidgetTester tester,
    Offset from,
    Offset to,
  ) async {
    final mouse = await tester.startGesture(
      from,
      kind: PointerDeviceKind.mouse,
    );
    await mouse.moveTo(from + (to - from) / 2);
    await mouse.moveTo(to);
    await mouse.up();
    await tester.pumpAndSettle();
  }

  /// Waits, in real time, for the annotation the crop is making to arrive:
  /// the page comes from the worker, the crop from an isolate, and each
  /// answer needs a frame for the pane to go on.
  Future<Annotation> annotation(WidgetTester tester) async {
    for (var i = 0; i < 250 && annotated.isEmpty; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump();
    }
    expect(annotated, hasLength(1));
    return annotated.single;
  }

  /// A tap on a mark, with the wait a double tap is given to be one.
  Future<void> tapMark(WidgetTester tester, Key key) async {
    await tester.tap(find.byKey(key));
    await tester.pump(kDoubleTapTimeout + const Duration(milliseconds: 20));
    await tester.pumpAndSettle();
  }

  const area = Key('comic-area');
  const menuAnnotate = Key('comic-area-annotate');
  const menuLink = Key('comic-area-link');

  group('an area, with a finger', () {
    annotateTest('a long press and a drag draw it, with handles and a menu', (
      tester,
    ) async {
      look();
      await pump(tester, comic(3));
      expect(find.byKey(area), findsNothing);
      await drawWithFinger(
        tester,
        onPage(tester, 0.25, 0.25),
        onPage(tester, 0.75, 0.75),
      );
      expect(find.byKey(area), findsOneWidget);
      final box = tester.getRect(find.byKey(area));
      final page = surface(tester);
      expect(box.left, closeTo(page.left + page.width * 0.25, 1));
      expect(box.right, closeTo(page.left + page.width * 0.75, 1));
      for (final corner in [
        'topLeft',
        'topRight',
        'bottomLeft',
        'bottomRight',
      ]) {
        expect(
          find.byKey(Key('comic-area-handle-$corner')),
          findsOneWidget,
          reason: corner,
        );
      }
      expect(find.byKey(menuAnnotate), findsOneWidget);
      expect(find.text(AppStrings.comicCopyAreaLink), findsOneWidget);
    });

    annotateTest('a swipe still turns the page', (tester) async {
      look();
      final state = await pump(tester, comic(3));
      await tester.dragFrom(onPage(tester, 0.8, 0.5), const Offset(-300, 0));
      await tester.pumpAndSettle();
      expect(state.page, 2);
      expect(find.byKey(area), findsNothing);
    });

    annotateTest('a handle moves a corner, the one across staying put', (
      tester,
    ) async {
      look();
      await pump(tester, comic(3));
      await drawWithFinger(
        tester,
        onPage(tester, 0.25, 0.25),
        onPage(tester, 0.75, 0.75),
      );
      final before = tester.getRect(find.byKey(area));
      final handle = tester.getCenter(
        find.byKey(const Key('comic-area-handle-bottomRight')),
      );
      final drag = await tester.startGesture(handle);
      await drag.moveBy(const Offset(-40, -60));
      await drag.moveBy(const Offset(-10, 0));
      await drag.up();
      await tester.pumpAndSettle();
      final after = tester.getRect(find.byKey(area));
      expect(after.topLeft, before.topLeft);
      expect(after.right, closeTo(before.right - 50, 2));
      expect(after.bottom, closeTo(before.bottom - 60, 2));
    });

    annotateTest('too small to be an area, it is dropped', (tester) async {
      look();
      await pump(tester, comic(3));
      final at = onPage(tester, 0.5, 0.5);
      await drawWithFinger(tester, at, at + const Offset(2, 2));
      expect(find.byKey(area), findsNothing);
      expect(find.byKey(menuAnnotate), findsNothing);
    });
  });

  group('an area, with a mouse', () {
    annotateTest('a drag draws it, and does not turn the page', (tester) async {
      look();
      final state = await pump(tester, comic(3));
      await drawWithMouse(
        tester,
        onPage(tester, 0.7, 0.3),
        onPage(tester, 0.2, 0.8),
      );
      expect(state.page, 1);
      expect(find.byKey(area), findsOneWidget);
      expect(find.byKey(menuAnnotate), findsOneWidget);
    });

    annotateTest('a click on a side still turns the page', (tester) async {
      look();
      final state = await pump(tester, comic(3));
      await tester.tapAt(
        onPage(tester, 0.9, 0.5),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pump(kDoubleTapTimeout + const Duration(milliseconds: 20));
      await tester.pumpAndSettle();
      expect(state.page, 2);
    });

    annotateTest('a zoomed page is panned by a drag, and drawn on with Shift', (
      tester,
    ) async {
      look();
      await pump(tester, comic(3));
      final centre = onPage(tester, 0.5, 0.5);
      await tester.tapAt(centre);
      await tester.pump(const Duration(milliseconds: 50));
      await tester.tapAt(centre);
      await tester.pumpAndSettle();
      expect(
        tester.state<ComicZoomState>(find.byType(ComicZoom).first).scale,
        2,
      );
      await drawWithMouse(tester, centre, centre + const Offset(60, 40));
      expect(find.byKey(area), findsNothing, reason: 'a plain drag pans');
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await drawWithMouse(
        tester,
        onPage(tester, 0.4, 0.4),
        onPage(tester, 0.6, 0.6),
      );
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      expect(find.byKey(area), findsOneWidget);
    });
  });

  group('the area annotated', () {
    annotateTest('is the page in percent, with its picture cropped from it', (
      tester,
    ) async {
      look();
      await pump(tester, comic(3));
      await drawWithMouse(
        tester,
        onPage(tester, 0.25, 0.25),
        onPage(tester, 0.75, 0.5),
      );
      await tester.tap(find.byKey(menuAnnotate));
      await tester.pump();
      final made = await annotation(tester);
      expect(made.path, 'story.cbz');
      expect(made.label, AppStrings.comicPageLabel(1));
      final place = made.place as PdfLocation;
      expect(place.page, 1);
      final got = place.area!;
      expect(got.left, closeTo(25, 0.2));
      expect(got.top, closeTo(25, 0.2));
      expect(got.right, closeTo(75, 0.2));
      expect(got.bottom, closeTo(50, 0.2));
      expect(made.quote, isEmpty);
      // The picture is the area of the page: 20 by 15 of its 40 by 60.
      final picture = made.picture!;
      expect(picture.name, 'story - p1');
      expect(picture.path, isNull, reason: 'stored when it is saved');
      final jpeg = img.decodeJpg(picture.bytes)!;
      expect((jpeg.width, jpeg.height), (20, 15));
      expect(find.byKey(area), findsNothing, reason: 'put away');
    });

    annotateTest('copies a link to the area', (tester) async {
      look();
      String? copied;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            copied = (call.arguments as Map)['text'] as String?;
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      await pump(tester, comic(3));
      await drawWithMouse(
        tester,
        onPage(tester, 0.5, 0.2),
        onPage(tester, 0.9, 0.6),
      );
      await tester.tap(find.byKey(menuLink));
      await tester.pumpAndSettle();
      expect(copied, startsWith('[[story.cbz#page=1&area=50,20,90,60'));
      expect(copied, endsWith('|${AppStrings.comicPageLabel(1)}]]'));
      expect(find.text(AppStrings.placeLinkCopied), findsOneWidget);
      expect(find.byKey(area), findsNothing);
      expect(annotated, isEmpty);
    });

    annotateTest('is dropped by a tap elsewhere, and by Esc', (tester) async {
      look();
      final state = await pump(tester, comic(3));
      await drawWithMouse(
        tester,
        onPage(tester, 0.2, 0.2),
        onPage(tester, 0.5, 0.5),
      );
      expect(find.byKey(area), findsOneWidget);
      await tester.tapAt(onPage(tester, 0.5, 0.9));
      await tester.pump(kDoubleTapTimeout + const Duration(milliseconds: 20));
      await tester.pumpAndSettle();
      expect(find.byKey(area), findsNothing);
      expect(state.page, 1, reason: 'the tap only dropped the area');

      await drawWithMouse(
        tester,
        onPage(tester, 0.2, 0.2),
        onPage(tester, 0.5, 0.5),
      );
      expect(find.byKey(area), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.byKey(area), findsNothing);
    });

    annotateTest('is dropped when the page turns', (tester) async {
      look();
      final state = await pump(tester, comic(3));
      await drawWithMouse(
        tester,
        onPage(tester, 0.2, 0.2),
        onPage(tester, 0.5, 0.5),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect(state.page, 2);
      expect(find.byKey(area), findsNothing);
    });
  });

  group('in a stream', () {
    annotateTest('a mouse drag draws an area on the page under it', (
      tester,
    ) async {
      look(mode: ComicMode.stream);
      await pump(tester, comic(3));
      final first = surface(tester);
      await drawWithMouse(
        tester,
        first.topLeft + Offset(first.width * 0.2, first.height * 0.2),
        first.topLeft + Offset(first.width * 0.8, first.height * 0.6),
      );
      expect(find.byKey(area), findsOneWidget);
      await tester.tap(find.byKey(menuAnnotate));
      await tester.pump();
      final made = await annotation(tester);
      expect((made.place as PdfLocation).page, 1);
      expect((made.place as PdfLocation).area!.left, closeTo(20, 0.2));
      expect((made.place as PdfLocation).area!.bottom, closeTo(60, 0.2));
    });
  });

  group('the page, from the row', () {
    annotateTest('the button annotates the page in view, with its picture', (
      tester,
    ) async {
      look();
      await pump(tester, comic(3));
      await tester.tap(find.byKey(const Key('comic-more-button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('comic-annotate')));
      await tester.pumpAndSettle();
      final made = await annotation(tester);
      expect(made.place, const PdfLocation(page: 1));
      expect(made.label, AppStrings.comicPageLabel(1));
      final jpeg = img.decodeJpg(made.picture!.bytes)!;
      expect((jpeg.width, jpeg.height), (40, 60), reason: 'the whole page');
    });

    annotateTest('a wide row has the button in place', (tester) async {
      look();
      await pump(tester, comic(3));
      await tester.tap(find.byKey(const Key('comic-annotate-button')));
      await tester.pumpAndSettle();
      expect((await annotation(tester)).place, const PdfLocation(page: 1));
    }, size: const Size(900, 800));

    annotateTest('with a pair on screen asks which page', (tester) async {
      look(spreads: ComicSpreads.wide);
      final state = await pump(tester, comic(5));
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect(state.page, 2);
      await tester.tap(find.byKey(const Key('comic-annotate-button')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('comic-annotate-page-2')), findsOneWidget);
      await tester.tap(find.byKey(const Key('comic-annotate-page-3')));
      await tester.pumpAndSettle();
      expect((await annotation(tester)).place, const PdfLocation(page: 3));
    }, size: const Size(1200, 700));

    annotateTest('a page that cannot be cropped is annotated without one, '
        'and says so', (tester) async {
      look();
      await pump(tester, comic(2, pages: {0: testGif(40, 60)}));
      await tester.tap(find.byKey(const Key('comic-more-button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('comic-annotate')));
      await tester.pumpAndSettle();
      final made = await annotation(tester);
      expect(made.picture, isNull);
      expect(made.place, const PdfLocation(page: 1));
      expect(find.text(AppStrings.annotationPictureFailed), findsOneWidget);
    });

    annotateTest('a comic outside a library cannot be annotated', (
      tester,
    ) async {
      look();
      await pump(tester, comic(3), library: false);
      final button = tester.widget<IconButton>(
        find.byKey(const Key('comic-annotate-button')),
      );
      expect(button.onPressed, isNull);
      await drawWithMouse(
        tester,
        onPage(tester, 0.2, 0.2),
        onPage(tester, 0.6, 0.6),
      );
      expect(find.byKey(area), findsNothing);
    }, size: const Size(900, 800));

    annotateTest('a shell that does not annotate leaves the button disabled', (
      tester,
    ) async {
      look();
      await pump(tester, comic(3), annotates: false);
      final button = tester.widget<IconButton>(
        find.byKey(const Key('comic-annotate-button')),
      );
      expect(button.onPressed, isNull);
    }, size: const Size(900, 800));
  });

  group('the marks', () {
    AnnotationMark mark(int page, {PageArea? at, int offset = 0}) =>
        AnnotationMark(
          note: 'Annotations/story.md',
          offset: offset,
          place: PdfLocation(page: page, area: at),
          title: 'Page $page',
        );
    const top = (left: 10.0, top: 10.0, right: 60.0, bottom: 40.0);

    annotateTest('an area is outlined, a page has its count in the corner', (
      tester,
    ) async {
      look();
      marks.marks = [mark(1, at: top), mark(1), mark(2)];
      await pump(tester, comic(3));
      expect(find.byKey(const Key('comic-mark-area-0')), findsOneWidget);
      final outline = tester.getRect(
        find.byKey(const Key('comic-mark-area-0')),
      );
      final page = surface(tester);
      expect(outline.left, closeTo(page.left + page.width * 0.1, 1));
      expect(outline.bottom, closeTo(page.top + page.height * 0.4, 1));
      expect(
        find.descendant(
          of: find.byKey(const Key('comic-mark-badge')),
          matching: find.text('2'),
        ),
        findsOneWidget,
        reason: 'two annotations on the first page',
      );
      // The second page's own.
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('comic-mark-area-0')), findsNothing);
      expect(
        find.descendant(
          of: find.byKey(const Key('comic-mark-badge')),
          matching: find.text('1'),
        ),
        findsOneWidget,
      );
    });

    annotateTest('a page without annotations has no mark', (tester) async {
      look();
      marks.marks = [mark(2, at: top)];
      await pump(tester, comic(3));
      expect(find.byKey(const Key('comic-mark-badge')), findsNothing);
      expect(find.byKey(const Key('comic-mark-area-0')), findsNothing);
    });

    annotateTest('a tap on an outline opens its annotation', (tester) async {
      look();
      final one = mark(1, at: top, offset: 12);
      marks.marks = [one];
      await pump(tester, comic(3));
      await tapMark(tester, const Key('comic-mark-area-0'));
      expect(marks.opened, [one]);
    });

    annotateTest('a tap on the badge asks which, when there are several', (
      tester,
    ) async {
      look();
      final first = mark(1, at: top, offset: 1);
      final second = mark(1, offset: 2);
      marks.marks = [first, second];
      await pump(tester, comic(3));
      await tapMark(tester, const Key('comic-mark-badge'));
      expect(find.byKey(const Key('annotation-marks')), findsOneWidget);
      await tester.tap(find.byKey(const Key('annotation-mark-1')));
      await tester.pumpAndSettle();
      expect(marks.opened, [second]);
    });

    annotateTest('follow the zoom, and keep their stroke', (tester) async {
      look();
      marks.marks = [mark(1, at: top)];
      await pump(tester, comic(3));
      final before = tester.getRect(find.byKey(const Key('comic-mark-area-0')));
      final centre = onPage(tester, 0.5, 0.5);
      await tester.tapAt(centre);
      await tester.pump(const Duration(milliseconds: 50));
      await tester.tapAt(centre);
      await tester.pumpAndSettle();
      final after = tester.getRect(find.byKey(const Key('comic-mark-area-0')));
      expect(after.width, closeTo(before.width * 2, 2));
      expect(after.height, closeTo(before.height * 2, 2));
    });

    annotateTest('a marked comic outside a library has none', (tester) async {
      look();
      marks.marks = [mark(1, at: top)];
      await pump(tester, comic(3), library: false);
      expect(find.byKey(const Key('comic-mark-area-0')), findsNothing);
    });
  });

  group('a link that names an area', () {
    annotateTest('opens its page and outlines the area for a few seconds', (
      tester,
    ) async {
      look();
      final state = await pump(
        tester,
        comic(5),
        anchor: 'page=2&area=10,20,60,50',
      );
      expect(state.page, 2);
      expect(find.byKey(const Key('comic-area-flash')), findsOneWidget);
      final outline = tester.getRect(find.byKey(const Key('comic-area-flash')));
      final page = surface(tester, 1);
      expect(outline.left, closeTo(page.left + page.width * 0.1, 1));
      expect(outline.top, closeTo(page.top + page.height * 0.2, 1));
      // The outline's timer was started as the comic opened, in real time.
      await tester.runAsync(
        () => Future<void>.delayed(
          comicFlashDuration + const Duration(milliseconds: 200),
        ),
      );
      await tester.pump();
      expect(find.byKey(const Key('comic-area-flash')), findsNothing);
    });

    annotateTest('a link to the page alone outlines nothing', (tester) async {
      look();
      await pump(tester, comic(5), anchor: 'page=2');
      expect(find.byKey(const Key('comic-area-flash')), findsNothing);
    });

    annotateTest('in a stream, brings the area into view', (tester) async {
      look(mode: ComicMode.stream);
      final state = await pump(
        tester,
        comic(5),
        anchor: 'page=3&area=10,40,60,60',
      );
      expect(state.page, 3);
      expect(find.byKey(const Key('comic-area-flash')), findsOneWidget);
      final outline = tester.getRect(find.byKey(const Key('comic-area-flash')));
      final view = tester.getRect(find.byType(ComicPane));
      expect(view.contains(outline.center), isTrue);
    });

    annotateTest('followed again, outlines the new one', (tester) async {
      look();
      final path = comic(5);
      final anchor = ValueNotifier<String>('page=2&area=10,20,60,50');
      addTearDown(anchor.dispose);
      await tester.runAsync(() async {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: ValueListenableBuilder(
                valueListenable: anchor,
                builder: (context, value, _) => ComicPane(
                  path: path,
                  cacheDir: () async => p.join(dir.path, 'cache'),
                  positions: ReadingPositions(dir.path),
                  anchor: value,
                  onAnnotate: annotated.add,
                  marks: marks,
                ),
              ),
            ),
          ),
        );
        final state = tester.state<ComicPaneState>(find.byType(ComicPane));
        for (var i = 0; i < 250 && state.session == null; i++) {
          await Future<void>.delayed(const Duration(milliseconds: 20));
        }
        await (state.session as ComicSession?)?.settled;
      });
      await tester.pumpAndSettle();
      final state = tester.state<ComicPaneState>(find.byType(ComicPane));
      expect(state.page, 2);
      anchor.value = 'page=4&area=30,30,80,70';
      await tester.pumpAndSettle();
      expect(state.page, 4);
      final outline = tester.getRect(find.byKey(const Key('comic-area-flash')));
      final page = surface(tester, 3);
      expect(outline.left, closeTo(page.left + page.width * 0.3, 1));
    });
  });

  testWidgets('the attachment view hands a comic what annotates it', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AttachmentView(
            path: p.join(dir.path, 'missing.cbz'),
            onAnnotate: annotated.add,
            marks: marks,
          ),
        ),
      ),
    );
    final comic = tester.widget<ComicPane>(find.byType(ComicPane));
    expect(comic.onAnnotate, isNotNull);
    expect(comic.marks, same(marks));
    await tester.pumpWidget(const SizedBox());
  });

  group('bookmarks (#1574)', () {
    Finder button() => find.byKey(const Key('bookmark-button'));
    Finder ribbon() => find.byKey(const Key('bookmark-ribbon'));
    bool filled(WidgetTester tester) =>
        tester.widget<IconButton>(button()).isSelected!;

    AnnotationMark on(int page, {String? name}) => AnnotationMark(
      note: 'Annotations/story.md',
      offset: page,
      end: page + 1,
      place: PdfLocation(page: page),
      bookmark: true,
      label: name,
    );

    annotateTest('the button keeps the page, takes it away, and Undo puts it '
        'back', (tester) async {
      look();
      await pump(tester, comic(4), anchor: 'page=2');
      expect(filled(tester), isFalse);
      await tester.tap(button());
      await tester.pumpAndSettle();
      final put = marks.marks.single;
      expect(put.isBookmark, isTrue);
      expect(put.place, const PdfLocation(page: 2));
      expect(put.label, AppStrings.comicPageLabel(2));
      expect(put.quote, isEmpty);
      expect(filled(tester), isTrue);
      expect(ribbon(), findsOneWidget);
      expect(find.byKey(const Key('comic-mark-badge')), findsNothing);

      await tester.tap(button());
      await tester.pumpAndSettle();
      expect(marks.marks, isEmpty);
      expect(ribbon(), findsNothing);
      await tester.tap(find.text(AppStrings.actionUndo));
      await tester.pumpAndSettle();
      expect(marks.marks, [put]);
      expect(filled(tester), isTrue);
    });

    annotateTest(
      'a spread is bookmarked by its first page, and filled by '
      'either',
      size: const Size(1200, 800),
      (tester) async {
        look(spreads: ComicSpreads.always);
        final state = await pump(tester, comic(6), anchor: 'page=2');
        expect(state.page, 2);
        await tester.tap(button());
        await tester.pumpAndSettle();
        expect(marks.marks.single.place, const PdfLocation(page: 2));

        marks.marks = [on(3)];
        await tester.pumpWidget(const SizedBox());
        await tester.runAsync(ComicSession.closed);
        await pump(tester, comic(6), anchor: 'page=2');
        expect(filled(tester), isTrue, reason: 'the second of the two');
      },
    );

    annotateTest(
      'the list says the page, and goes there',
      size: const Size(1200, 800),
      (tester) async {
        look();
        marks.marks = [on(4, name: 'The storm'), on(3)];
        final state = await pump(tester, comic(4));
        expect(filled(tester), isFalse);
        await tester.tap(find.byKey(const Key('comic-bookmarks-button')));
        await tester.pumpAndSettle();
        // In the comic's order; a comic has no contents to switch to.
        expect(find.byKey(const Key('reader-panel-switch')), findsNothing);
        Finder row(int index) => find.byKey(Key('reader-bookmark-$index'));
        Finder says(int index, String text) =>
            find.descendant(of: row(index), matching: find.text(text));
        expect(says(0, AppStrings.comicPageLabel(3)), findsOneWidget);
        expect(says(0, '${AppStrings.comicPageLabel(3)}, 75%'), findsOneWidget);
        expect(says(1, 'The storm'), findsOneWidget);
        expect(
          says(1, '${AppStrings.comicPageLabel(4)}, 100%'),
          findsOneWidget,
        );
        await tester.tap(row(1));
        await tester.pumpAndSettle();
        expect(state.page, 4);
        expect(filled(tester), isTrue);
      },
    );

    annotateTest(
      'has a tick on the wide track, and a tap near one goes '
      'there (#1575)',
      size: const Size(1200, 800),
      (tester) async {
        look();
        marks.marks = [on(5)];
        final state = await pump(tester, comic(10));
        final track = tester.getRect(
          find.byKey(const Key('comic-progress-track')),
        );
        final tick = tester.getRect(find.byKey(const Key('bookmark-tick-0')));
        expect(tick.center.dx, closeTo(track.center.dx, 2));
        await tester.tapAt(tick.center + const Offset(8, 0));
        await tester.pumpAndSettle();
        expect(state.page, 5);
        // Elsewhere a tap is the track's own.
        await tester.tapAt(track.centerRight - const Offset(2, 0));
        await tester.pumpAndSettle();
        expect(state.page, 10);
      },
    );

    annotateTest("a phone's list is in the comic's sheet", (tester) async {
      look();
      marks.marks = [on(3)];
      final state = await pump(tester, comic(4));
      await tester.tap(find.byKey(const Key('comic-more-button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('comic-bookmarks')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('reader-bookmark-0')));
      await tester.pumpAndSettle();
      expect(state.page, 3);
    });

    annotateTest('the key does what the button does', (tester) async {
      look();
      await pump(tester, comic(3));
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyD);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pumpAndSettle();
      expect(marks.marks.single.place, const PdfLocation(page: 1));
    });

    annotateTest('outside a library the button is greyed, and says why', (
      tester,
    ) async {
      look();
      await pump(tester, comic(3), library: false);
      final off = tester.widget<IconButton>(button());
      expect(off.onPressed, isNull);
      expect(off.tooltip, AppStrings.bookmarkNeedsLibrary);
    });
  });
}

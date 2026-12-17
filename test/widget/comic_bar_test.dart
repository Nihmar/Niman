// A comic's row (#1420): one line, a thumb high, on a narrow pane — the
// pages, the progress, full screen, more — and on a wide one a book's three
// zones: the comic's name over the page, the track across the room left, the
// pages, the look, the link and full screen in groups at the end. The rest is
// in the sheet from "more".
// Its progress line says the page, and the track is the comic's scrubber.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/settings/library_settings.dart' show LinkType;
import 'package:niman/src/reading/book_location.dart';
import 'package:niman/src/ui/comic_bar.dart';
import 'package:niman/src/ui/comic_progress_line.dart';
import 'package:niman/src/ui/epub_bar.dart';
import 'package:niman/src/ui/epub_progress_line.dart' show EpubProgressShape;
import 'package:niman/src/ui/file_tree_context.dart';
import 'package:niman/src/ui/place_link_button.dart';
import 'package:niman/src/ui/reader_contents/reader_contents.dart';
import 'package:niman/src/ui/row_group_divider.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:path/path.dart' as p;

void main() {
  late Directory dir;
  late String path;
  setUp(() {
    dir = Directory.systemTemp.createTempSync('niman_comic_bar_');
    path = p.join(dir.path, 'Rotta per Orione.cbz');
    File(path).writeAsStringSync('x');
  });
  tearDown(() => dir.deleteSync(recursive: true));

  const pagesKey = Key('comic-pages-button');
  const lookKey = Key('comic-look-button');
  const fullKey = Key('comic-full-screen-button');
  const moreKey = Key('comic-more-button');
  const progressKey = Key('comic-progress');

  Future<void> pumpBar(
    WidgetTester tester, {
    required double width,
    bool full = true,
    ValueChanged<Rect?>? onEditLook,
    ValueChanged<Rect?>? onPages,
    ValueChanged<Rect?>? onAnnotate,
    PlaceToLink? Function()? here,
    ValueNotifier<ComicHere>? at,
    int pageCount = 48,
    bool rightToLeft = false,
    ValueChanged<int>? onJump,
    VoidCallback? onFullScreen,
  }) async {
    tester.view.physicalSize = Size(width, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final here0 = at ?? ValueNotifier<ComicHere>((first: 11, last: 11));
    addTearDown(here0.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Align(
            alignment: Alignment.bottomCenter,
            child: ComicBar(
              path: path,
              launcher: const OsLauncher(),
              linkType: LinkType.wikilink,
              onEditLook: full ? (anchor) => onEditLook?.call(anchor) : null,
              onPages: full ? (anchor) => onPages?.call(anchor) : null,
              onAnnotate: onAnnotate,
              here: full ? here ?? () => null : null,
              onFullScreen: onFullScreen,
              progress: ({required shape, heading}) => ComicProgressLine(
                pageCount: pageCount,
                here: here0,
                rightToLeft: rightToLeft,
                onJump: onJump,
                shape: shape,
                heading: heading,
              ),
            ),
          ),
        ),
      ),
    );
  }

  group('on a narrow pane', () {
    testWidgets('lays out in the least a page keeps beside the panel', (
      tester,
    ) async {
      await pumpBar(tester, width: ReaderContents.minTextWidth);
      expect(tester.takeException(), isNull);
      final row = tester.getRect(find.byType(ComicBar));
      for (final button in find.byType(IconButton).evaluate()) {
        final at = tester.getRect(find.byWidget(button.widget));
        expect(at.left, greaterThanOrEqualTo(row.left));
        expect(at.right, lessThanOrEqualTo(row.right));
      }
    });

    testWidgets('is one line, a thumb high: pages, progress, full screen, '
        'more', (tester) async {
      await pumpBar(tester, width: 400);
      expect(find.byKey(pagesKey), findsOneWidget);
      expect(find.byKey(progressKey), findsOneWidget);
      expect(find.byKey(fullKey), findsOneWidget);
      expect(find.byKey(moreKey), findsOneWidget);
      // The name is the app bar's, and the look and the link are in the
      // sheet.
      expect(find.text(p.basename(path)), findsNothing);
      expect(find.byKey(lookKey), findsNothing);
      expect(find.byKey(const Key('place-link-button')), findsNothing);
      expect(
        tester.getSize(find.byType(ComicBar)).height,
        kMinInteractiveDimension,
      );
    });

    testWidgets('says the page and how far through the comic it is', (
      tester,
    ) async {
      await pumpBar(tester, width: 400);
      expect(
        find.text(AppStrings.comicPageOf(12, 48, 25)),
        findsOneWidget,
        reason: 'page 12 of 48, a quarter of the way',
      );
    });

    testWidgets('has the look and the link in the sheet from more', (
      tester,
    ) async {
      Rect? looked = Rect.zero;
      await pumpBar(
        tester,
        width: 400,
        onEditLook: (anchor) => looked = anchor,
        here: () =>
            (path: 'a.cbz', place: const PdfLocation(page: 3), label: 'a'),
      );
      await tester.tap(find.byKey(moreKey));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('comic-look')), findsOneWidget);
      expect(find.byKey(const Key('comic-copyLink')), findsOneWidget);
      await tester.tap(find.byKey(const Key('comic-look')));
      await tester.pumpAndSettle();
      expect(looked, isNot(Rect.zero));
    });

    testWidgets('annotates from the sheet from more (#1420), greyed when the '
        'comic cannot be annotated', (tester) async {
      Rect? annotated = Rect.zero;
      await pumpBar(
        tester,
        width: 400,
        onAnnotate: (anchor) => annotated = anchor,
      );
      expect(find.byKey(const Key('comic-annotate-button')), findsNothing);
      await tester.tap(find.byKey(moreKey));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('comic-annotate')), findsOneWidget);
      expect(find.text(AppStrings.annotateAction), findsOneWidget);
      await tester.tap(find.byKey(const Key('comic-annotate')));
      await tester.pumpAndSettle();
      expect(annotated, isNot(Rect.zero));

      await pumpBar(tester, width: 400);
      await tester.tap(find.byKey(moreKey));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<ListTile>(find.byKey(const Key('comic-annotate')))
            .enabled,
        isFalse,
      );
    });

    testWidgets('keeps every button in its place, disabled, until the comic '
        'is open', (tester) async {
      await pumpBar(tester, width: 400, full: false);
      expect(tester.widget<IconButton>(find.byKey(pagesKey)).onPressed, isNull);
      expect(tester.widget<IconButton>(find.byKey(fullKey)).onPressed, isNull);
      expect(find.byKey(moreKey), findsOneWidget);
    });
  });

  group('on a wide pane', () {
    testWidgets('names the comic, shows the progress beside it and carries '
        'the pages, the look, the link and full screen', (tester) async {
      await pumpBar(tester, width: 900);
      final name = find.byKey(const Key('comic-progress-heading'));
      expect(tester.widget<Text>(name).data, p.basenameWithoutExtension(path));
      expect(find.byKey(progressKey), findsOneWidget);
      final label = find.text(AppStrings.comicPageOf(12, 48, 25));
      expect(
        tester.getRect(name).bottom,
        lessThanOrEqualTo(tester.getRect(label).top),
        reason: 'the name over the page',
      );
      final track = tester.getRect(find.byKey(const Key('comic-scrubber')));
      expect(
        track.right,
        closeTo(tester.getRect(find.byKey(pagesKey)).left - EpubBar.wideGap, 9),
        reason: 'the track runs up to the buttons',
      );
      expect(find.byType(RowGroupDivider), findsNWidgets(2));
      expect(find.byKey(pagesKey), findsOneWidget);
      expect(find.byKey(lookKey), findsOneWidget);
      expect(find.byKey(const Key('place-link-button')), findsOneWidget);
      expect(find.byKey(fullKey), findsOneWidget);
      // The look is an outline of sliders, not a filled icon.
      expect(
        tester
            .widget<Icon>(
              find.descendant(
                of: find.byKey(lookKey),
                matching: find.byType(Icon),
              ),
            )
            .icon,
        Icons.tune,
      );
    });

    testWidgets('puts the look, the pages and full screen to work', (
      tester,
    ) async {
      var looked = 0;
      var paged = 0;
      var full = 0;
      await pumpBar(
        tester,
        width: 900,
        onEditLook: (_) => looked++,
        onPages: (_) => paged++,
        onFullScreen: () => full++,
      );
      await tester.tap(find.byKey(lookKey));
      await tester.tap(find.byKey(pagesKey));
      await tester.tap(find.byKey(fullKey));
      expect([looked, paged, full], [1, 1, 1]);
    });

    testWidgets('has the annotate button between the look and the link '
        '(#1420)', (tester) async {
      var annotated = 0;
      await pumpBar(tester, width: 900, onAnnotate: (_) => annotated++);
      const key = Key('comic-annotate-button');
      expect(
        tester.getCenter(find.byKey(lookKey)).dx,
        lessThan(tester.getCenter(find.byKey(key)).dx),
      );
      expect(
        tester.getCenter(find.byKey(key)).dx,
        lessThan(
          tester.getCenter(find.byKey(const Key('place-link-button'))).dx,
        ),
      );
      expect(
        tester
            .widget<Icon>(
              find.descendant(of: find.byKey(key), matching: find.byType(Icon)),
            )
            .icon,
        Icons.edit_note,
      );
      await tester.tap(find.byKey(key));
      expect(annotated, 1);
    });

    testWidgets('keeps the annotate button, disabled, where the comic cannot '
        'be annotated', (tester) async {
      await pumpBar(tester, width: 900);
      expect(
        tester
            .widget<IconButton>(find.byKey(const Key('comic-annotate-button')))
            .onPressed,
        isNull,
      );
    });

    testWidgets('keeps the look button, disabled, with no sheet to open', (
      tester,
    ) async {
      await pumpBar(tester, width: 900, full: false);
      expect(find.byKey(lookKey), findsOneWidget);
      expect(tester.widget<IconButton>(find.byKey(lookKey)).onPressed, isNull);
    });
  });

  group('the progress line', () {
    testWidgets('says the pages of a spread, and counts the last of them', (
      tester,
    ) async {
      await pumpBar(
        tester,
        width: 400,
        pageCount: 180,
        at: ValueNotifier<ComicHere>((first: 11, last: 12)),
      );
      expect(
        find.text(AppStrings.comicPagesOf(12, 13, 180, 7)),
        findsOneWidget,
      );
    });

    testWidgets('follows the reader', (tester) async {
      final at = ValueNotifier<ComicHere>((first: 0, last: 0));
      await pumpBar(tester, width: 400, at: at, pageCount: 4);
      expect(find.text(AppStrings.comicPageOf(1, 4, 25)), findsOneWidget);
      at.value = (first: 3, last: 3);
      await tester.pump();
      expect(find.text(AppStrings.comicPageOf(4, 4, 100)), findsOneWidget);
    });

    double fillEdge(WidgetTester tester, {required bool right}) {
      final fill = find.byKey(const Key('comic-progress-fill'));
      final track = find.byKey(const Key('comic-progress-track'));
      return right
          ? tester.getTopRight(track).dx - tester.getTopRight(fill).dx
          : tester.getTopLeft(fill).dx - tester.getTopLeft(track).dx;
    }

    testWidgets('fills its track from the left', (tester) async {
      await pumpBar(tester, width: 400);
      expect(fillEdge(tester, right: false), 0);
      final fill = tester.getSize(find.byKey(const Key('comic-progress-fill')));
      final track = tester.getSize(
        find.byKey(const Key('comic-progress-track')),
      );
      expect(fill.width, closeTo(track.width * 0.25, 0.5));
    });

    testWidgets('fills its track from the right when the comic is read from '
        'right to left', (tester) async {
      await pumpBar(tester, width: 400, rightToLeft: true);
      expect(fillEdge(tester, right: true), 0);
      expect(
        tester.getSize(find.byKey(const Key('comic-progress-fill'))).width,
        greaterThan(0),
      );
    });

    testWidgets('goes to the page a tap on the track stands for', (
      tester,
    ) async {
      final jumps = <int>[];
      await pumpBar(tester, width: 400, onJump: jumps.add);
      final track = find.byKey(const Key('comic-progress-track'));
      await tester.tapAt(tester.getTopRight(track) + const Offset(-1, 2));
      await tester.tapAt(tester.getTopLeft(track) + const Offset(1, 2));
      expect(jumps, [47, 0]);
    });

    testWidgets('counts a tap on the track from the right when the comic is '
        'read from right to left', (tester) async {
      final jumps = <int>[];
      await pumpBar(tester, width: 400, rightToLeft: true, onJump: jumps.add);
      final track = find.byKey(const Key('comic-progress-track'));
      await tester.tapAt(tester.getTopLeft(track) + const Offset(1, 2));
      expect(jumps, [47]);
    });

    testWidgets('shows the pages a drag passes and goes where it lets go', (
      tester,
    ) async {
      final jumps = <int>[];
      await pumpBar(tester, width: 400, pageCount: 11, onJump: jumps.add);
      final track = find.byKey(const Key('comic-progress-track'));
      final start = tester.getTopLeft(track) + const Offset(2, 2);
      final width = tester.getSize(track).width;
      final gesture = await tester.startGesture(start);
      await gesture.moveBy(Offset(width / 2, 0));
      await gesture.moveBy(const Offset(1, 0));
      await tester.pump();
      expect(jumps, isEmpty, reason: 'nothing is loaded while it passes');
      expect(find.textContaining('6'), findsWidgets);
      await gesture.up();
      await tester.pump();
      expect(jumps, hasLength(1));
      expect(jumps.single, inInclusiveRange(4, 6));
    });

    group('to a screen reader (#1440)', () {
      final adjustable = find.semantics.byAction(SemanticsAction.increase);

      testWidgets('is adjustable: it says how far, and an increase and a '
          'decrease turn a page', (tester) async {
        final semantics = tester.ensureSemantics();
        final jumps = <int>[];
        await pumpBar(tester, width: 400, onJump: jumps.add);
        expect(
          tester.getSemantics(find.byKey(progressKey)),
          isSemantics(
            hasIncreaseAction: true,
            hasDecreaseAction: true,
            value: '25%',
            increasedValue: '27%',
            decreasedValue: '23%',
          ),
        );
        tester.semantics.increase(adjustable);
        tester.semantics.decrease(adjustable);
        expect(jumps, [12, 10]);
        semantics.dispose();
      });

      testWidgets('turns on from the last page of a spread, and back from '
          'its first', (tester) async {
        final semantics = tester.ensureSemantics();
        final jumps = <int>[];
        await pumpBar(
          tester,
          width: 400,
          onJump: jumps.add,
          at: ValueNotifier<ComicHere>((first: 11, last: 12)),
        );
        tester.semantics.increase(adjustable);
        tester.semantics.decrease(adjustable);
        expect(jumps, [13, 10]);
        semantics.dispose();
      });

      testWidgets('goes forward toward the end when the comic is read from '
          'right to left', (tester) async {
        final semantics = tester.ensureSemantics();
        final jumps = <int>[];
        await pumpBar(tester, width: 400, rightToLeft: true, onJump: jumps.add);
        tester.semantics.increase(adjustable);
        expect(jumps, [12]);
        semantics.dispose();
      });

      testWidgets('turns a tenth of a long strip, and stops at its ends', (
        tester,
      ) async {
        final semantics = tester.ensureSemantics();
        final jumps = <int>[];
        final at = ValueNotifier<ComicHere>((first: 100, last: 100));
        await pumpBar(
          tester,
          width: 400,
          pageCount: 200,
          onJump: jumps.add,
          at: at,
        );
        tester.semantics.increase(adjustable);
        tester.semantics.decrease(adjustable);
        expect(jumps, [120, 80]);
        at.value = (first: 195, last: 195);
        await tester.pump();
        tester.semantics.increase(adjustable);
        expect(jumps.last, 199);
        at.value = (first: 3, last: 3);
        await tester.pump();
        tester.semantics.decrease(adjustable);
        expect(jumps.last, 0);
        semantics.dispose();
      });

      testWidgets('is only a label where nothing goes to a page', (
        tester,
      ) async {
        final semantics = tester.ensureSemantics();
        await pumpBar(tester, width: 400);
        expect(adjustable, findsNothing);
        semantics.dispose();
      });
    });

    testWidgets('as a hairline shows the controls when it is tapped', (
      tester,
    ) async {
      var shown = 0;
      final at = ValueNotifier<ComicHere>((first: 0, last: 0));
      addTearDown(at.dispose);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ComicProgressLine(
              pageCount: 10,
              here: at,
              rightToLeft: false,
              onControls: () => shown++,
              shape: EpubProgressShape.hairline,
            ),
          ),
        ),
      );
      await tester.tap(find.byKey(progressKey));
      expect(shown, 1);
      expect(find.byKey(const Key('comic-scrubber')), findsNothing);
    });
  });
}

// The highlights and annotations of a library book's page (#1524): the
// heading, each mark, the colours, and a book with thousands of them; and its
// bookmarks, over them (#1575).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/annotations/annotation_mark.dart';
import 'package:niman/src/markdown/render/mark_highlight.dart';
import 'package:niman/src/ui/shelf/book/local_book_mark_tile.dart';
import 'package:niman/src/ui/strings.dart';

import '../fakes/fake_local_book_source.dart';
import '../fakes/local_book_harness.dart';

void main() {
  LocalBookHarness harness(WidgetTester tester, List<AnnotationMark> marks) =>
      LocalBookHarness(
        tester,
        source: FakeLocalBookSource(book: fakeLocalBook(marks: marks)),
      );

  testWidgets('has no section for a book with no marks', (tester) async {
    final h = harness(tester, []);
    await h.open();
    expect(h.key('local-book-marks-heading'), findsNothing);
    expect(find.byType(LocalBookMarkTile), findsNothing);
  });

  testWidgets('has a heading with the count', (tester) async {
    final h = harness(tester, [
      fakeHighlight(0),
      fakeAnnotation(1, title: 'T'),
    ]);
    await h.open();
    expect(
      find.text('${AppStrings.gatherHighlightsHeading} \u00b7 2'),
      findsOneWidget,
    );
    expect(find.byType(LocalBookMarkTile), findsNWidgets(2));
  });

  testWidgets('lists the bookmarks apart, over the highlights, and a tap opens '
      'the book there (#1575)', (tester) async {
    final h = LocalBookHarness(
      tester,
      source: FakeLocalBookSource(
        book: fakeLocalBook(
          marks: [fakeHighlight(0)],
          bookmarks: [
            fakeBookmark(4, label: 'The storm', quote: 'A wall of sand'),
            fakeBookmark(8, label: 'Page 9'),
          ],
        ),
      ),
    );
    await h.open();
    expect(find.text('${AppStrings.bookmarks} \u00b7 2'), findsOneWidget);
    expect(find.text('The storm'), findsOneWidget);
    expect(find.text('A wall of sand'), findsOneWidget);
    expect(find.text('Page 9'), findsOneWidget);
    expect(
      tester.getTopLeft(h.key('local-book-bookmark-1')).dy,
      lessThan(tester.getTopLeft(h.key('local-book-mark-0')).dy),
    );
    await tester.tap(h.key('local-book-bookmark-0'));
    expect(h.log, ['place:5']);
  });

  testWidgets('a tap opens the place of the mark', (tester) async {
    final h = harness(tester, [fakeHighlight(0), fakeHighlight(6)]);
    await h.open();
    await tester.tap(h.key('local-book-mark-1'));
    expect(h.log, ['place:7']);
  });

  testWidgets('says what a tap does to a screen reader', (tester) async {
    final handle = tester.ensureSemantics();
    final h = harness(tester, [fakeHighlight(0)]);
    await h.open();
    expect(
      tester.getSemantics(h.key('local-book-mark-0')),
      matchesSemantics(
        label: 'Highlighted passage 0',
        hint: AppStrings.shelfOpenPlace,
        isButton: true,
        isEnabled: true,
        hasEnabledState: true,
        isFocusable: true,
        hasTapAction: true,
        hasFocusAction: true,
      ),
    );
    handle.dispose();
  });

  testWidgets("shows a highlight's quote and the place's label", (
    tester,
  ) async {
    final h = harness(tester, [
      fakeHighlight(0, quote: 'A quote', label: 'Dune, p. 34'),
    ]);
    await h.open();
    expect(find.text('A quote'), findsOneWidget);
    expect(find.text('Dune, p. 34'), findsOneWidget);
  });

  testWidgets("shows an annotation's quote and its comment", (tester) async {
    final h = harness(tester, [
      fakeAnnotation(0, quote: 'Quoted', title: 'Heading', comment: 'Why'),
    ]);
    await h.open();
    expect(find.text('Quoted'), findsOneWidget);
    expect(find.text('Why'), findsOneWidget);
    expect(find.text('Heading'), findsNothing);
  });

  testWidgets("shows an annotation's title when it quotes nothing", (
    tester,
  ) async {
    final h = harness(tester, [
      fakeAnnotation(0, title: 'Heading', comment: 'Why', label: 'p. 3'),
    ]);
    await h.open();
    expect(find.text('Heading'), findsOneWidget);
    expect(find.text('Why'), findsOneWidget);
    expect(find.text('p. 3'), findsOneWidget);
  });

  testWidgets('shows the label of a mark that says nothing else', (
    tester,
  ) async {
    final h = harness(tester, [fakeAnnotation(0, label: 'p. 3')]);
    await h.open();
    expect(find.text('p. 3'), findsOneWidget);
  });

  testWidgets('on a wide page the marks sit under the rest, not the cover', (
    tester,
  ) async {
    final h = harness(tester, [fakeHighlight(0)]);
    await h.open();
    expect(
      tester.getTopLeft(h.key('local-book-mark-0')).dx,
      tester.getTopLeft(h.key('local-book-title')).dx,
    );
  });

  testWidgets('on a narrow page the marks take the width', (tester) async {
    final h = harness(tester, [fakeHighlight(0)]);
    await h.open(size: const Size(400, 850));
    final tile = tester.getRect(h.key('local-book-mark-0'));
    expect(tile.left, 16);
    expect(tile.right, 384);
  });

  for (final brightness in Brightness.values) {
    testWidgets('a highlight is readable on every colour, $brightness', (
      tester,
    ) async {
      for (final colour in HighlightColour.values) {
        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData(brightness: brightness),
            home: Scaffold(
              body: LocalBookMarkTile(
                mark: fakeHighlight(1, colour: colour),
                onOpen: () {},
              ),
            ),
          ),
        );
        final theme = Theme.of(tester.element(find.byType(LocalBookMarkTile)));
        final fill = tester
            .widget<Material>(
              find.descendant(
                of: find.byType(LocalBookMarkTile),
                matching: find.byType(Material),
              ),
            )
            .color!;
        final text = theme.colorScheme.onSurface;
        final lighter = fill.computeLuminance() > text.computeLuminance()
            ? fill
            : text;
        final darker = identical(lighter, fill) ? text : fill;
        final ratio =
            (lighter.computeLuminance() + 0.05) /
            (darker.computeLuminance() + 0.05);
        expect(ratio, greaterThan(4.5), reason: '$colour on $brightness');
        // It is the colour the reader paints it in.
        expect(fill, isNot(theme.colorScheme.surface));
      }
    });
  }

  group('two thousand marks', () {
    testWidgets('build only those near the screen', (tester) async {
      final h = harness(tester, [
        for (var i = 0; i < 2000; i++) fakeHighlight(i),
      ]);
      await h.open();
      final built = find.byType(LocalBookMarkTile).evaluate().length;
      expect(built, greaterThan(3));
      expect(built, lessThan(40));
      expect(h.key('local-book-mark-0'), findsOneWidget);
      expect(h.key('local-book-mark-1999'), findsNothing);
      expect(
        find.text('${AppStrings.gatherHighlightsHeading} \u00b7 2000'),
        findsOneWidget,
      );
    });

    testWidgets('build those that come near as the page scrolls', (
      tester,
    ) async {
      final h = harness(tester, [
        for (var i = 0; i < 2000; i++) fakeHighlight(i),
      ]);
      await h.open();
      for (var i = 0; i < 100; i++) {
        if (h.key('local-book-mark-1999').evaluate().isNotEmpty) break;
        await tester.drag(
          find.byKey(const Key('local-book-page')),
          const Offset(0, -5000),
        );
        await tester.pump();
      }
      expect(h.key('local-book-mark-1999'), findsOneWidget);
      expect(h.key('local-book-mark-0'), findsNothing);
      expect(find.byType(LocalBookMarkTile).evaluate().length, lessThan(40));
    });
  });
}

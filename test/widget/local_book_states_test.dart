// A library book's page while it loads, when it fails, when the book is gone,
// its Back, and its shape at the extremes (#1524).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/ui/shelf/book/local_book_page.dart';
import 'package:niman/src/ui/strings.dart';

import '../fakes/fake_local_book_source.dart';
import '../fakes/local_book_harness.dart';

const _phone = Size(400, 850);
const _small = Size(320, 640);

void main() {
  group('while the first read is not over', () {
    testWidgets('the book is known, and nothing can be done yet', (
      tester,
    ) async {
      final source = FakeLocalBookSource(book: fakeLocalBook())
        ..holdReads = true;
      final h = LocalBookHarness(tester, source: source);
      await h.open();
      expect(find.text('Dune'), findsWidgets);
      expect(h.key('local-book-authors'), findsOneWidget);
      expect(h.key('book-cover'), findsOneWidget);
      expect(
        tester.widget<IconButton>(h.key('local-book-star-1')).onPressed,
        isNull,
      );
      expect(
        tester.widget<TextField>(h.key('local-book-review')).enabled,
        isFalse,
      );
      expect(
        tester.widget<FilledButton>(h.key('local-book-open')).onPressed,
        isNull,
      );
      expect(
        tester.widget<OutlinedButton>(h.key('local-book-mark-read')).onPressed,
        isNull,
      );
      expect(find.text(AppStrings.shelfLoadFailed), findsNothing);
    });

    for (final size in [const Size(1060, 800), _phone]) {
      testWidgets('nothing moves when the answer comes, $size', (tester) async {
        final source = FakeLocalBookSource(
          book: fakeLocalBook(
            progress: 0.4,
            rating: 3,
            review: 'Fine',
            companion: 'N.md',
          ),
        )..holdReads = true;
        final h = LocalBookHarness(tester, source: source);
        await h.open(size: size);
        Map<String, Rect> places() => {
          for (final key in [
            'local-book-star-1',
            'local-book-star-5',
            'local-book-mark-read',
            'local-book-open',
            'local-book-review',
          ])
            key: tester.getRect(h.key(key)),
        };
        final before = places();
        source.pendingReads.single.complete(source.book);
        await tester.pump();
        await tester.pump();
        // The label may grow into Continue reading: the button's place is
        // already as large as the longest.
        expect(places(), before);
        expect(
          tester.widget<FilledButton>(h.key('local-book-open')).onPressed,
          isNotNull,
        );
      });
    }
  });

  group('when the first read fails', () {
    testWidgets('says so, with a retry that reads again', (tester) async {
      final source = FakeLocalBookSource(book: fakeLocalBook())
        ..readFails = StateError('no');
      final h = LocalBookHarness(tester, source: source);
      await h.open();
      expect(find.text(AppStrings.shelfLoadFailed), findsOneWidget);
      expect(find.text(AppStrings.actionRetry), findsOneWidget);
      expect(find.text('Dune'), findsWidgets);
      source.readFails = null;
      await tester.tap(h.key('local-book-retry'));
      await tester.pump();
      await tester.pump();
      expect(find.text(AppStrings.shelfLoadFailed), findsNothing);
      expect(find.text(AppStrings.shelfUnread), findsOneWidget);
      expect(source.reads, 2);
    });
  });

  group('when the book is gone', () {
    testWidgets('the page closes itself, once', (tester) async {
      final h = LocalBookHarness(tester);
      await h.open();
      expect(h.closed, 0);
      h.source.book = null;
      h.changed.notifyListeners();
      await tester.pump();
      await tester.pump();
      expect(h.closed, 1);
      h.changed.notifyListeners();
      await tester.pump();
      expect(h.closed, 1);
    });

    testWidgets('a book that was never there closes it too', (tester) async {
      final h = LocalBookHarness(tester, source: FakeLocalBookSource());
      await h.open();
      expect(h.closed, 1);
    });
  });

  group('Back', () {
    testWidgets("on a pushed page is the route's own", (tester) async {
      final h = LocalBookHarness(tester);
      tester.view.physicalSize = _phone;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      addTearDown(h.changed.dispose);
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => LocalBookPage(
                      source: h.source,
                      book: fakeShelfBook(),
                      changed: h.changed,
                      catalogName: (_) => null,
                      onOpen: () {},
                      onReadAgain: () {},
                      onOpenNote: (_) {},
                      onOpenPlace: (_) {},
                      onClose: () => h.log.add('close'),
                      pushed: true,
                    ),
                  ),
                ),
                child: const Text('go'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('go'));
      await tester.pumpAndSettle();
      expect(find.byType(LocalBookPage), findsOneWidget);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.byType(LocalBookPage), findsNothing);
    });

    testWidgets('in the column the system Back closes the page', (
      tester,
    ) async {
      final h = LocalBookHarness(tester);
      await h.open();
      await tester.binding.handlePopRoute();
      await tester.pump();
      expect(h.log, ['close']);
    });

    testWidgets('in the column the shell asks the page first', (tester) async {
      final h = LocalBookHarness(tester);
      await h.open(withBack: true);
      expect(h.back.take(), isTrue);
      expect(h.log, ['close']);
    });

    testWidgets('the Back of a tab that is not shown is not taken', (
      tester,
    ) async {
      final h = LocalBookHarness(tester);
      await h.open(withBack: true, tickers: false);
      expect(h.back.take(), isFalse);
      await tester.binding.handlePopRoute();
      expect(h.log, isEmpty);
    });

    testWidgets('a pushed page takes none of the shell', (tester) async {
      final h = LocalBookHarness(tester);
      await h.open(size: _phone, pushed: true, withBack: true);
      // A pushed page has its route; the column's taker is left alone.
      expect(h.back.take(), isFalse);
    });

    testWidgets('the page gives its taker up when it goes', (tester) async {
      final h = LocalBookHarness(tester);
      await h.open(withBack: true);
      expect(h.back.taker, isNotNull);
      await tester.pumpWidget(const SizedBox.shrink());
      expect(h.back.taker, isNull);
    });

    testWidgets("and leaves another one's alone", (tester) async {
      final h = LocalBookHarness(tester);
      await h.open(withBack: true);
      bool other() => true;
      h.back.taker = other;
      await tester.pumpWidget(const SizedBox.shrink());
      expect(h.back.taker, other);
    });
  });

  group('at the extremes', () {
    for (final scale in [1.0, 2.0]) {
      for (final size in [_small, _phone, const Size(1060, 800)]) {
        testWidgets('has no overflow at $size and text x$scale', (
          tester,
        ) async {
          final h = LocalBookHarness(
            tester,
            catalogs: {'c1': 'A catalog with quite a long name indeed'},
            source: FakeLocalBookSource(
              book: fakeLocalBook(
                title: 'A very long title that goes on and on, and then some',
                authors: const ['Frank Herbert', 'Brian Herbert'],
                series: 'The Dune Chronicles of Arrakis',
                seriesIndex: '12',
                catalogId: 'c1',
                progress: 0.42,
                rating: 4,
                review:
                    'A review that is long enough to take a few lines '
                    'on a screen this narrow, and then more of them.',
                marks: [
                  fakeHighlight(
                    0,
                    quote: 'A long highlighted passage ' * 10,
                    label: 'Dune, chapter with a long name, p. 34',
                  ),
                  fakeAnnotation(
                    1,
                    quote: 'Quoted ' * 20,
                    comment: 'A comment ' * 30,
                  ),
                ],
              ),
            ),
          );
          await h.open(size: size, textScale: scale);
          expect(tester.takeException(), isNull);
          final scrollable = tester.state<ScrollableState>(
            find.byType(Scrollable).first,
          );
          scrollable.position.jumpTo(scrollable.position.maxScrollExtent);
          await tester.pump();
          expect(tester.takeException(), isNull);
        });
      }
    }

    testWidgets('puts the cover above the title where large text has no room', (
      tester,
    ) async {
      final h = LocalBookHarness(tester);
      await h.open(size: _small, textScale: 2);
      expect(
        tester.getTopLeft(h.key('local-book-title')).dy,
        greaterThanOrEqualTo(tester.getBottomLeft(h.key('book-cover')).dy),
      );
    });

    testWidgets('keeps the cover beside the title when there is room', (
      tester,
    ) async {
      final h = LocalBookHarness(tester);
      await h.open(size: _phone);
      expect(
        tester.getTopLeft(h.key('local-book-title')).dx,
        greaterThan(tester.getTopRight(h.key('book-cover')).dx),
      );
    });

    testWidgets('has no overflow at 320 with the feature off', (tester) async {
      final h = LocalBookHarness(
        tester,
        source: FakeLocalBookSource(annotates: false, book: fakeLocalBook()),
      );
      await h.open(size: _small, textScale: 2);
      expect(tester.takeException(), isNull);
    });

    testWidgets('has no overflow while loading and when failed', (
      tester,
    ) async {
      final h = LocalBookHarness(
        tester,
        source: FakeLocalBookSource(book: fakeLocalBook())
          ..readFails = StateError('no'),
      );
      await h.open(size: _small, textScale: 2);
      expect(tester.takeException(), isNull);
    });

    testWidgets('is fine on the dark theme', (tester) async {
      final h = LocalBookHarness(
        tester,
        source: FakeLocalBookSource(
          book: fakeLocalBook(marks: [fakeHighlight(0), fakeAnnotation(1)]),
        ),
      );
      await h.open(size: _phone, brightness: Brightness.dark);
      expect(tester.takeException(), isNull);
    });
  });

  group('right to left', () {
    testWidgets('the cover is at the start, on the right, when wide', (
      tester,
    ) async {
      final h = LocalBookHarness(tester);
      await h.open(direction: TextDirection.rtl);
      expect(tester.takeException(), isNull);
      expect(tester.getTopRight(h.key('book-cover')).dx, 1060 - 16);
      expect(
        tester.getTopRight(h.key('local-book-title')).dx,
        lessThan(tester.getTopLeft(h.key('book-cover')).dx),
      );
    });

    testWidgets('the stars and the buttons mirror when narrow', (tester) async {
      final h = LocalBookHarness(tester);
      await h.open(size: _phone, direction: TextDirection.rtl);
      expect(tester.takeException(), isNull);
      expect(
        tester.getTopLeft(h.key('local-book-star-1')).dx,
        greaterThan(tester.getTopLeft(h.key('local-book-star-5')).dx),
      );
      expect(
        tester.getTopLeft(h.key('local-book-mark-read')).dx,
        greaterThan(tester.getTopLeft(h.key('local-book-open')).dx),
      );
    });

    testWidgets('is fine at 320 with large text', (tester) async {
      final h = LocalBookHarness(
        tester,
        source: FakeLocalBookSource(
          book: fakeLocalBook(marks: [fakeHighlight(0)], progress: 0.5),
        ),
      );
      await h.open(size: _small, textScale: 2, direction: TextDirection.rtl);
      expect(tester.takeException(), isNull);
    });
  });
}

// A library book's page (#1524): what it shows wide and narrow, the state, the
// buttons, the stars and the review, and the library with the feature off.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/epub/rewrite/epub_rewrite_result.dart';
import 'package:niman/src/ui/shelf/book/local_book_marks.dart';
import 'package:niman/src/ui/strings.dart';

import '../fakes/fake_local_book_source.dart';
import '../fakes/local_book_harness.dart';

const _phone = Size(400, 850);

void main() {
  Finder text(String value) => find.text(value);

  group('wide', () {
    testWidgets('the cover is 200 wide at the start, the rest beside it', (
      tester,
    ) async {
      final h = LocalBookHarness(tester);
      await h.open();
      final cover = tester.getRect(h.key('book-cover'));
      expect(cover.width, closeTo(200, 0.5));
      expect(cover.left, 16);
      expect(tester.getTopLeft(h.key('local-book-title')).dx, 240);
      expect(h.key('local-book-title'), findsOneWidget);
      expect(text('Dune'), findsWidgets);
      expect(
        find.descendant(
          of: h.key('local-book-authors'),
          matching: text('Frank Herbert'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('says the format, the series, the path and the origin', (
      tester,
    ) async {
      final h = LocalBookHarness(
        tester,
        source: FakeLocalBookSource(
          book: fakeLocalBook(
            catalogId: 'c1',
            series: 'Dune Chronicles',
            seriesIndex: '1',
          ),
        ),
        catalogs: {'c1': 'Home catalog'},
      );
      await h.open();
      expect(
        tester.widget<Text>(h.key('local-book-facts')).data,
        'EPUB \u00b7 Dune Chronicles #1 \u00b7 Books/Dune.epub \u00b7 '
        '${AppStrings.catalogFromCatalog('Home catalog')}',
      );
    });

    testWidgets('has Open first in the row of buttons', (tester) async {
      final h = LocalBookHarness(tester);
      await h.open();
      final open = tester.getTopLeft(h.key('local-book-open'));
      final mark = tester.getTopLeft(h.key('local-book-mark-read'));
      expect(open.dy, mark.dy);
      expect(open.dx, lessThan(mark.dx));
      expect(h.key('local-book-read-again'), findsNothing);
      await tester.tap(h.key('local-book-open'));
      expect(h.log, ['open']);
    });

    testWidgets('names the stars and says what a second tap does', (
      tester,
    ) async {
      final h = LocalBookHarness(tester);
      await h.open();
      expect(text(AppStrings.shelfYourRating), findsOneWidget);
      expect(text(AppStrings.shelfRatingHint), findsOneWidget);
    });

    testWidgets('has the review and where it is kept', (tester) async {
      final h = LocalBookHarness(
        tester,
        source: FakeLocalBookSource(book: fakeLocalBook(review: 'Superb')),
      );
      await h.open();
      expect(text(AppStrings.shelfReview), findsOneWidget);
      expect(
        tester.widget<TextField>(h.key('local-book-review')).controller!.text,
        'Superb',
      );
      expect(text(AppStrings.shelfReviewWhere), findsOneWidget);
    });

    testWidgets('has its own breadcrumb, whose Back closes it', (tester) async {
      final h = LocalBookHarness(tester);
      await h.open();
      expect(h.key('catalog-crumb-0'), findsOneWidget);
      expect(
        find.descendant(
          of: h.key('catalog-crumb-0'),
          matching: text(AppStrings.shelfInLibrary),
        ),
        findsOneWidget,
      );
      expect(tester.widget<Text>(h.key('catalog-crumb-1')).data, 'Dune');
      await tester.tap(h.key('catalog-back'));
      expect(h.log, ['close']);
      await tester.tap(h.key('catalog-crumb-0'));
      expect(h.closed, 2);
    });
  });

  group('narrow', () {
    testWidgets('has a small cover beside the title', (tester) async {
      final h = LocalBookHarness(tester);
      await h.open(size: _phone);
      final cover = tester.getRect(h.key('book-cover'));
      expect(cover.width, lessThan(120));
      expect(
        tester.getTopLeft(h.key('local-book-title')).dx,
        greaterThan(cover.right),
      );
    });

    testWidgets('spreads the stars across the width', (tester) async {
      final h = LocalBookHarness(tester);
      await h.open(size: _phone);
      expect(tester.getTopLeft(h.key('local-book-star-1')).dx, 16);
      expect(tester.getTopRight(h.key('local-book-star-5')).dx, 384);
      expect(tester.getSize(h.key('local-book-star-3')).width, 48);
    });

    testWidgets('has the two buttons side by side, as wide as each other', (
      tester,
    ) async {
      final h = LocalBookHarness(tester);
      await h.open(size: _phone);
      final mark = tester.getRect(h.key('local-book-mark-read'));
      final open = tester.getRect(h.key('local-book-open'));
      expect(mark.top, open.top);
      expect(mark.height, open.height);
      expect(mark.right, lessThan(open.left));
      expect(mark.width, closeTo(open.width, 0.5));
    });

    testWidgets('has a description after the review, folded when it is long', (
      tester,
    ) async {
      final source = FakeLocalBookSource(book: fakeLocalBook())
        ..description = 'A desert planet, and what grows on it. ' * 20;
      final h = LocalBookHarness(tester, source: source);
      await h.open(size: _phone);
      final text = h.key('local-book-description');
      final fold = h.key('local-book-description-fold');
      expect(text, findsOneWidget);
      expect(
        tester.getTopLeft(text).dy,
        greaterThan(tester.getBottomLeft(h.key('local-book-review')).dy),
      );
      final folded = tester.getSize(text).height;
      await tester.ensureVisible(fold);
      await tester.pumpAndSettle();
      await tester.tap(fold);
      await tester.pumpAndSettle();
      expect(tester.getSize(text).height, greaterThan(folded * 2));
      expect(find.text(AppStrings.shelfDescriptionLess), findsOneWidget);
      await tester.ensureVisible(fold);
      await tester.pumpAndSettle();
      await tester.tap(fold);
      await tester.pumpAndSettle();
      expect(tester.getSize(text).height, folded);
      // Asked of the file once, whatever the page is built again for.
      expect(source.described, 1);
    });

    testWidgets('has a short description whole, and none without one', (
      tester,
    ) async {
      final source = FakeLocalBookSource(book: fakeLocalBook())
        ..description = 'A desert planet.';
      final h = LocalBookHarness(tester, source: source);
      await h.open(size: _phone);
      expect(find.text('A desert planet.'), findsOneWidget);
      expect(h.key('local-book-description-fold'), findsNothing);
    });

    testWidgets('leaves the path out of the facts', (tester) async {
      final h = LocalBookHarness(tester);
      await h.open(size: _phone);
      expect(tester.widget<Text>(h.key('local-book-facts')).data, 'EPUB');
    });

    testWidgets('has the rest in a menu of the breadcrumb row', (tester) async {
      final h = LocalBookHarness(
        tester,
        source: FakeLocalBookSource(book: fakeLocalBook(progress: 0.3)),
      );
      await h.open(size: _phone);
      expect(h.key('local-book-read-again'), findsNothing);
      await tester.tap(h.key('local-book-menu'));
      await tester.pumpAndSettle();
      expect(text(AppStrings.shelfReadAgain), findsOneWidget);
      await tester.tap(text(AppStrings.annotationOpenNote).last);
      await tester.pumpAndSettle();
      expect(h.log, ['note:Annotations/Dune - Annotation.md']);
      await tester.tap(h.key('local-book-menu'));
      await tester.pumpAndSettle();
      await tester.tap(text(AppStrings.shelfReadAgain));
      expect(h.log.last, 'again');
    });

    testWidgets('has Read in incognito in the menu, a button when wide', (
      tester,
    ) async {
      final h = LocalBookHarness(tester, incognito: true);
      await h.open(size: _phone);
      await tester.tap(h.key('local-book-menu'));
      await tester.pumpAndSettle();
      await tester.tap(h.key('local-book-menu-incognito'));
      await tester.pumpAndSettle();
      expect(h.log, ['incognito']);
      await tester.pumpWidget(const SizedBox());

      final wide = LocalBookHarness(tester, incognito: true);
      await wide.open();
      await tester.tap(wide.key('local-book-incognito'));
      expect(wide.log, ['incognito']);
    });

    testWidgets('has no menu when there is nothing for it', (tester) async {
      final h = LocalBookHarness(
        tester,
        source: FakeLocalBookSource(book: fakeLocalBook(companion: null)),
      );
      await h.open(size: _phone);
      expect(h.key('local-book-menu'), findsNothing);
    });

    testWidgets('pushed, has an app bar with the menu and Back', (
      tester,
    ) async {
      final h = LocalBookHarness(
        tester,
        source: FakeLocalBookSource(
          book: fakeLocalBook(finished: DateTime(2026)),
        ),
      );
      await h.open(size: _phone, pushed: true);
      expect(find.byType(AppBar), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(AppBar),
          matching: text(AppStrings.shelfInLibrary),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byType(AppBar),
          matching: h.key('local-book-menu'),
        ),
        findsOneWidget,
      );
      expect(h.key('catalog-back'), findsNothing);
    });
  });

  group('what an EPUB takes', () {
    const unsaved = EpubNotRewritten(EpubRewriteProblem.unsavedChanges);
    const wide = ['local-book-edit-details', 'local-book-set-cover'];
    const narrow = ['local-book-menu-edit', 'local-book-menu-cover'];

    testWidgets('is asked for with a button each on a wide page', (
      tester,
    ) async {
      final h = LocalBookHarness(tester, rewrites: true);
      await h.open();
      for (final button in wide) {
        await tester.tap(h.key(button));
      }
      expect(h.log, ['edit:Books/Dune.epub', 'cover:Books/Dune.epub']);
    });

    testWidgets('is greyed with why it takes nothing now, and follows its '
        'draft', (tester) async {
      final source = FakeLocalBookSource(
        book: fakeLocalBook(rewriteBar: unsaved),
      );
      final h = LocalBookHarness(tester, source: source, rewrites: true);
      await h.open();
      for (final button in wide) {
        expect(tester.widget<TextButton>(h.key(button)).enabled, isFalse);
      }
      expect(find.byTooltip(AppStrings.epubRewriteUnsaved), findsNWidgets(2));
      // The changes were saved, or thrown away.
      source
        ..book = fakeLocalBook()
        ..changes.add(null);
      await tester.pumpAndSettle();
      for (final button in wide) {
        expect(tester.widget<TextButton>(h.key(button)).enabled, isTrue);
      }
      expect(find.byTooltip(AppStrings.epubRewriteUnsaved), findsNothing);
    });

    testWidgets('is greyed with why in the menu of a narrow page', (
      tester,
    ) async {
      final h = LocalBookHarness(
        tester,
        source: FakeLocalBookSource(book: fakeLocalBook(rewriteBar: unsaved)),
        rewrites: true,
      );
      await h.open(size: _phone);
      await tester.tap(h.key('local-book-menu'));
      await tester.pumpAndSettle();
      for (final entry in narrow) {
        await tester.tap(h.key(entry));
        await tester.pumpAndSettle();
      }
      expect(h.log, isEmpty);
      expect(text(AppStrings.epubRewriteUnsaved), findsNWidgets(2));
    });
  });

  group('the facts', () {
    testWidgets(
      'say the year, the publisher and the language in its own name',
      (tester) async {
        final h = LocalBookHarness(
          tester,
          source: FakeLocalBookSource(
            book: fakeLocalBook(
              year: 1965,
              publisher: 'Chilton',
              language: 'fr-CA',
            ),
          ),
        );
        await h.open(size: _phone);
        expect(
          tester.widget<Text>(h.key('local-book-facts')).data,
          'EPUB \u00b7 1965 \u00b7 Chilton \u00b7 Fran\u00e7ais',
        );
      },
    );

    testWidgets('leave out a language that has no name here', (tester) async {
      final h = LocalBookHarness(
        tester,
        source: FakeLocalBookSource(book: fakeLocalBook(language: 'qaa')),
      );
      await h.open(size: _phone);
      expect(tester.widget<Text>(h.key('local-book-facts')).data, 'EPUB');
    });

    testWidgets('leave out the origin of a book added by hand', (tester) async {
      final h = LocalBookHarness(tester, catalogs: {'c1': 'Home'});
      await h.open();
      expect(
        tester.widget<Text>(h.key('local-book-facts')).data,
        'EPUB \u00b7 Books/Dune.epub',
      );
    });

    testWidgets('leave out the origin of a catalog no longer known', (
      tester,
    ) async {
      final h = LocalBookHarness(
        tester,
        source: FakeLocalBookSource(book: fakeLocalBook(catalogId: 'gone')),
        catalogs: {'c1': 'Home'},
      );
      await h.open();
      expect(
        tester.widget<Text>(h.key('local-book-facts')).data,
        'EPUB \u00b7 Books/Dune.epub',
      );
    });

    testWidgets('give a series with no number as it is', (tester) async {
      final h = LocalBookHarness(
        tester,
        source: FakeLocalBookSource(book: fakeLocalBook(series: 'Arrakis')),
      );
      await h.open();
      expect(
        tester.widget<Text>(h.key('local-book-facts')).data,
        'EPUB \u00b7 Arrakis \u00b7 Books/Dune.epub',
      );
    });

    testWidgets('make the author a link only when asked to', (tester) async {
      final h = LocalBookHarness(tester);
      await h.open();
      await tester.tap(
        find.descendant(
          of: h.key('local-book-authors'),
          matching: text('Frank Herbert'),
        ),
      );
      expect(h.log, ['author:Frank Herbert']);
    });

    testWidgets('leave the author plain without a handler', (tester) async {
      final h = LocalBookHarness(tester, onAuthor: false);
      await h.open();
      expect(
        find.ancestor(
          of: text('Frank Herbert'),
          matching: find.byType(TextButton),
        ),
        findsNothing,
      );
    });

    testWidgets('show the file name for a book with no title', (tester) async {
      final h = LocalBookHarness(
        tester,
        source: FakeLocalBookSource(
          book: fakeLocalBook(title: null, authors: const []),
        ),
      );
      await h.open();
      expect(text('Dune'), findsWidgets);
    });
  });

  group('the state', () {
    testWidgets('read says the day, with a check', (tester) async {
      final h = LocalBookHarness(
        tester,
        source: FakeLocalBookSource(
          book: fakeLocalBook(finished: DateTime(2026, 12, 2), progress: 1),
        ),
      );
      await h.open();
      final day = MaterialLocalizations.of(
        tester.element(h.key('local-book-state')),
      ).formatShortDate(DateTime(2026, 12, 2));
      expect(day, contains('2026'));
      expect(text(AppStrings.shelfReadOn(day)), findsOneWidget);
      expect(
        find.descendant(
          of: h.key('local-book-state'),
          matching: find.byIcon(Icons.check),
        ),
        findsOneWidget,
      );
      expect(text(AppStrings.shelfMarkUnread), findsOneWidget);
      expect(text(AppStrings.actionOpen), findsOneWidget);
      expect(h.key('local-book-read-again'), findsOneWidget);
    });

    testWidgets('reading says how far, and Open says Continue reading', (
      tester,
    ) async {
      final h = LocalBookHarness(
        tester,
        source: FakeLocalBookSource(book: fakeLocalBook(progress: 0.42)),
      );
      await h.open();
      expect(text('${AppStrings.shelfReading} \u00b7 42%'), findsOneWidget);
      expect(text(AppStrings.homeTileContinueReading), findsOneWidget);
      expect(text(AppStrings.shelfMarkRead), findsOneWidget);
      expect(h.key('local-book-read-again'), findsOneWidget);
      await tester.tap(h.key('local-book-read-again'));
      expect(h.log, ['again']);
    });

    testWidgets('unread says so, has no Read again, and Open says Open', (
      tester,
    ) async {
      final h = LocalBookHarness(tester);
      await h.open();
      expect(text(AppStrings.shelfUnread), findsOneWidget);
      expect(text(AppStrings.actionOpen), findsOneWidget);
      expect(h.key('local-book-read-again'), findsNothing);
    });

    testWidgets('Mark as read shows at once, is written, and keeps its place', (
      tester,
    ) async {
      final h = LocalBookHarness(tester);
      await h.open();
      final before = tester.getRect(h.key('local-book-mark-read'));
      final openBefore = tester.getRect(h.key('local-book-open'));
      h.source.holdWrites = true;
      await tester.tap(h.key('local-book-mark-read'));
      await tester.pump();
      expect(text(AppStrings.shelfMarkUnread), findsOneWidget);
      expect(h.source.calls.last, 'markRead:true');
      expect(tester.getRect(h.key('local-book-mark-read')), before);
      expect(tester.getRect(h.key('local-book-open')), openBefore);
      h.source.pendingWrites.single.done.complete();
      await tester.pump();
      await tester.pump();
      expect(text(AppStrings.shelfReadOn('Dec 15, 2026')), findsOneWidget);
      expect(text(AppStrings.shelfMarkUnread), findsOneWidget);
      expect(tester.getRect(h.key('local-book-mark-read')), before);
    });

    testWidgets('Mark as unread is written', (tester) async {
      final h = LocalBookHarness(
        tester,
        source: FakeLocalBookSource(
          book: fakeLocalBook(finished: DateTime(2026, 12, 2)),
        ),
      );
      await h.open();
      await tester.tap(h.key('local-book-mark-read'));
      await tester.pump();
      await tester.pump();
      expect(h.source.calls, contains('markRead:false'));
      expect(text(AppStrings.shelfUnread), findsOneWidget);
    });

    testWidgets('a failed write puts the state back and says so', (
      tester,
    ) async {
      final h = LocalBookHarness(
        tester,
        source: FakeLocalBookSource(
          book: fakeLocalBook(finished: DateTime(2026, 12, 2)),
        ),
      );
      await h.open();
      h.source.writeFails = StateError('disk');
      await tester.tap(h.key('local-book-mark-read'));
      await tester.pump();
      await tester.pump();
      expect(text(AppStrings.shelfMarkUnread), findsOneWidget);
      expect(text(AppStrings.shelfVerdictFailed), findsOneWidget);
    });

    testWidgets('follows a change of the library', (tester) async {
      final h = LocalBookHarness(tester);
      await h.open();
      expect(text(AppStrings.shelfUnread), findsOneWidget);
      h.source.book = fakeLocalBook(progress: 0.5);
      h.changed.notifyListeners();
      await tester.pump();
      await tester.pump();
      expect(text('${AppStrings.shelfReading} \u00b7 50%'), findsOneWidget);
    });
  });

  group('the stars', () {
    testWidgets('show the rating, and a tap on another gives it', (
      tester,
    ) async {
      final h = LocalBookHarness(
        tester,
        source: FakeLocalBookSource(book: fakeLocalBook(rating: 2)),
      );
      await h.open();
      h.source.holdWrites = true;
      await tester.tap(h.key('local-book-star-4'));
      await tester.pump();
      expect(h.source.calls.last, 'rate:4');
      final icon = tester.widget<IconButton>(h.key('local-book-star-4')).icon;
      expect((icon as Icon).icon, Icons.star);
    });

    testWidgets('a tap on the chosen one clears it', (tester) async {
      final h = LocalBookHarness(
        tester,
        source: FakeLocalBookSource(book: fakeLocalBook(rating: 3)),
      );
      await h.open();
      await tester.tap(h.key('local-book-star-3'));
      await tester.pump();
      expect(h.source.calls, contains('rate:null'));
    });

    testWidgets('a failed write puts them back and says so', (tester) async {
      final h = LocalBookHarness(
        tester,
        source: FakeLocalBookSource(book: fakeLocalBook(rating: 3)),
      );
      await h.open();
      h.source.writeFails = StateError('disk');
      await tester.tap(h.key('local-book-star-5'));
      await tester.pump();
      await tester.pump();
      final icon = tester.widget<IconButton>(h.key('local-book-star-5')).icon;
      expect((icon as Icon).icon, Icons.star_border);
      expect(text(AppStrings.shelfVerdictFailed), findsOneWidget);
    });
  });

  group('the review', () {
    testWidgets('is written after the wait, to the note', (tester) async {
      final h = LocalBookHarness(tester);
      await h.open();
      await tester.enterText(h.key('local-book-review'), 'Superb');
      h.timers.fireNext();
      await tester.pump();
      expect(h.source.reviews, ['Superb']);
    });

    testWidgets('is written when the page goes away', (tester) async {
      final h = LocalBookHarness(tester);
      await h.open();
      await tester.enterText(h.key('local-book-review'), 'Superb');
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
      expect(h.source.reviews, ['Superb']);
    });

    testWidgets('keeps what is typed when the page changes shape', (
      tester,
    ) async {
      final h = LocalBookHarness(tester);
      await h.open();
      await tester.enterText(h.key('local-book-review'), 'Half a thou');
      tester.view.physicalSize = _phone;
      await tester.pump();
      expect(
        tester.widget<TextField>(h.key('local-book-review')).controller!.text,
        'Half a thou',
      );
      expect(h.source.reviews, isEmpty);
    });

    testWidgets('shows a review written elsewhere', (tester) async {
      final h = LocalBookHarness(tester);
      await h.open();
      h.source.book = fakeLocalBook(review: 'From the note');
      h.changed.notifyListeners();
      await tester.pump();
      await tester.pump();
      expect(find.text('From the note'), findsOneWidget);
    });

    testWidgets('has Open note when the book has a companion', (tester) async {
      final h = LocalBookHarness(tester);
      await h.open();
      await tester.tap(h.key('local-book-open-note'));
      expect(h.log, ['note:Annotations/Dune - Annotation.md']);
    });

    testWidgets('has no Open note when it has none', (tester) async {
      final h = LocalBookHarness(
        tester,
        source: FakeLocalBookSource(book: fakeLocalBook(companion: null)),
      );
      await h.open();
      expect(h.key('local-book-open-note'), findsNothing);
      expect(text(AppStrings.shelfReviewWhere), findsOneWidget);
    });
  });

  group('with the feature off', () {
    testWidgets('has no stars, review, mark button, marks or Open note', (
      tester,
    ) async {
      final h = LocalBookHarness(
        tester,
        source: FakeLocalBookSource(
          annotates: false,
          book: fakeLocalBook(
            rating: 3,
            progress: 0.2,
            review: 'Fine',
            marks: [fakeHighlight(1)],
          ),
        ),
      );
      await h.open();
      expect(h.key('local-book-star-1'), findsNothing);
      expect(h.key('local-book-review'), findsNothing);
      expect(h.key('local-book-mark-read'), findsNothing);
      expect(h.key('local-book-open-note'), findsNothing);
      expect(find.byType(LocalBookMarks), findsOneWidget);
      expect(h.key('local-book-marks-heading'), findsNothing);
      expect(text(AppStrings.shelfYourRating), findsNothing);
      // What is left stays.
      expect(h.key('book-cover'), findsOneWidget);
      expect(h.key('local-book-authors'), findsOneWidget);
      expect(text(AppStrings.homeTileContinueReading), findsOneWidget);
      expect(h.key('local-book-read-again'), findsOneWidget);
      expect(h.source.calls, ['read']);
    });

    testWidgets('has no menu note on a narrow page either', (tester) async {
      final h = LocalBookHarness(
        tester,
        source: FakeLocalBookSource(annotates: false, book: fakeLocalBook()),
      );
      await h.open(size: _phone);
      expect(h.key('local-book-menu'), findsNothing);
      expect(h.key('local-book-star-1'), findsNothing);
      expect(h.key('local-book-open'), findsOneWidget);
    });
  });

  group('Delete', () {
    testWidgets('ends the buttons of a wide page, in the error colour', (
      tester,
    ) async {
      final h = LocalBookHarness(tester)..delete = () async => false;
      await h.open();
      final delete = h.key('local-book-delete');
      final style = tester.widget<TextButton>(delete).style!;
      expect(
        style.foregroundColor!.resolve({}),
        Theme.of(tester.element(delete)).colorScheme.error,
      );
      final at = tester.getCenter(delete);
      final open = tester.getCenter(h.key('local-book-open'));
      final mark = tester.getCenter(h.key('local-book-mark-read'));
      expect(at.dy, open.dy);
      expect(at.dx, greaterThan(mark.dx));
      expect(h.key('local-book-menu'), findsNothing);
    });

    testWidgets('ends the menu of a narrow page, apart from the others', (
      tester,
    ) async {
      final h = LocalBookHarness(
        tester,
        source: FakeLocalBookSource(book: fakeLocalBook(progress: 0.4)),
      )..delete = () async => false;
      await h.open(size: _phone);
      expect(h.key('local-book-delete'), findsNothing);
      await tester.tap(h.key('local-book-menu'));
      await tester.pumpAndSettle();
      final delete = h.key('local-book-menu-delete');
      final divider = tester.getCenter(find.byType(PopupMenuDivider)).dy;
      expect(tester.getCenter(delete).dy, greaterThan(divider));
      expect(
        tester
            .getCenter(
              find.descendant(
                of: find.byType(PopupMenuItem<VoidCallback>),
                matching: text(AppStrings.annotationOpenNote),
              ),
            )
            .dy,
        lessThan(divider),
      );
    });

    testWidgets('alone in the menu has nothing above it', (tester) async {
      final h = LocalBookHarness(
        tester,
        source: FakeLocalBookSource(book: fakeLocalBook(companion: null)),
      )..delete = () async => false;
      await h.open(size: _phone);
      await tester.tap(h.key('local-book-menu'));
      await tester.pumpAndSettle();
      expect(h.key('local-book-menu-delete'), findsOneWidget);
      expect(find.byType(PopupMenuDivider), findsNothing);
    });

    testWidgets('is not there where nothing can be deleted', (tester) async {
      final h = LocalBookHarness(tester);
      await h.open();
      expect(h.key('local-book-delete'), findsNothing);
    });

    testWidgets('leaves the page once the book went, and only then', (
      tester,
    ) async {
      var went = Completer<bool>();
      final h = LocalBookHarness(tester)..delete = () => went.future;
      await h.open();
      await tester.tap(h.key('local-book-delete'));
      await tester.pump();
      went.complete(false);
      await tester.pump();
      expect(h.closed, 0);

      went = Completer<bool>();
      await tester.tap(h.key('local-book-delete'));
      await tester.pump();
      expect(h.closed, 0);
      went.complete(true);
      await tester.pump();
      expect(h.closed, 1);
      // The library hears of it after: the page was left already.
      h.source.book = null;
      h.changed.notifyListeners();
      await tester.pump();
      await tester.pump();
      expect(h.closed, 1);
    });

    testWidgets('is a button to a screen reader and to the keyboard', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      var asked = 0;
      final h = LocalBookHarness(tester)
        ..delete = () async {
          asked++;
          return false;
        };
      await h.open();
      final delete = h.key('local-book-delete');
      expect(
        tester.getSemantics(delete),
        isSemantics(
          label: AppStrings.actionDelete,
          isButton: true,
          isEnabled: true,
          hasTapAction: true,
        ),
      );
      Focus.of(tester.element(text(AppStrings.actionDelete))).requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(asked, 1);
      semantics.dispose();
    });
  });
}

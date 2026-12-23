// The Shelf's library page over its grid (#1523): the header, the Reading
// row while no filter is on, the grid in as many columns as the width holds,
// the next page when the end comes near, and what stands in the grid's place
// when there is nothing to show.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/shelf/grid/shelf_filter.dart';
import 'package:niman/src/shelf/grid/shelf_read_state.dart';
import 'package:niman/src/shelf/grid/shelf_sort.dart';
import 'package:niman/src/ui/shelf/book_cover.dart';
import 'package:niman/src/ui/shelf/grid/shelf_book_sliver.dart';
import 'package:niman/src/ui/shelf/grid/shelf_book_tile.dart';
import 'package:niman/src/ui/shelf/grid/shelf_grid_controller.dart';
import 'package:niman/src/ui/shelf/shelf_library_page.dart';
import 'package:niman/src/ui/strings.dart';

import '../fakes/fake_shelf_grid_source.dart';

void main() {
  late ChangeNotifier changed;
  late FakeShelfGridSource source;
  late ShelfGridController controller;
  late List<String> opened;
  late List<String> pages;

  Future<void> boot(
    WidgetTester tester, {
    int books = 20,
    Size size = const Size(1400, 900),
    double textScale = 1,
    Widget? header,
    List<int> reading = const [],
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    changed = ChangeNotifier();
    addTearDown(changed.dispose);
    opened = [];
    pages = [];
    source = FakeShelfGridSource([
      for (var i = 0; i < books; i++)
        fakeShelfItem(
          i,
          state: reading.contains(i)
              ? ShelfReadState.reading
              : ShelfReadState.unread,
          progress: reading.contains(i) ? 0.3 : null,
        ),
    ]);
    controller = ShelfGridController(
      source: () async => source,
      changed: changed,
    );
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(textScale)),
            child: Scaffold(
              body: ShelfLibraryPage(
                controller: controller,
                onOpen: opened.add,
                onBook: (book) => pages.add(book.path),
                header: header,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
  }

  int across(WidgetTester tester) {
    final first = tester.getTopLeft(find.byType(ShelfBookTile).first).dy;
    return find
        .byType(ShelfBookTile)
        .evaluate()
        .where((e) => tester.getTopLeft(find.byWidget(e.widget)).dy == first)
        .length;
  }

  test('the columns for the widths of the mockups', () {
    expect(ShelfBookSliver.columnsFor(1035), 8);
    expect(ShelfBookSliver.columnsFor(700), 5);
    expect(ShelfBookSliver.columnsFor(358), 3);
    expect(ShelfBookSliver.columnsFor(10), 1);
  });

  group('the grid', () {
    for (final (size, columns) in [
      (const Size(1400, 900), 10),
      (const Size(834, 1194), 6),
      (const Size(360, 800), 3),
    ]) {
      testWidgets('at ${size.width.toInt()} wide has $columns across', (
        tester,
      ) async {
        await boot(tester, size: size);
        expect(across(tester), columns);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('the tiles open their books', (tester) async {
      await boot(tester);
      await tester.tap(find.byType(ShelfBookTile).at(2));
      expect(pages, ['Book 002.epub']);
      expect(opened, isEmpty);
    });

    testWidgets('large text does not overflow, at any width', (tester) async {
      for (final size in [
        const Size(360, 800),
        const Size(834, 1194),
        const Size(1400, 900),
      ]) {
        await boot(tester, size: size, textScale: 2);
        expect(tester.takeException(), isNull);
      }
    });

    testWidgets('scrolling to the end loads the next page', (tester) async {
      await boot(tester, books: 150, size: const Size(400, 800));
      expect(controller.items, hasLength(60));
      for (var i = 0; i < 40 && controller.items.length < 150; i++) {
        await tester.drag(find.byType(CustomScrollView), const Offset(0, -900));
        await tester.pump();
        await tester.pump();
      }
      expect(controller.items, hasLength(150));
      expect(controller.hasMore, isFalse);
    });

    testWidgets('nothing is built that is far from the screen', (tester) async {
      await boot(tester, books: 150, size: const Size(400, 800));
      expect(find.byType(ShelfBookTile).evaluate().length, lessThan(30));
    });

    group('the page keys', () {
      double at(WidgetTester tester) => tester
          .state<ScrollableState>(find.byType(Scrollable).first)
          .position
          .pixels;
      Future<void> press(WidgetTester tester, LogicalKeyboardKey key) async {
        await tester.sendKeyEvent(key);
        // The next books, asked for near the end of those there are.
        await tester.pumpAndSettle();
      }

      testWidgets('scroll it with no click first, and stop at the top', (
        tester,
      ) async {
        await boot(tester, books: 150);
        await press(tester, LogicalKeyboardKey.pageDown);
        final one = at(tester);
        expect(one, greaterThan(0));
        await press(tester, LogicalKeyboardKey.pageDown);
        expect(at(tester), greaterThan(one));
        await press(tester, LogicalKeyboardKey.pageUp);
        expect(at(tester), one);
        await press(tester, LogicalKeyboardKey.pageUp);
        await press(tester, LogicalKeyboardKey.pageUp);
        expect(at(tester), 0);
      });

      testWidgets('scroll it from its search box, which keeps the focus', (
        tester,
      ) async {
        final focus = FocusNode();
        addTearDown(focus.dispose);
        await boot(tester, books: 150, header: TextField(focusNode: focus));
        focus.requestFocus();
        // The box shows its caret first, scrolling the page to it.
        await tester.pumpAndSettle();
        await press(tester, LogicalKeyboardKey.pageDown);
        expect(at(tester), greaterThan(0));
        expect(focus.hasFocus, isTrue);
      });

      testWidgets('are not taken with Ctrl, nor under a dialog', (
        tester,
      ) async {
        await boot(tester, books: 150);
        await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
        await press(tester, LogicalKeyboardKey.pageDown);
        await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
        expect(at(tester), 0);
        unawaited(
          showDialog<void>(
            context: tester.element(find.byType(ShelfLibraryPage)),
            builder: (_) => const Dialog(child: TextField(autofocus: true)),
          ),
        );
        await tester.pumpAndSettle();
        await press(tester, LogicalKeyboardKey.pageDown);
        expect(at(tester), 0);
      });
    });

    testWidgets('a refresh keeps the tiles and the place', (tester) async {
      await boot(tester, books: 100, size: const Size(400, 800));
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -600));
      await tester.pump();
      final key = find.byType(ShelfBookTile).at(3);
      final path = tester.widget<ShelfBookTile>(key).item.book.path;
      final at = tester.getTopLeft(find.byKey(ValueKey(path)));
      final cover = find.descendant(
        of: find.byKey(ValueKey(path)),
        matching: find.byType(BookCover),
      );
      final state = tester.state(cover);
      source.books = [...source.books, fakeShelfItem(500)];
      changed.notifyListeners();
      await tester.pump();
      await tester.pump();
      expect(tester.getTopLeft(find.byKey(ValueKey(path))), at);
      expect(tester.state(cover), same(state));
    });
  });

  group('the page', () {
    testWidgets('the header is above everything and scrolls with it', (
      tester,
    ) async {
      await boot(
        tester,
        books: 100,
        size: const Size(400, 800),
        header: const SizedBox(height: 50, key: Key('header')),
      );
      final top = tester.getTopLeft(find.byKey(const Key('header')));
      expect(top.dy, 0);
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -30));
      await tester.pump();
      expect(
        tester.getTopLeft(find.byKey(const Key('header'))).dy,
        lessThan(0),
      );
    });

    testWidgets('the Reading row is there while no filter is on', (
      tester,
    ) async {
      await boot(tester, reading: [3]);
      expect(find.byKey(const Key('shelf-reading')), findsOneWidget);
      expect(find.text(AppStrings.shelfAll), findsOneWidget);
      controller.filter = const ShelfFilter(text: 'Book 01');
      await tester.pump();
      await tester.pump();
      expect(find.byKey(const Key('shelf-reading')), findsNothing);
      expect(find.text(AppStrings.shelfReading), findsNothing);
      expect(find.text(AppStrings.shelfAll), findsNothing);
      expect(find.text(AppStrings.shelfFound), findsOneWidget);
      controller.filter = ShelfFilter.none;
      await tester.pump();
      await tester.pump();
      expect(find.byKey(const Key('shelf-reading')), findsOneWidget);
    });

    testWidgets('a new filter takes the page back to the top', (tester) async {
      await boot(tester, books: 100, size: const Size(400, 800));
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -900));
      await tester.pump();
      final scroll = tester.state<ScrollableState>(find.byType(Scrollable));
      expect(scroll.position.pixels, greaterThan(0));
      controller.filter = const ShelfFilter(text: 'Book 0');
      await tester.pump();
      await tester.pump();
      expect(scroll.position.pixels, 0);
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -900));
      await tester.pump();
      expect(scroll.position.pixels, greaterThan(0));
      controller.sort = ShelfSort.title;
      await tester.pump();
      await tester.pump();
      expect(scroll.position.pixels, 0);
    });
  });

  group('when there is nothing to show', () {
    testWidgets('the first read under way shows a progress indicator', (
      tester,
    ) async {
      await boot(tester);
      source.hold = true;
      controller.filter = const ShelfFilter(text: 'Book 01');
      await tester.pump();
      // The old books stay until the new ones land.
      expect(find.byType(ShelfBookTile), findsWidgets);
      expect(find.byKey(const Key('shelf-grid-loading')), findsNothing);
    });

    testWidgets('the very first read shows a progress indicator', (
      tester,
    ) async {
      changed = ChangeNotifier();
      addTearDown(changed.dispose);
      source = FakeShelfGridSource([fakeShelfItem(0)], hold: true);
      controller = ShelfGridController(
        source: () async => source,
        changed: changed,
      );
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ShelfLibraryPage(
              controller: controller,
              onOpen: (_) {},
              onBook: (_) {},
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.byKey(const Key('shelf-grid-loading')), findsOneWidget);
      expect(find.text(AppStrings.shelfNoBooks), findsNothing);
      final call = source.calls.single;
      call.completer.complete(source.answerFor(call));
      await tester.pump();
      await tester.pump();
      expect(find.byKey(const Key('shelf-grid-loading')), findsNothing);
      expect(find.byType(ShelfBookTile), findsOneWidget);
    });

    testWidgets('no books at all', (tester) async {
      await boot(tester, books: 0);
      expect(find.text(AppStrings.shelfNoBooks), findsOneWidget);
      expect(find.byType(ShelfBookTile), findsNothing);
      expect(find.text(AppStrings.shelfClearFilters), findsNothing);
    });

    testWidgets('nothing matches the filter, and the button clears it', (
      tester,
    ) async {
      await boot(tester);
      controller.filter = const ShelfFilter(text: 'zzz');
      await tester.pump();
      await tester.pump();
      expect(find.text(AppStrings.shelfNoMatch), findsOneWidget);
      expect(find.text(AppStrings.shelfNoBooks), findsNothing);
      await tester.tap(find.text(AppStrings.shelfClearFilters));
      await tester.pump();
      await tester.pump();
      expect(controller.filter.isNone, isTrue);
      expect(find.byType(ShelfBookTile), findsWidgets);
      expect(find.text(AppStrings.shelfNoMatch), findsNothing);
    });

    testWidgets('a failed read with nothing to show, and Retry', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      changed = ChangeNotifier();
      addTearDown(changed.dispose);
      source = FakeShelfGridSource([fakeShelfItem(0)])
        ..failWith = StateError('x');
      controller = ShelfGridController(
        source: () async => source,
        changed: changed,
      );
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ShelfLibraryPage(
              controller: controller,
              onOpen: (_) {},
              onBook: (_) {},
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump();
      expect(find.text(AppStrings.shelfLoadFailed), findsOneWidget);
      source.failWith = null;
      await tester.tap(find.text(AppStrings.actionRetry));
      await tester.pump();
      await tester.pump();
      expect(find.byType(ShelfBookTile), findsOneWidget);
      expect(find.text(AppStrings.shelfLoadFailed), findsNothing);
    });

    testWidgets('a failed page leaves the books and a row to retry it', (
      tester,
    ) async {
      await boot(tester, books: 150, size: const Size(400, 800));
      source.failWith = StateError('gone');
      for (var i = 0; i < 10 && !controller.hasFailed; i++) {
        await tester.drag(find.byType(CustomScrollView), const Offset(0, -900));
        await tester.pump();
        await tester.pump();
      }
      expect(controller.hasFailed, isTrue);
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -9000));
      await tester.pump();
      expect(find.byType(ShelfBookTile), findsWidgets);
      expect(find.text(AppStrings.shelfLoadFailed), findsOneWidget);
      source.failWith = null;
      await tester.tap(find.text(AppStrings.actionRetry));
      await tester.pump();
      await tester.pump();
      expect(find.text(AppStrings.shelfLoadFailed), findsNothing);
      expect(controller.items.length, greaterThan(60));
    });
  });
}

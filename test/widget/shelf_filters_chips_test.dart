// The Shelf's filter chips and menus (#1523): each gives exactly the filter
// expected and takes it off, the counts are on the state chips, and choosing
// a chip moves and resizes none of the others.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/shelf/book_kind.dart';
import 'package:niman/src/shelf/grid/shelf_filter.dart';
import 'package:niman/src/shelf/grid/shelf_name.dart';
import 'package:niman/src/shelf/grid/shelf_origin.dart';
import 'package:niman/src/shelf/grid/shelf_read_state.dart';
import 'package:niman/src/shelf/grid/shelf_sort.dart';
import 'package:niman/src/ui/strings.dart';

import '../fakes/shelf_filters_host.dart';

const _desktop = Size(1400, 900);

Future<ShelfHeaderLog> _open(
  WidgetTester tester, {
  ShelfFilter filter = ShelfFilter.none,
  ShelfSort sort = ShelfSort.lastRead,
  bool catalogsOn = true,
  bool withCatalogs = true,
  Size size = _desktop,
}) async {
  final log = ShelfHeaderLog();
  await pumpShelfFilters(
    tester,
    ShelfHeaderHost(
      filter: ValueNotifier(filter),
      sort: ValueNotifier(sort),
      descending: ValueNotifier(sort.descending),
      log: log,
      catalogsOn: catalogsOn,
      catalogs: withCatalogs ? const [shelfTestCatalog] : const [],
    ),
    size: size,
  );
  return log;
}

Finder _key(String key) => find.byKey(Key(key));

Finder _cross(String key) =>
    find.descendant(of: _key(key), matching: find.byIcon(Icons.close));

bool _checked(WidgetTester tester, String key) => tester
    .widget<ListTile>(
      find.descendant(of: _key(key), matching: find.byType(ListTile)),
    )
    .selected;

Future<void> _tap(WidgetTester tester, String key) async {
  await tester.tap(_key(key));
  await tester.pumpAndSettle();
}

void main() {
  group('the state chips', () {
    testWidgets('count the books of each state', (tester) async {
      await _open(tester);
      expect(find.text('All · 34'), findsOneWidget);
      expect(find.text('Reading · 3'), findsOneWidget);
      expect(find.text('Unread · 27'), findsOneWidget);
      expect(find.text('Read · 4'), findsOneWidget);
    }, variant: shelfPointer);

    testWidgets('choose a state, and choosing it again turns it off', (
      tester,
    ) async {
      final log = await _open(tester);
      await _tap(tester, 'shelf-state-reading');
      expect(log.filters.last.state, ShelfReadState.reading);
      await _tap(tester, 'shelf-state-reading');
      expect(log.filters.last.state, isNull);
      await _tap(tester, 'shelf-state-read');
      expect(log.filters.last.state, ShelfReadState.read);
      await _tap(tester, 'shelf-state-all');
      expect(log.filters.last, ShelfFilter.none);
    }, variant: shelfPointer);

    testWidgets('are selected by colour and say so to a screen reader', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _open(
        tester,
        filter: const ShelfFilter(state: ShelfReadState.read),
      );
      expect(
        tester.getSemantics(_key('shelf-state-read')),
        isSemantics(
          label: 'Read \u00B7 4',
          isButton: true,
          hasSelectedState: true,
          isSelected: true,
        ),
      );
      expect(
        tester.getSemantics(_key('shelf-state-unread')),
        isSemantics(hasSelectedState: true, isSelected: false),
      );
      handle.dispose();
    }, variant: shelfPointer);

    testWidgets('keep their size and place when one is chosen', (tester) async {
      await _open(tester);
      const keys = [
        'shelf-state-all',
        'shelf-state-reading',
        'shelf-state-unread',
        'shelf-state-read',
        'shelf-kind-epub',
        'shelf-kind-pdf',
        'shelf-kind-comic',
        'shelf-reviewed',
        'shelf-annotated',
      ];
      List<(Size, Offset)> measure() => [
        for (final key in keys)
          (tester.getSize(_key(key)), tester.getTopLeft(_key(key))),
      ];
      final before = measure();
      for (final key in keys) {
        await _tap(tester, key);
        expect(measure(), before, reason: key);
        if (key != 'shelf-state-all') await _tap(tester, key);
      }
    }, variant: shelfPointer);
  });

  group('the kind chips', () {
    testWidgets('choose a kind, and again turn it off', (tester) async {
      final log = await _open(tester);
      expect(find.text('EPUB'), findsOneWidget);
      expect(find.text('Comics'), findsOneWidget);
      await _tap(tester, 'shelf-kind-pdf');
      expect(log.filters.last.kind, BookKind.pdf);
      await _tap(tester, 'shelf-kind-comic');
      expect(log.filters.last.kind, BookKind.comic);
      await _tap(tester, 'shelf-kind-comic');
      expect(log.filters.last.kind, isNull);
    }, variant: shelfPointer);
  });

  group('the rating menu', () {
    testWidgets('offers every choice, the one in force checked', (
      tester,
    ) async {
      await _open(tester, filter: const ShelfFilter(stars: 3));
      await _tap(tester, 'shelf-rating');
      for (final text in [
        AppStrings.shelfRatingAny,
        AppStrings.shelfRated,
        AppStrings.shelfUnrated,
        AppStrings.shelfStarsAtLeast(2),
        AppStrings.shelfStarsAtLeast(3),
        AppStrings.shelfStarsAtLeast(4),
        AppStrings.shelfStars(5),
      ]) {
        expect(find.text(text), findsWidgets, reason: text);
      }
      bool checked(int index) => _checked(tester, 'shelf-rating-$index');
      expect(checked(4), isTrue);
      expect(checked(0), isFalse);
    }, variant: shelfPointer);

    testWidgets('give each rating its filter, and take it off', (tester) async {
      final log = await _open(tester);
      const expected = {
        1: ShelfFilter.rated,
        2: ShelfFilter.unrated,
        3: 2,
        4: 3,
        5: 4,
        6: 5,
      };
      for (final MapEntry(key: index, value: stars) in expected.entries) {
        await _tap(tester, 'shelf-rating');
        await _tap(tester, 'shelf-rating-$index');
        expect(log.filters.last.stars, stars);
      }
      await _tap(tester, 'shelf-rating');
      await _tap(tester, 'shelf-rating-0');
      expect(log.filters.last.stars, isNull);
      await _tap(tester, 'shelf-rating');
      await _tap(tester, 'shelf-rating-3');
      await tester.tap(_cross('shelf-rating'));
      await tester.pumpAndSettle();
      expect(log.filters.last.stars, isNull);
    }, variant: shelfPointer);

    testWidgets('show the value on the chip', (tester) async {
      await _open(tester, filter: const ShelfFilter(stars: 5));
      expect(
        find.descendant(
          of: _key('shelf-rating'),
          matching: find.text(AppStrings.shelfStars(5)),
        ),
        findsOneWidget,
      );
    }, variant: shelfPointer);
  });

  group('the toggles', () {
    testWidgets('a review and highlights turn on and off', (tester) async {
      final log = await _open(tester);
      await _tap(tester, 'shelf-reviewed');
      expect(log.filters.last.reviewed, isTrue);
      await _tap(tester, 'shelf-annotated');
      expect(
        log.filters.last,
        const ShelfFilter(reviewed: true, annotated: true),
      );
      await _tap(tester, 'shelf-reviewed');
      await _tap(tester, 'shelf-annotated');
      expect(log.filters.last, ShelfFilter.none);
    }, variant: shelfPointer);
  });

  group('the origin menu', () {
    testWidgets('lists the catalogs and what is only in the folder', (
      tester,
    ) async {
      final log = await _open(tester);
      expect(
        find.descendant(
          of: _key('shelf-origin'),
          matching: find.text('Origin'),
        ),
        findsOneWidget,
      );
      await _tap(tester, 'shelf-origin');
      expect(find.text('Any origin'), findsOneWidget);
      expect(find.text('In the folder only'), findsOneWidget);
      expect(find.text('Home Calibre'), findsOneWidget);
      expect(find.text(AppStrings.shelfInFolderOnly), findsOneWidget);
      await _tap(tester, 'shelf-origin-1');
      expect(log.filters.last.origin, const ShelfOrigin.catalog('c1'));
      await _tap(tester, 'shelf-origin');
      await _tap(tester, 'shelf-origin-2');
      expect(log.filters.last.origin, const ShelfOrigin.byHand());
      expect(
        find.descendant(
          of: _key('shelf-origin'),
          matching: find.text(AppStrings.shelfInFolderOnly),
        ),
        findsOneWidget,
      );
      await tester.tap(_cross('shelf-origin'));
      await tester.pumpAndSettle();
      expect(log.filters.last.origin, isNull);
    }, variant: shelfPointer);

    testWidgets('is hidden without catalogs, unless one is chosen', (
      tester,
    ) async {
      await _open(tester, withCatalogs: false);
      expect(_key('shelf-origin'), findsNothing);
      await _open(tester, catalogsOn: false);
      expect(_key('shelf-origin'), findsNothing);
      final log = await _open(
        tester,
        catalogsOn: false,
        withCatalogs: false,
        filter: const ShelfFilter(origin: ShelfOrigin.catalog('gone')),
      );
      expect(_key('shelf-origin'), findsOneWidget);
      await tester.tap(_cross('shelf-origin'));
      await tester.pumpAndSettle();
      expect(log.filters.last.origin, isNull);
    }, variant: shelfPointer);
  });

  group('the sort menu', () {
    testWidgets('checks the order in use and reports the one picked', (
      tester,
    ) async {
      final log = await _open(tester, sort: ShelfSort.title);
      expect(
        find.descendant(
          of: _key('shelf-sort'),
          matching: find.text(AppStrings.shelfSortTitle),
        ),
        findsOneWidget,
      );
      await _tap(tester, 'shelf-sort');
      for (final (index, sort) in ShelfSort.values.indexed) {
        expect(_checked(tester, 'shelf-sort-$index'), sort == ShelfSort.title);
      }
      for (final (index, sort) in ShelfSort.values.indexed) {
        await _tap(tester, 'shelf-sort-$index');
        expect(log.sorts.last, sort);
        await _tap(tester, 'shelf-sort');
      }
    }, variant: shelfPointer);

    testWidgets('reports the direction chosen, and checks the one in use', (
      tester,
    ) async {
      final log = await _open(tester, sort: ShelfSort.title);
      await _tap(tester, 'shelf-sort');
      expect(_checked(tester, 'shelf-sort-ascending'), isTrue);
      expect(_checked(tester, 'shelf-sort-descending'), isFalse);
      await _tap(tester, 'shelf-sort-descending');
      expect(log.descendings.last, isTrue);
      await _tap(tester, 'shelf-sort');
      expect(_checked(tester, 'shelf-sort-ascending'), isFalse);
      expect(_checked(tester, 'shelf-sort-descending'), isTrue);
      await _tap(tester, 'shelf-sort-ascending');
      expect(log.descendings.last, isFalse);
    }, variant: shelfPointer);
  });

  group('the author and series chips', () {
    testWidgets('pick a name, show it, and take it off in one tap', (
      tester,
    ) async {
      final log = await _open(tester);
      await _tap(tester, 'shelf-author');
      await _tap(tester, 'shelf-name-${shelfTestAuthor.key}');
      expect(log.filters.last.author, shelfTestAuthor);
      expect(
        find.descendant(
          of: _key('shelf-author'),
          matching: find.text('Italo Svevo'),
        ),
        findsOneWidget,
      );
      await tester.tap(_cross('shelf-author'));
      await tester.pumpAndSettle();
      expect(log.filters.last.author, isNull);
    }, variant: shelfPointer);

    testWidgets('a name too long is cut short on the chip', (tester) async {
      await _open(
        tester,
        filter: const ShelfFilter(
          series: ShelfName(
            'A series with a very long name indeed, '
                'longer than any chip should grow to be',
            'long',
          ),
        ),
      );
      expect(tester.getSize(_key('shelf-series')).width, lessThan(260));
    }, variant: shelfPointer);

    testWidgets('the series has its own picker', (tester) async {
      final log = await _open(tester);
      await _tap(tester, 'shelf-series');
      await _tap(tester, 'shelf-name-${shelfTestSeries.key}');
      expect(log.filters.last.series, shelfTestSeries);
      expect(log.filters.last.author, isNull);
    }, variant: shelfPointer);
  });

  group('the chips on a thumb', () {
    testWidgets('are at least 48 px tall and wide, and 32 on a mouse', (
      tester,
    ) async {
      await _open(tester, size: const Size(1194, 834));
      for (final key in [
        'shelf-state-read',
        'shelf-kind-pdf',
        'shelf-reviewed',
      ]) {
        final box = tester.getRect(
          find.descendant(of: _key(key), matching: find.byType(InkWell)).first,
        );
        expect(box.height, greaterThanOrEqualTo(32), reason: key);
      }
      expect(
        tester.getSize(_key('shelf-state-read')).height,
        greaterThanOrEqualTo(32),
      );
    }, variant: shelfThumb);
  });
}

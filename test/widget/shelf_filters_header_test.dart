// The Shelf's header (#1523): its three layouts, the search that opens over
// the title without moving anything, its debounce, the Back that closes it,
// and the Filters sheet.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/shelf/book_kind.dart';
import 'package:niman/src/shelf/grid/shelf_filter.dart';
import 'package:niman/src/shelf/grid/shelf_read_state.dart';
import 'package:niman/src/shelf/grid/shelf_sort.dart';
import 'package:niman/src/ui/shelf/filters/shelf_compact_row.dart';
import 'package:niman/src/ui/shelf/filters/shelf_header.dart';
import 'package:niman/src/ui/shelf/shelf_back.dart';
import 'package:niman/src/ui/strings.dart';

import '../fakes/shelf_filters_host.dart';

const _phone = Size(360, 740);
const _upright = Size(834, 1112);
const _desktop = Size(1400, 900);
const _landscape = Size(1194, 834);

Finder _key(String key) => find.byKey(Key(key));

final class _Page {
  new(
    this.tester, {
    ShelfFilter filter = ShelfFilter.none,
    this.back,
    this.tickers = true,
    this.onCatalogs = true,
    this.catalogsOn = true,
    this.columnBeside = false,
  }) : filter = ValueNotifier(filter),
       sort = ValueNotifier(ShelfSort.lastRead),
       descending = ValueNotifier(ShelfSort.lastRead.descending),
       log = ShelfHeaderLog();

  final WidgetTester tester;
  final ValueNotifier<ShelfFilter> filter;
  final ValueNotifier<ShelfSort> sort;
  final ValueNotifier<bool> descending;
  final ShelfHeaderLog log;
  final ShelfBack? back;
  final bool tickers;
  final bool onCatalogs;
  final bool catalogsOn;
  final bool columnBeside;

  Future<void> open(Size size, {double textScale = 1}) => pumpShelfFilters(
    tester,
    TickerMode(
      enabled: tickers,
      child: ShelfHeaderHost(
        filter: filter,
        sort: sort,
        descending: descending,
        log: log,
        back: back,
        onCatalogs: onCatalogs,
        catalogsOn: catalogsOn,
        columnBeside: columnBeside,
      ),
    ),
    size: size,
    textScale: textScale,
  );

  Future<void> tap(String key) async {
    await tester.tap(_key(key));
    await tester.pumpAndSettle();
  }
}

bool _canPop(WidgetTester tester) => tester
    .widget<PopScope<Object?>>(
      find
          .descendant(
            of: find.byType(ShelfHeader),
            matching: find.byWidgetPredicate((w) => w is PopScope),
          )
          .first,
    )
    .canPop;

void main() {
  Finder title() => _key('shelf-title');

  group('in a wide pane, the column beside it', () {
    testWidgets('the title, the search and the sort share a row', (
      tester,
    ) async {
      await _Page(tester, columnBeside: true).open(_desktop);
      expect(
        tester.widget<Text>(title()).data,
        AppStrings.tabShelf,
        reason: 'no filter: the place itself',
      );
      expect(_key('shelf-search'), findsOneWidget);
      expect(_key('shelf-sort'), findsOneWidget);
      expect(_key('shelf-search-open'), findsNothing);
      expect(_key('shelf-filters'), findsNothing);
      expect(_key('shelf-catalogs'), findsNothing);
      expect(
        tester.getCenter(_key('shelf-sort')).dy,
        closeTo(tester.getCenter(title()).dy, 30),
      );
      // The order ends where the page does.
      expect(
        tester.getRect(_key('shelf-sort')).right,
        closeTo(tester.getRect(find.byType(ShelfHeader)).right, 8),
      );
      for (final key in [
        'shelf-kind-epub',
        'shelf-rating',
        'shelf-reviewed',
        'shelf-annotated',
        'shelf-origin',
        'shelf-author',
        'shelf-series',
      ]) {
        expect(_key(key), findsOneWidget, reason: key);
      }
      // The read states are the column's.
      for (final state in ['all', 'reading', 'unread', 'read']) {
        expect(_key('shelf-state-$state'), findsNothing, reason: state);
      }
    }, variant: shelfPointer);

    testWidgets('a thumb in landscape has it too', (tester) async {
      await _Page(tester, columnBeside: true).open(_landscape);
      expect(title(), findsOneWidget);
      expect(_key('shelf-kind-pdf'), findsOneWidget);
    }, variant: shelfThumb);

    testWidgets(
      'the title names the read state chosen, and the Books otherwise',
      (tester) async {
        final page = _Page(
          tester,
          filter: const ShelfFilter(state: ShelfReadState.reading),
          columnBeside: true,
        );
        await page.open(_desktop);
        String text() => tester.widget<Text>(title()).data!;
        expect(text(), AppStrings.shelfReading);

        page.filter.value = const ShelfFilter(text: 'dune');
        await tester.pump();
        expect(text(), AppStrings.tabShelf);
        page.filter.value = const ShelfFilter(
          state: ShelfReadState.read,
          kind: BookKind.pdf,
        );
        await tester.pump();
        expect(text(), AppStrings.tabShelf);
        page.filter.value = ShelfFilter.none;
        await tester.pump();
        expect(text(), AppStrings.tabShelf);
      },
      variant: shelfPointer,
    );

    testWidgets('the chips wrap in a narrow page', (tester) async {
      await _Page(tester).open(const Size(640, 900));
      expect(tester.takeException(), isNull);
      expect(
        tester.getTopLeft(_key('shelf-series')).dy,
        greaterThan(tester.getTopLeft(_key('shelf-state-all')).dy),
      );
    }, variant: shelfPointer);

    testWidgets('keep their places when the author chip gains a value', (
      tester,
    ) async {
      final page = _Page(tester);
      await page.open(_desktop);
      const before = [
        'shelf-state-all',
        'shelf-state-read',
        'shelf-kind-pdf',
        'shelf-rating',
        'shelf-reviewed',
        'shelf-annotated',
        'shelf-origin',
        'shelf-sort',
        'shelf-search',
      ];
      final places = {for (final key in before) key: tester.getRect(_key(key))};
      await page.tap('shelf-author');
      await page.tap('shelf-name-${shelfTestAuthor.key}');
      for (final key in before) {
        expect(tester.getRect(_key(key)), places[key], reason: key);
      }
      expect(find.text('Italo Svevo'), findsOneWidget);
    }, variant: shelfPointer);
  });

  group('in a wide pane, the column out of sight', () {
    testWidgets("the read states and Catalogs are the header's again", (
      tester,
    ) async {
      final page = _Page(tester);
      await page.open(_desktop);
      for (final state in ['all', 'reading', 'unread', 'read']) {
        expect(_key('shelf-state-$state'), findsOneWidget, reason: state);
      }
      expect(
        find.descendant(
          of: _key('shelf-catalogs'),
          matching: find.text(AppStrings.shelfCatalogs),
        ),
        findsOneWidget,
      );
      await page.tap('shelf-catalogs');
      expect(page.log.catalogsOpened, 1);
    }, variant: shelfPointer);

    testWidgets('the header is as tall with the column beside as without it', (
      tester,
    ) async {
      await _Page(tester, columnBeside: true).open(_desktop);
      final beside = tester.getSize(find.byType(ShelfHeader)).height;
      await _Page(tester).open(_desktop);
      expect(tester.getSize(find.byType(ShelfHeader)).height, beside);
    }, variant: shelfPointer);

    testWidgets('no Catalogs button without one to open or when off', (
      tester,
    ) async {
      await _Page(tester, onCatalogs: false).open(_desktop);
      expect(_key('shelf-catalogs'), findsNothing);
      await _Page(tester, catalogsOn: false).open(_desktop);
      expect(_key('shelf-catalogs'), findsNothing);
    }, variant: shelfPointer);

    testWidgets('a narrow pane keeps the button on the search row', (
      tester,
    ) async {
      await _Page(tester).open(const Size(520, 900));
      expect(tester.takeException(), isNull);
      expect(_key('shelf-catalogs'), findsOneWidget);
    }, variant: shelfPointer);
  });

  group('on a tablet held upright', () {
    testWidgets('has the title, a search button and Catalogs with its label', (
      tester,
    ) async {
      final page = _Page(tester);
      await page.open(_upright);
      expect(find.text(AppStrings.tabShelf), findsOneWidget);
      expect(_key('shelf-search'), findsNothing);
      expect(_key('shelf-search-open'), findsOneWidget);
      expect(
        find.descendant(
          of: _key('shelf-catalogs'),
          matching: find.text(AppStrings.shelfCatalogs),
        ),
        findsOneWidget,
      );
      await page.tap('shelf-catalogs');
      expect(page.log.catalogsOpened, 1);
      for (final key in ['shelf-state-all', 'shelf-sort', 'shelf-filters']) {
        expect(_key(key), findsOneWidget, reason: key);
      }
      expect(_key('shelf-kind-pdf'), findsNothing);
    }, variant: shelfThumb);

    testWidgets('has no Catalogs button without one to open or when off', (
      tester,
    ) async {
      await _Page(tester, onCatalogs: false).open(_upright);
      expect(_key('shelf-catalogs'), findsNothing);
      await _Page(tester, catalogsOn: false).open(_upright);
      expect(_key('shelf-catalogs'), findsNothing);
    }, variant: shelfThumb);
  });

  group('on a phone', () {
    testWidgets('has the icon buttons and the state chips in one row', (
      tester,
    ) async {
      await _Page(tester).open(_phone);
      expect(find.text(AppStrings.tabShelf), findsOneWidget);
      for (final key in [
        'shelf-search-open',
        'shelf-catalogs',
        'shelf-filters',
      ]) {
        expect(tester.getSize(_key(key)).width, greaterThanOrEqualTo(48));
        expect(tester.getSize(_key(key)).height, greaterThanOrEqualTo(48));
      }
      expect(_key('shelf-sort'), findsNothing);
      expect(
        tester.getTopLeft(_key('shelf-state-read')).dy,
        tester.getTopLeft(_key('shelf-state-all')).dy,
      );
    }, variant: shelfThumb);

    testWidgets('survives the text at twice the size', (tester) async {
      final page = _Page(tester);
      await page.open(_phone, textScale: 2);
      expect(tester.takeException(), isNull);
      await page.tap('shelf-search-open');
      expect(tester.takeException(), isNull);
      await page.tap('shelf-search-close');
      await page.tap('shelf-filters');
      expect(tester.takeException(), isNull);
      await page.tap('shelf-author');
      expect(tester.takeException(), isNull);
    }, variant: shelfThumb);

    testWidgets('does not overflow in a right-to-left language', (
      tester,
    ) async {
      tester.view.physicalSize = _phone;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final page = _Page(tester);
      await tester.pumpWidget(
        MaterialApp(
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(
              body: ShelfHeaderHost(
                filter: page.filter,
                sort: page.sort,
                descending: page.descending,
                log: page.log,
              ),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(
        tester.getTopLeft(_key('shelf-state-all')).dx,
        greaterThan(tester.getTopLeft(_key('shelf-state-read')).dx),
      );
    }, variant: shelfThumb);
  });

  group('the search on a narrow Shelf', () {
    testWidgets('takes the title row and moves nothing below it', (
      tester,
    ) async {
      final page = _Page(tester);
      await page.open(_phone);
      final row = tester.getSize(find.byType(ShelfCompactRow));
      final chips = tester.getTopLeft(_key('shelf-state-all'));
      await page.tap('shelf-search-open');
      expect(_key('shelf-search'), findsOneWidget);
      expect(find.text(AppStrings.tabShelf), findsNothing);
      expect(tester.getSize(find.byType(ShelfCompactRow)), row);
      expect(tester.getTopLeft(_key('shelf-state-all')), chips);
      await page.tap('shelf-search-close');
      expect(_key('shelf-search'), findsNothing);
      expect(find.text(AppStrings.tabShelf), findsOneWidget);
      expect(tester.getTopLeft(_key('shelf-state-all')), chips);
    }, variant: shelfThumb);

    testWidgets('the close button empties the box and the filter', (
      tester,
    ) async {
      final page = _Page(tester);
      await page.open(_phone);
      await page.tap('shelf-search-open');
      await tester.enterText(_key('shelf-search'), 'svevo');
      await tester.pump(const Duration(milliseconds: 200));
      expect(page.log.filters.last.text, 'svevo');
      await page.tap('shelf-search-close');
      expect(page.log.filters.last.text, '');
      expect(page.filter.value.text, '');
      expect(_key('shelf-search'), findsNothing);
    }, variant: shelfThumb);

    testWidgets('opens at once on a text the filters already hold', (
      tester,
    ) async {
      await _Page(tester, filter: const ShelfFilter(text: 'dune')).open(_phone);
      expect(_key('shelf-search'), findsOneWidget);
      expect(find.text('dune'), findsOneWidget);
    }, variant: shelfThumb);
  });

  group('the search box', () {
    testWidgets('reports what is typed after the pause, once', (tester) async {
      final page = _Page(tester);
      await page.open(_desktop);
      await tester.enterText(_key('shelf-search'), 's');
      await tester.pump(const Duration(milliseconds: 150));
      await tester.enterText(_key('shelf-search'), 'sv');
      await tester.pump(const Duration(milliseconds: 199));
      expect(page.log.filters, isEmpty);
      await tester.pump(const Duration(milliseconds: 1));
      expect(page.log.filters.map((f) => f.text), ['sv']);
      await tester.pump(const Duration(seconds: 1));
      expect(page.log.filters, hasLength(1));
    }, variant: shelfPointer);

    testWidgets('reports at once on submit', (tester) async {
      final page = _Page(tester);
      await page.open(_desktop);
      await tester.enterText(_key('shelf-search'), 'svevo');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pump();
      expect(page.log.filters.map((f) => f.text), ['svevo']);
      await tester.pump(const Duration(seconds: 1));
      expect(page.log.filters, hasLength(1));
    }, variant: shelfPointer);

    testWidgets('empties when the filters are cleared from outside', (
      tester,
    ) async {
      final page = _Page(tester);
      await page.open(_desktop);
      await tester.enterText(_key('shelf-search'), 'svevo');
      await tester.pump(const Duration(milliseconds: 200));
      page.filter.value = ShelfFilter.none;
      await tester.pump();
      expect(
        tester.widget<TextField>(_key('shelf-search')).controller!.text,
        '',
      );
    }, variant: shelfPointer);

    testWidgets('keeps the caret and the text while the user types', (
      tester,
    ) async {
      final page = _Page(tester);
      await page.open(_desktop);
      final controller = tester
          .widget<TextField>(_key('shelf-search'))
          .controller!;
      await tester.enterText(_key('shelf-search'), 'ab');
      await tester.pump(const Duration(milliseconds: 200));
      await tester.enterText(_key('shelf-search'), 'abc');
      // The page answers the older text again, as a slow one would.
      page.filter.value = const ShelfFilter(text: 'ab');
      await tester.pump();
      expect(controller.text, 'abc');
      expect(controller.selection.baseOffset, 3);
    }, variant: shelfPointer);

    testWidgets('reports a text typed again after it came back', (
      tester,
    ) async {
      final page = _Page(tester);
      await page.open(_desktop);
      await tester.enterText(_key('shelf-search'), 'ab');
      await tester.pump(const Duration(milliseconds: 200));
      await tester.enterText(_key('shelf-search'), 'abc');
      // The page is set to what the box holds, not yet reported.
      page.filter.value = const ShelfFilter(text: 'abc');
      await tester.pump();
      await tester.enterText(_key('shelf-search'), 'ab');
      await tester.pump(const Duration(milliseconds: 200));
      expect(page.log.filters.last.text, 'ab');
    }, variant: shelfPointer);

    testWidgets('has a clear button while it has text', (tester) async {
      final page = _Page(tester);
      await page.open(_desktop);
      expect(_key('shelf-search-clear'), findsNothing);
      await tester.enterText(_key('shelf-search'), 'x');
      await tester.pump(const Duration(milliseconds: 200));
      await page.tap('shelf-search-clear');
      expect(page.log.filters.last.text, '');
    }, variant: shelfPointer);
  });

  group('Back', () {
    testWidgets('through the shell closes and empties an open search', (
      tester,
    ) async {
      final back = ShelfBack();
      final page = _Page(tester, back: back);
      await page.open(_phone);
      expect(back.take(), isFalse);
      await page.tap('shelf-search-open');
      await tester.enterText(_key('shelf-search'), 'dune');
      await tester.pump(const Duration(milliseconds: 200));
      expect(back.take(), isTrue);
      await tester.pump();
      expect(page.log.filters.last.text, '');
      expect(page.log.filters.where((f) => f.text.isEmpty), hasLength(1));
      expect(_key('shelf-search'), findsNothing);
      expect(back.take(), isFalse);
    }, variant: shelfThumb);

    testWidgets('on its own route closes and empties it too', (tester) async {
      final page = _Page(tester);
      await page.open(_phone);
      await page.tap('shelf-search-open');
      await tester.enterText(_key('shelf-search'), 'dune');
      await tester.pump(const Duration(milliseconds: 200));
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(_key('shelf-search'), findsNothing);
      expect(page.filter.value.text, '');
      expect(find.text(AppStrings.tabShelf), findsOneWidget);
    }, variant: shelfThumb);

    testWidgets('does not close it itself when the shell asks first', (
      tester,
    ) async {
      final page = _Page(tester, back: ShelfBack());
      await page.open(_phone);
      await page.tap('shelf-search-open');
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(_key('shelf-search'), findsOneWidget);
    }, variant: shelfThumb);

    testWidgets('a hidden Shelf blocks no Back and takes none', (tester) async {
      final back = ShelfBack();
      final page = _Page(tester, back: back, tickers: false);
      await page.open(_phone);
      await page.tap('shelf-search-open');
      expect(_canPop(tester), isTrue);
      expect(back.take(), isFalse);
      expect(_key('shelf-search'), findsOneWidget);
    }, variant: shelfThumb);

    testWidgets('an open search is not a page to go up from', (tester) async {
      final back = ShelfBack();
      final page = _Page(tester, back: back);
      await page.open(_phone);
      await page.tap('shelf-search-open');
      expect(back.leavePage(), isFalse);
      expect(_key('shelf-search'), findsOneWidget);
    }, variant: shelfThumb);

    testWidgets('an open search on a shown Shelf blocks the pop', (
      tester,
    ) async {
      final page = _Page(tester, back: ShelfBack());
      await page.open(_phone);
      await page.tap('shelf-search-open');
      expect(_canPop(tester), isFalse);
    }, variant: shelfThumb);

    testWidgets('the taker goes with the header', (tester) async {
      final back = ShelfBack();
      await _Page(tester, back: back).open(_phone);
      expect(back.search, isNotNull);
      await tester.pumpWidget(const SizedBox());
      expect(back.search, isNull);
    }, variant: shelfThumb);
  });

  group('the Filters button and sheet', () {
    testWidgets('the icon is filled while a filter off the row is on', (
      tester,
    ) async {
      final page = _Page(tester);
      await page.open(_phone);
      bool on() => tester.widget<IconButton>(_key('shelf-filters')).isSelected!;
      expect(on(), isFalse);
      page.filter.value = const ShelfFilter(kind: BookKind.pdf);
      await tester.pump();
      expect(on(), isTrue);
    }, variant: shelfThumb);

    testWidgets('the state, which the row shows, is not a hidden filter', (
      tester,
    ) async {
      final page = _Page(tester);
      await page.open(_phone);
      await page.tap('shelf-state-read');
      expect(
        tester.widget<IconButton>(_key('shelf-filters')).isSelected,
        isFalse,
      );
    }, variant: shelfThumb);

    testWidgets('apply each choice as it is tapped, and clear them all', (
      tester,
    ) async {
      final page = _Page(tester);
      await page.open(_phone);
      await page.tap('shelf-filters');
      await page.tap('shelf-kind-pdf');
      expect(page.log.filters.last.kind, BookKind.pdf);
      await page.tap('shelf-reviewed');
      await page.tap('shelf-annotated');
      await page.tap('shelf-rating');
      await page.tap('shelf-rating-6');
      await page.tap('shelf-origin');
      await page.tap('shelf-origin-2');
      expect(page.filter.value.reviewed, isTrue);
      expect(page.filter.value.annotated, isTrue);
      expect(page.filter.value.stars, 5);
      expect(page.filter.value.origin, isNotNull);
      await page.tap('shelf-sort');
      await page.tap('shelf-sort-${ShelfSort.added.index}');
      expect(page.log.sorts.last, ShelfSort.added);
      expect(_key('shelf-clear-filters'), findsOneWidget);
      expect(find.text(AppStrings.shelfClearFilters), findsOneWidget);
      await page.tap('shelf-clear-filters');
      expect(page.filter.value, ShelfFilter.none);
    }, variant: shelfThumb);

    testWidgets('come back to the sheet with the author on its chip', (
      tester,
    ) async {
      final page = _Page(tester);
      await page.open(_phone);
      await page.tap('shelf-filters');
      await page.tap('shelf-author');
      await page.tap('shelf-name-${shelfTestAuthor.key}');
      expect(page.filter.value.author, shelfTestAuthor);
      expect(_key('shelf-clear-filters'), findsOneWidget);
      expect(
        find.descendant(
          of: _key('shelf-author'),
          matching: find.text('Italo Svevo'),
        ),
        findsOneWidget,
      );
    }, variant: shelfThumb);
  });
}

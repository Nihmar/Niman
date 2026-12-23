// #1523: the Shelf — its column, which the shell holds in the left island and
// this test holds beside the page, and the page, which has a Catalogs button
// heading it where no column stands beside it; the Reading row; the catalogs
// added, changed, removed and followed (the switch, the library, a sync); and
// the Shelf's state outliving its page and its column.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/settings/features.dart';
import 'package:niman/src/core/settings/library_config_repo.dart';
import 'package:niman/src/core/settings/library_features.dart';
import 'package:niman/src/opds/catalog/catalog_address.dart';
import 'package:niman/src/opds/catalog/catalog_probe_result.dart';
import 'package:niman/src/opds/catalog/catalog_service.dart';
import 'package:niman/src/shelf/book_kind.dart';
import 'package:niman/src/shelf/grid/shelf_counts.dart';
import 'package:niman/src/shelf/grid/shelf_filter.dart';
import 'package:niman/src/shelf/grid/shelf_item.dart';
import 'package:niman/src/shelf/grid/shelf_read_state.dart';
import 'package:niman/src/shelf/grid/shelf_sort.dart';
import 'package:niman/src/ui/column_row.dart';
import 'package:niman/src/ui/shelf/catalog_downloads.dart';
import 'package:niman/src/ui/shelf/catalog_row_state.dart';
import 'package:niman/src/ui/shelf/filters/shelf_search_field.dart';
import 'package:niman/src/ui/shelf/grid/shelf_book_tile.dart';
import 'package:niman/src/ui/shelf/grid/shelf_grid_controller.dart';
import 'package:niman/src/ui/shelf/shelf_back.dart';
import 'package:niman/src/ui/shelf/shelf_library_page.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:path/path.dart' as p;

import '../fakes/fake_catalog_downloads.dart';
import '../fakes/fake_catalog_feeds.dart';
import '../fakes/fake_catalog_probe.dart';
import '../fakes/fake_catalog_secret_store.dart';
import '../fakes/fake_shelf_grid_source.dart';
import '../fakes/shelf_fixture.dart';
import '../fakes/shelf_place_host.dart';

const _desktop = Size(1400, 900);
const _landscape = Size(1194, 834);
const _portrait = Size(834, 1194);
const _phone = Size(400, 800);

final _windows = TargetPlatformVariant.only(TargetPlatform.windows);

CatalogFound _found(String name) => CatalogFound(
  address: CatalogAddress.parse('https://other.test/opds'),
  title: name,
  credentialsNeeded: false,
  searchable: false,
);

ShelfItem _read(String path, double progress) => fakeShelfItem(
  0,
  path: path,
  title: p.basenameWithoutExtension(path),
  state: ShelfReadState.reading,
  progress: progress,
);

void main() {
  late ShelfFixture fx;
  late FakeCatalogFeeds feeds;
  late FakeCatalogProbe probe;
  late List<String> opened;
  late List<ShelfItem> reading;
  FakeShelfGridSource? gridSource;

  setUp(() {
    probe = FakeCatalogProbe();
    gridSource = null;
    opened = [];
    reading = [_read('Dune.pdf', 0.3), _read('Zeno.epub', 0.6)];
    feeds = FakeCatalogFeeds(
      catalogFeed('/opds', title: 'Home', entries: [catalogBook('b0', 'Zeno')]),
    );
  });

  /// The settings are read off a file: what they answer comes from the real
  /// event loop, one turn of which is what the list needs to be on screen.
  Future<void> realTurn(WidgetTester tester) async {
    await tester.pump();
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();
  }

  Future<void> boot(
    WidgetTester tester, {
    Size size = _landscape,
    double textScale = 1,
    List<String> catalogs = const ['Home', 'Comics'],
    CatalogDownloadsFactory? downloads,
    bool? column,
    ValueNotifier<bool>? shown,
    VoidCallback? onPicked,
    ShelfBack? back,
  }) async {
    fx = (await tester.runAsync(ShelfFixture.open))!;
    addTearDown(() => tester.runAsync(fx.dispose));
    for (final name in catalogs) {
      await tester.runAsync(() => fx.addCatalog(name));
    }
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: Scaffold(
          body: ShelfPlaceHost(
            session: fx.session,
            openFile: opened.add,
            opener: (catalog, access) => feeds,
            probe: probe.call,
            grid: () async => gridSource ??= FakeShelfGridSource(reading),
            downloads: downloads,
            column: column ?? (size == _desktop || size == _landscape),
            shown: shown,
            onPicked: onPicked,
            back: back,
          ),
        ),
      ),
    );
    await realTurn(tester);
  }

  /// Pumps until [done]: the change a dialog made goes down the settings'
  /// own chain and into the file on the real event loop, and the screen
  /// takes it up when it lands. It is the landing that is awaited — never a
  /// time — and a slow machine only takes longer to get there.
  Future<void> pumpUntil(WidgetTester tester, bool Function() done) async {
    final deadline = DateTime.now().add(const Duration(seconds: 20));
    await tester.pump(const Duration(milliseconds: 300));
    while (!done()) {
      if (DateTime.now().isAfter(deadline)) fail('the change never landed');
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pump();
    }
    await tester.pumpAndSettle();
  }

  ShelfGridController controllerOf(WidgetTester tester) =>
      tester.widget<ShelfLibraryPage>(find.byType(ShelfLibraryPage)).controller;

  /// A catalog's row on the Catalogs page of a phone.
  Finder tile(String name) => find.widgetWithText(ListTile, name);

  /// A row of the column.
  Finder row(String name) => find.widgetWithText(ColumnRow, name);

  group('the column beside the page', () {
    for (final (name, size, variant) in [
      ('desktop', _desktop, _windows),
      ('tablet', _landscape, null),
    ]) {
      testWidgets(
        'on a $name: the read states, the catalogs and Add catalog',
        (tester) async {
          await boot(tester, size: size);
          expect(find.byKey(const Key('shelf-column')), findsOneWidget);
          for (final key in ['all', 'reading', 'unread', 'read']) {
            expect(find.byKey(Key('shelf-column-$key')), findsOneWidget);
          }
          expect(row(AppStrings.shelfAll), findsOneWidget);
          expect(row(AppStrings.shelfReading), findsOneWidget);
          expect(row(AppStrings.shelfUnread), findsOneWidget);
          expect(row(AppStrings.shelfRead), findsOneWidget);
          expect(find.text(AppStrings.shelfCatalogs), findsOneWidget);
          expect(row('Home'), findsOneWidget);
          expect(row('Comics'), findsOneWidget);
          expect(find.byKey(const Key('shelf-add-catalog')), findsOneWidget);

          // What the column offers is not the header's.
          expect(find.byKey(const Key('shelf-catalogs')), findsNothing);
          expect(find.byKey(const Key('shelf-state-all')), findsNothing);

          // The library's books are the first.
          expect(
            tester.widget<ColumnRow>(row(AppStrings.shelfAll)).selected,
            isTrue,
          );
          expect(
            find.byKey(const PageStorageKey<String>('shelf-library-page')),
            findsOneWidget,
          );
          expect(find.byKey(const Key('shelf-grid-heading')), findsOneWidget);
          expect(
            tester.widget<Text>(find.byKey(const Key('shelf-title'))).data,
            AppStrings.tabShelf,
          );
        },
        variant: variant ?? TargetPlatformVariant.only(TargetPlatform.android),
      );
    }

    testWidgets('a catalog opens in the page beside the column', (
      tester,
    ) async {
      await boot(tester);
      await tester.tap(row('Home'));
      await tester.pumpAndSettle();
      expect(tester.widget<ColumnRow>(row('Home')).selected, isTrue);
      expect(
        tester.widget<ColumnRow>(row(AppStrings.shelfAll)).selected,
        isFalse,
        reason: 'while a catalog is open its row is the selected one',
      );
      expect(
        find.byKey(const PageStorageKey<String>('shelf-library-page')),
        findsNothing,
      );
      expect(entry('b0'), findsOneWidget);
      expect(find.byKey(const Key('shelf-column')), findsOneWidget);

      await tester.tap(row(AppStrings.shelfAll));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const PageStorageKey<String>('shelf-library-page')),
        findsOneWidget,
      );
      expect(tester.widget<ColumnRow>(row(AppStrings.shelfAll)).selected, true);
    });

    testWidgets('a catalog goes back to the books without the column, under '
        'the filter they had', (tester) async {
      final shown = ValueNotifier(true);
      addTearDown(shown.dispose);
      final back = ShelfBack();
      await boot(tester, shown: shown, back: back);
      final library = find.byKey(
        const PageStorageKey<String>('shelf-library-page'),
      );
      await tester.tap(row(AppStrings.shelfReading));
      await tester.pumpAndSettle();

      for (final leave in <Future<void> Function()>[
        () => tester.tap(find.byKey(const Key('catalog-back'))),
        () async => expect(back.take(), isTrue),
        () async => expect(back.leavePage(), isTrue),
      ]) {
        shown.value = true;
        await tester.pumpAndSettle();
        await tester.tap(row('Home'));
        await tester.pumpAndSettle();
        shown.value = false;
        await tester.pumpAndSettle();
        expect(library, findsNothing);

        await leave();
        await tester.pumpAndSettle();
        expect(library, findsOneWidget);
        expect(
          tester.widget<Text>(find.byKey(const Key('shelf-title'))).data,
          AppStrings.shelfReading,
        );
      }
      expect(back.take(), isFalse, reason: 'the books have nothing to close');
      expect(back.leavePage(), isFalse);
    });

    testWidgets("the tablet keeps a thumb's targets in the column", (
      tester,
    ) async {
      await boot(tester);
      for (final name in ['Home', AppStrings.shelfAll]) {
        expect(
          tester.getSize(row(name)).height,
          greaterThanOrEqualTo(kMinInteractiveDimension),
        );
      }
    });

    testWidgets("a pointer's rows are 34 tall", (tester) async {
      await boot(tester, size: _desktop);
      expect(tester.getSize(row(AppStrings.shelfAll)).height, 34);
      expect(tester.getSize(row('Home')).height, 34);
    }, variant: _windows);

    testWidgets('the read states stand under a heading with the library', (
      tester,
    ) async {
      await boot(tester);
      final name = p.basename(fx.dir.path);
      final heading = find.byKey(const Key('shelf-library-heading'));
      expect(
        find.descendant(of: heading, matching: find.text(name)),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: heading,
          matching: find.text(AppStrings.shelfYourLibrary),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: heading,
          matching: find.byIcon(Icons.folder_outlined),
        ),
        findsOneWidget,
      );
      // The heading comes first, the views under it, the catalogs after.
      final top = tester.getTopLeft(heading).dy;
      final all = tester.getTopLeft(find.byKey(const Key('shelf-column-all')));
      expect(top, lessThan(all.dy));
      expect(
        tester.getTopLeft(find.text(AppStrings.shelfCatalogs)).dy,
        greaterThan(
          tester.getBottomLeft(find.byKey(const Key('shelf-column-read'))).dy,
        ),
      );
      // A view's icon stands further in than the heading's.
      expect(
        tester.getTopLeft(find.byIcon(Icons.collections_bookmark_outlined)).dx,
        greaterThan(tester.getTopLeft(find.byIcon(Icons.folder_outlined)).dx),
      );
    });

    testWidgets('a read state row shows exactly that state and nothing else', (
      tester,
    ) async {
      await boot(tester);
      final grid = controllerOf(tester);
      await tester.enterText(find.byKey(const Key('shelf-search')), 'Zeno');
      await tester.pump(ShelfSearchField.pause);
      await tester.pumpAndSettle();
      expect(grid.filter.text, 'Zeno');
      expect(
        [
          for (final state in ['all', 'reading', 'unread', 'read'])
            tester
                .widget<ColumnRow>(find.byKey(Key('shelf-column-$state')))
                .selected,
        ],
        everyElement(isFalse),
        reason: 'a text typed in the header matches no row',
      );

      await tester.tap(find.byKey(const Key('shelf-column-reading')));
      await tester.pumpAndSettle();
      expect(grid.filter, const ShelfFilter(state: ShelfReadState.reading));
      expect(
        tester.widget<ColumnRow>(row(AppStrings.shelfReading)).selected,
        isTrue,
      );
      expect(
        tester.widget<Text>(find.byKey(const Key('shelf-title'))).data,
        AppStrings.shelfReading,
      );

      await tester.tap(find.byKey(const Key('shelf-column-all')));
      await tester.pumpAndSettle();
      expect(grid.filter.isNone, isTrue);
      expect(tester.widget<ColumnRow>(row(AppStrings.shelfAll)).selected, true);
    });

    testWidgets(
      'the header chips that make another mix leave no row selected',
      (tester) async {
        await boot(tester);
        controllerOf(tester).filter = const ShelfFilter(
          state: ShelfReadState.read,
          kind: BookKind.pdf,
        );
        await tester.pumpAndSettle();
        expect([
          for (final state in ['all', 'reading', 'unread', 'read'])
            tester
                .widget<ColumnRow>(find.byKey(Key('shelf-column-$state')))
                .selected,
        ], everyElement(isFalse));
        expect(
          tester.widget<Text>(find.byKey(const Key('shelf-title'))).data,
          AppStrings.tabShelf,
        );
      },
    );

    testWidgets('the counts arrive without moving a row', (tester) async {
      await boot(tester);
      final before = {
        for (final key in ['all', 'reading', 'unread', 'read'])
          key: tester.getRect(find.byKey(Key('shelf-column-$key'))),
        'Home': tester.getRect(row('Home')),
        'add': tester.getRect(find.byKey(const Key('shelf-add-catalog'))),
      };
      String countOf(String key) => tester
          .widget<ColumnRow>(find.byKey(Key('shelf-column-$key')))
          .count
          .toString();
      expect(countOf('reading'), 'null');

      gridSource!.counted = const ShelfCounts(
        kinds: {BookKind.epub: 9},
        states: {
          ShelfReadState.reading: 2,
          ShelfReadState.unread: 6,
          ShelfReadState.read: 1,
        },
      );
      controllerOf(tester).sort = ShelfSort.title;
      await tester.pumpAndSettle();
      expect(countOf('all'), '9');
      expect(countOf('reading'), '2');
      expect(countOf('unread'), '6');
      expect(countOf('read'), '1');
      expect(
        find.descendant(
          of: find.byKey(const Key('shelf-column-reading')),
          matching: find.text('2'),
        ),
        findsOneWidget,
      );
      for (final MapEntry(:key, value: rect) in before.entries) {
        final now = key == 'Home'
            ? tester.getRect(row('Home'))
            : key == 'add'
            ? tester.getRect(find.byKey(const Key('shelf-add-catalog')))
            : tester.getRect(find.byKey(Key('shelf-column-$key')));
        expect(now, rect, reason: key);
      }
    });

    testWidgets('a row says nothing for 0 books, and keeps its room', (
      tester,
    ) async {
      await boot(tester);
      gridSource!.counted = const ShelfCounts(
        kinds: {BookKind.epub: 3},
        states: {ShelfReadState.unread: 3},
      );
      controllerOf(tester).sort = ShelfSort.title;
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byKey(const Key('shelf-column-read')),
          matching: find.text('0'),
        ),
        findsNothing,
      );
      expect(
        tester.getSize(find.byKey(const Key('shelf-column-read'))),
        tester.getSize(find.byKey(const Key('shelf-column-unread'))),
      );
    });

    testWidgets('a pick tells the shell, so that a column over the page '
        'closes', (tester) async {
      var picked = 0;
      await boot(tester, onPicked: () => picked++);
      await tester.tap(find.byKey(const Key('shelf-column-read')));
      await tester.pumpAndSettle();
      expect(picked, 1);
      await tester.tap(row('Home'));
      await tester.pumpAndSettle();
      expect(picked, 2);
    });
  });

  group('the column out of sight', () {
    testWidgets('the header has the read states and the Catalogs button, and '
        'the page keeps its State and its scroll', (tester) async {
      reading = [for (var i = 0; i < 120; i++) fakeShelfItem(i)];
      final shown = ValueNotifier(true);
      addTearDown(shown.dispose);
      await boot(tester, shown: shown);
      final page = tester.state(find.byType(ShelfLibraryPage));
      final scroll = find.byType(CustomScrollView);
      await tester.drag(scroll, const Offset(0, -700));
      await tester.pumpAndSettle();
      double offset() => tester
          .state<ScrollableState>(
            find
                .descendant(of: scroll, matching: find.byType(Scrollable))
                .first,
          )
          .position
          .pixels;
      final before = offset();
      expect(before, greaterThan(0));

      shown.value = false;
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('shelf-column')), findsNothing);
      expect(tester.state(find.byType(ShelfLibraryPage)), same(page));
      expect(offset(), before);
      // The header is at the top of the page.
      await tester.drag(scroll, const Offset(0, 2000));
      await tester.pumpAndSettle();
      for (final state in ['all', 'reading', 'unread', 'read']) {
        expect(find.byKey(Key('shelf-state-$state')), findsOneWidget);
      }
      expect(find.byKey(const Key('shelf-catalogs')), findsOneWidget);

      shown.value = true;
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('shelf-state-all')), findsNothing);
      expect(find.byKey(const Key('shelf-catalogs')), findsNothing);
      expect(tester.state(find.byType(ShelfLibraryPage)), same(page));
    });

    testWidgets('the Catalogs button opens the page that lists them', (
      tester,
    ) async {
      final shown = ValueNotifier(false);
      addTearDown(shown.dispose);
      await boot(tester, shown: shown);
      await tester.tap(find.byKey(const Key('shelf-catalogs')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('shelf-catalogs-page')), findsOneWidget);
      expect(tile('Home'), findsOneWidget);
    });
  });

  group('a phone and a tablet held upright: no column', () {
    for (final (name, size) in [('phone', _phone), ('tablet', _portrait)]) {
      testWidgets('the $name has the page and a Catalogs button', (
        tester,
      ) async {
        await boot(tester, size: size);
        expect(find.byKey(const Key('shelf-column')), findsNothing);
        expect(
          find.byKey(const PageStorageKey<String>('shelf-library-page')),
          findsOneWidget,
        );
        expect(find.byKey(const Key('shelf-catalogs')), findsOneWidget);
        // The phone's row has room for the icon alone.
        expect(
          size == _phone
              ? find.byTooltip(AppStrings.shelfCatalogs)
              : find.text(AppStrings.shelfCatalogs),
          findsOneWidget,
        );
      });
    }

    for (final (name, size) in [('phone', _phone), ('tablet', _portrait)]) {
      testWidgets('the $name has the same heading over the state chips', (
        tester,
      ) async {
        await boot(tester, size: size);
        final heading = find.byKey(const Key('shelf-library-heading'));
        expect(
          find.descendant(
            of: heading,
            matching: find.text(p.basename(fx.dir.path)),
          ),
          findsOneWidget,
        );
        expect(find.text(AppStrings.shelfYourLibrary), findsOneWidget);
        expect(
          tester.getTopLeft(heading).dy,
          lessThan(
            tester.getTopLeft(find.byKey(const Key('shelf-state-all'))).dy,
          ),
        );
      });
    }

    testWidgets('the button opens the catalogs, and a catalog its page', (
      tester,
    ) async {
      await boot(tester, size: _phone);
      await tester.tap(find.byKey(const Key('shelf-catalogs')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('shelf-catalogs-page')), findsOneWidget);
      expect(tile('Home'), findsOneWidget);
      expect(find.byKey(const Key('shelf-add-catalog')), findsOneWidget);

      await tester.tap(tile('Home'));
      await tester.pumpAndSettle();
      expect(entry('b0'), findsOneWidget);

      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('shelf-catalogs-page')), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(
        find.byKey(const PageStorageKey<String>('shelf-library-page')),
        findsOneWidget,
      );
    });

    testWidgets('a catalog page follows an edit, and goes with its catalog', (
      tester,
    ) async {
      await boot(tester, size: _phone);
      await tester.tap(find.byKey(const Key('shelf-catalogs')));
      await tester.pumpAndSettle();
      await tester.tap(tile('Home'));
      await tester.pumpAndSettle();
      final id = (await tester.runAsync(fx.service.list))!.first.id;

      await tester.runAsync(() => fx.service.update(id, name: 'Renamed'));
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byType(AppBar),
          matching: find.text('Renamed'),
        ),
        findsOneWidget,
      );

      await tester.runAsync(() => fx.service.remove(id));
      await tester.pumpAndSettle();
      expect(find.byKey(Key('catalog-browser-$id')), findsNothing);
      expect(find.byKey(const Key('shelf-catalogs-page')), findsOneWidget);
      expect(find.text('Renamed'), findsNothing);
    });
  });

  group('Read, from a page pushed over the shell', () {
    FakeCatalogDownloads? fake;

    CatalogDownloadsFactory inLibrary() => (catalogs, open, _) {
      fake = FakeCatalogDownloads()
        ..states['b0'] = const CatalogInLibrary('Libri/Zeno.epub')
        ..reads['b0'] = () => open('Libri/Zeno.epub');
      return fake!;
    };

    testWidgets('opens the book with every page of the Shelf gone, from a '
        "book's page", (tester) async {
      await boot(tester, size: _phone, downloads: inLibrary());
      await tester.tap(find.byKey(const Key('shelf-catalogs')));
      await tester.pumpAndSettle();
      await tester.tap(tile('Home'));
      await tester.pumpAndSettle();
      await tester.tap(entry('b0'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('catalog-book-page')), findsOneWidget);

      await tester.tap(find.byKey(const Key('catalog-read')));
      await tester.pumpAndSettle();

      expect(opened, ['Libri/Zeno.epub']);
      expect(find.byKey(const Key('catalog-book-page')), findsNothing);
      expect(find.byKey(const Key('shelf-catalogs-page')), findsNothing);
      expect(find.byKey(const Key('catalog-entries')), findsNothing);
      expect(
        find.byKey(const PageStorageKey<String>('shelf-library-page')),
        findsOneWidget,
      );
      expect(
        Navigator.of(
          tester.element(
            find.byKey(const PageStorageKey<String>('shelf-library-page')),
          ),
        ).canPop(),
        isFalse,
        reason: 'the reader would otherwise open behind them',
      );
    });

    testWidgets("and from a row of the catalog's page", (tester) async {
      await boot(tester, size: _phone, downloads: inLibrary());
      await tester.tap(find.byKey(const Key('shelf-catalogs')));
      await tester.pumpAndSettle();
      await tester.tap(tile('Home'));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('catalog-read')));
      await tester.pumpAndSettle();
      expect(opened, ['Libri/Zeno.epub']);
      expect(find.byKey(const Key('catalog-entries')), findsNothing);
      expect(find.byKey(const Key('shelf-catalogs-page')), findsNothing);
    });

    testWidgets('takes away what the Shelf pushed, and nothing else', (
      tester,
    ) async {
      await boot(tester, size: _phone, downloads: inLibrary());
      await tester.tap(find.byKey(const Key('shelf-catalogs')));
      await tester.pumpAndSettle();
      await tester.tap(tile('Home'));
      await tester.pumpAndSettle();
      // A page that is not the Shelf's, over its pages.
      final context = tester.element(find.byKey(const Key('catalog-entries')));
      Navigator.of(context).push<void>(
        MaterialPageRoute(builder: (_) => const Scaffold(key: Key('other'))),
      );
      await tester.pumpAndSettle();

      fake!.reads['b0']!();
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('other')), findsOneWidget);
      expect(find.byKey(const Key('shelf-catalogs-page')), findsNothing);
      expect(opened, ['Libri/Zeno.epub']);
    });
  });

  group('the grid', () {
    testWidgets('keeps its books and place across a catalog', (tester) async {
      reading = [for (var i = 0; i < 120; i++) fakeShelfItem(i)];
      await boot(tester);
      final grid = controllerOf(tester);
      expect(grid.items, hasLength(60));
      // The column says how many books there are, whatever the filter.
      gridSource!.counted = const ShelfCounts(kinds: {BookKind.epub: 120});
      grid.sort = ShelfSort.title;
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byKey(const Key('shelf-column-all')),
          matching: find.text('120'),
        ),
        findsOneWidget,
      );
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -700));
      await tester.pumpAndSettle();
      double offset() => tester
          .state<ScrollableState>(
            find
                .descendant(
                  of: find.byType(CustomScrollView),
                  matching: find.byType(Scrollable),
                )
                .first,
          )
          .position
          .pixels;
      final before = offset();
      expect(before, greaterThan(0));
      final items = grid.items;

      await tester.tap(row('Home'));
      await tester.pumpAndSettle();
      expect(find.byType(CustomScrollView), findsNothing);
      await tester.tap(row(AppStrings.shelfAll));
      await tester.pumpAndSettle();

      expect(grid.filter.isNone, isTrue);
      expect(grid.items, items);
      expect(offset(), before);
    });

    testWidgets('is made with the Shelf and gone with it', (tester) async {
      await boot(tester);
      final grid = controllerOf(tester);
      await tester.pumpWidget(const SizedBox());
      expect(() => grid.addListener(() {}), throwsFlutterError);
    });

    testWidgets(
      'an answer that comes after the Shelf is gone changes nothing',
      (tester) async {
        await boot(tester);
        gridSource!.hold = true;
        controllerOf(tester).sort = ShelfSort.title;
        await tester.pump();
        final asked = gridSource!.calls.where((c) => !c.completer.isCompleted);
        expect(asked, isNotEmpty);

        await tester.pumpWidget(const SizedBox());
        for (final call in asked.toList()) {
          call.completer.complete(gridSource!.answerFor(call));
        }
        await tester.pump();
        expect(tester.takeException(), isNull);
      },
    );
  });

  group('where a book came from', () {
    Finder lines(String text) => find.descendant(
      of: find.byType(ShelfBookTile),
      matching: find.text(text),
    );

    Future<void> shelve(WidgetTester tester, List<ShelfItem> books) async {
      gridSource!.books = books;
      // A new order reads the books again.
      controllerOf(tester).sort = ShelfSort.title;
      await tester.pumpAndSettle();
    }

    testWidgets('a tile names its catalog, and a catalog gone is only said', (
      tester,
    ) async {
      await boot(tester);
      final home = await _idOf(tester, 'Home');
      await shelve(tester, [
        fakeShelfItem(0, catalogId: home),
        fakeShelfItem(1, catalogId: 'gone'),
        fakeShelfItem(2),
      ]);
      expect(lines(AppStrings.shelfFromCatalog('Home')), findsOneWidget);
      expect(lines(AppStrings.shelfFromACatalog), findsOneWidget);
      expect(find.byKey(const Key('shelf-origin-line')), findsNWidgets(2));
    });

    testWidgets('the Reading row says it too', (tester) async {
      await boot(tester);
      final home = await _idOf(tester, 'Home');
      await shelve(tester, [
        fakeShelfItem(
          0,
          catalogId: home,
          state: ShelfReadState.reading,
          progress: 0.5,
        ),
      ]);
      expect(
        find.descendant(
          of: find.byKey(const Key('shelf-reading')),
          matching: find.text(AppStrings.shelfFromCatalog('Home')),
        ),
        findsOneWidget,
      );
    });

    testWidgets('a catalog removed turns its name into the plain words', (
      tester,
    ) async {
      await boot(tester);
      final home = await _idOf(tester, 'Home');
      await shelve(tester, [fakeShelfItem(0, catalogId: home)]);
      expect(lines(AppStrings.shelfFromCatalog('Home')), findsOneWidget);

      await tester.runAsync(() => fx.service.remove(home));
      await pumpUntil(
        tester,
        () => lines(AppStrings.shelfFromACatalog).evaluate().isNotEmpty,
      );
      expect(lines(AppStrings.shelfFromCatalog('Home')), findsNothing);
    });
  });

  group('the Reading row', () {
    testWidgets('lists what is being read, and a tap opens it', (tester) async {
      await boot(tester);
      expect(find.byKey(const Key('shelf-reading-Dune.pdf')), findsOneWidget);
      expect(find.text('30%'), findsOneWidget);
      expect(find.text('60%'), findsOneWidget);

      await tester.tap(find.byKey(const Key('shelf-reading-Zeno.epub')));
      expect(opened, ['Zeno.epub']);
    });

    testWidgets('says so when nothing is begun', (tester) async {
      reading = [];
      await boot(tester);
      expect(find.byKey(const Key('shelf-reading-empty')), findsOneWidget);
      expect(find.text(AppStrings.homeReadingEmpty), findsOneWidget);
    });

    testWidgets('a library without books says so in the grid', (tester) async {
      reading = [];
      await boot(tester);
      expect(find.byKey(const Key('shelf-grid-empty')), findsOneWidget);
      expect(find.text(AppStrings.shelfNoBooks), findsOneWidget);
    });
  });

  group('the catalogs feature', () {
    Features off() =>
        const Features().withSwitch(LibraryFeature.catalogs, on: false);

    testWidgets('off, the column keeps only the read states', (tester) async {
      await boot(tester);
      fx.session.features.value = off();
      await tester.pumpAndSettle();
      expect(row(AppStrings.shelfAll), findsOneWidget);
      expect(find.text(AppStrings.shelfCatalogs), findsNothing);
      expect(row('Home'), findsNothing);
      expect(find.byKey(const Key('shelf-add-catalog')), findsNothing);
      expect(find.byKey(const Key('shelf-library-heading')), findsNothing);

      fx.session.features.value = const Features();
      await tester.pumpAndSettle();
      expect(row('Home'), findsOneWidget);
    });

    testWidgets('off while a catalog is open, the page falls back', (
      tester,
    ) async {
      await boot(tester);
      await tester.tap(row('Home'));
      await tester.pumpAndSettle();
      expect(entry('b0'), findsOneWidget);

      fx.session.features.value = off();
      await tester.pumpAndSettle();
      expect(entry('b0'), findsNothing);
      expect(
        find.byKey(const PageStorageKey<String>('shelf-library-page')),
        findsOneWidget,
      );
    });

    testWidgets('off, a phone has no Catalogs button', (tester) async {
      await boot(tester, size: _phone);
      fx.session.features.value = off();
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('shelf-catalogs')), findsNothing);
      expect(
        find.byKey(const PageStorageKey<String>('shelf-library-page')),
        findsOneWidget,
      );
    });

    testWidgets('off, a catalog page that is open closes', (tester) async {
      await boot(tester, size: _phone);
      await tester.tap(find.byKey(const Key('shelf-catalogs')));
      await tester.pumpAndSettle();
      await tester.tap(tile('Home'));
      await tester.pumpAndSettle();
      expect(entry('b0'), findsOneWidget);

      fx.session.features.value = off();
      await tester.pumpAndSettle();
      expect(entry('b0'), findsNothing);
      expect(find.byKey(const Key('shelf-catalogs-page')), findsNothing);
      expect(
        find.byKey(const PageStorageKey<String>('shelf-library-page')),
        findsOneWidget,
      );
    });
  });

  group('adding, changing and removing', () {
    testWidgets('Add catalog adds and selects', (tester) async {
      await boot(tester, catalogs: const []);
      expect(find.byKey(const Key('shelf-no-catalogs')), findsOneWidget);

      await tester.tap(find.byKey(const Key('shelf-add-catalog')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('catalog-address')),
        'https://books.test/opds',
      );
      await tester.tap(find.byKey(const Key('catalog-submit')));
      await pumpUntil(tester, () => row('calibre-web').evaluate().isNotEmpty);

      expect(row('calibre-web'), findsOneWidget);
      expect(tester.widget<ColumnRow>(row('calibre-web')).selected, isTrue);
    });

    testWidgets('a catalog tried and not found is not added', (tester) async {
      probe.answer = (a, user, password, trusted) =>
          CatalogNotFound(address: a);
      await boot(tester, catalogs: const []);
      await tester.tap(find.byKey(const Key('shelf-add-catalog')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('catalog-address')),
        'https://books.test/opds',
      );
      await tester.tap(find.byKey(const Key('catalog-submit')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('catalog-dialog')), findsOneWidget);
      expect(await tester.runAsync(fx.service.list), isEmpty);
    });

    testWidgets("Edit from the catalog's menu renames it", (tester) async {
      await boot(tester);
      await tester.tap(
        find.byKey(Key('catalog-menu-${await _idOf(tester, 'Home')}')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('catalog-edit')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('catalog-name')), 'Mine');
      await tester.tap(find.byKey(const Key('catalog-submit')));
      await pumpUntil(tester, () => row('Mine').evaluate().isNotEmpty);
      expect(row('Mine'), findsOneWidget);
      expect(row('Home'), findsNothing);
    });

    testWidgets('Remove asks, then takes the catalog and its secret away', (
      tester,
    ) async {
      await boot(tester, catalogs: const []);
      final catalog = (await tester.runAsync(
        () => fx.addCatalog('Home', user: 'reader', password: 'pw'),
      ))!;
      await tester.pumpAndSettle();
      expect(fx.secrets.secrets, hasLength(1));

      await tester.tap(find.byKey(Key('catalog-menu-${catalog.id}')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('catalog-remove')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('catalog-remove-dialog')), findsOneWidget);
      expect(find.text(AppStrings.catalogRemoveTitle('Home')), findsOneWidget);

      await tester.tap(find.byKey(const Key('catalog-remove-confirm')));
      await pumpUntil(
        tester,
        () => row('Home').evaluate().isEmpty && fx.secrets.secrets.isEmpty,
      );
      expect(row('Home'), findsNothing);
      expect(fx.secrets.secrets, isEmpty);
    });

    testWidgets('Remove on the catalog on screen shows the books again', (
      tester,
    ) async {
      await boot(tester, catalogs: const ['Home']);
      await tester.tap(row('Home'));
      await tester.pumpAndSettle();
      expect(entry('b0'), findsOneWidget);

      await tester.tap(
        find.byKey(Key('catalog-menu-${await _idOf(tester, 'Home')}')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('catalog-remove')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('catalog-remove-confirm')));
      await pumpUntil(tester, () => row('Home').evaluate().isEmpty);
      expect(entry('b0'), findsNothing);
      expect(
        find.byKey(const PageStorageKey<String>('shelf-library-page')),
        findsOneWidget,
      );
      expect(tester.widget<ColumnRow>(row(AppStrings.shelfAll)).selected, true);
    });

    testWidgets('Remove cancelled leaves it', (tester) async {
      await boot(tester, catalogs: const ['Home']);
      await tester.tap(
        find.byKey(Key('catalog-menu-${await _idOf(tester, 'Home')}')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('catalog-remove')));
      await tester.pumpAndSettle();
      await tester.tap(find.text(AppStrings.actionCancel));
      await tester.pumpAndSettle();
      expect(row('Home'), findsOneWidget);
    });
  });

  group('the list follows the library', () {
    testWidgets("a sync that brings another device's catalog shows it", (
      tester,
    ) async {
      await boot(tester, catalogs: const ['Home']);
      expect(row('Kavita'), findsNothing);

      // Another device added a catalog; the sync wrote the file and the
      // library read it again.
      await tester.runAsync(() async {
        final other = CatalogService(
          libraryPath: fx.dir.path,
          config: LibraryConfigRepo(fx.dir.path),
          secrets: FakeCatalogSecretStore(),
        );
        await other.add(_found('Kavita'), name: 'Kavita');
        await fx.repo.reload();
      });
      await tester.pumpAndSettle();
      expect(row('Kavita'), findsOneWidget);
      expect(row('Home'), findsOneWidget);
    });

    testWidgets("another library has its own list, never the old one's", (
      tester,
    ) async {
      await boot(tester, catalogs: const ['Home']);
      final other = (await tester.runAsync(ShelfFixture.open))!;
      addTearDown(() => tester.runAsync(other.dispose));
      await tester.runAsync(() => other.addCatalog('Elsewhere'));

      // The session opens the other library: its settings, its catalogs.
      fx.session.catalogs = other.service;
      fx.session.notify();
      await realTurn(tester);
      expect(row('Elsewhere'), findsOneWidget);
      expect(row('Home'), findsNothing);

      fx.session.catalogs = null;
      fx.session.notify();
      await realTurn(tester);
      expect(row('Elsewhere'), findsNothing);
      expect(find.byKey(const Key('shelf-no-catalogs')), findsOneWidget);
    });
  });

  group('on the narrowest phone, with large text', () {
    testWidgets('the page, the button and the catalogs page do not overflow', (
      tester,
    ) async {
      reading = [
        _read(
          'A very long file name that goes on and on across lines.epub',
          .5,
        ),
      ];
      await boot(tester, size: const Size(320, 640), textScale: 2);
      expect(tester.takeException(), isNull);

      await tester.tap(find.byKey(const Key('shelf-catalogs')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(tile('Home'), findsOneWidget);
    });

    testWidgets('the column of a tablet does not overflow either', (
      tester,
    ) async {
      await boot(tester, textScale: 2);
      expect(tester.takeException(), isNull);
    });
  });
}

Finder entry(String id) => find.byKey(Key('catalog-entry-$id'));

Future<String> _idOf(WidgetTester tester, String name) async {
  // The tile's key carries the id; read it off the tile.
  final tile = find.widgetWithText(ColumnRow, name).evaluate().single.widget;
  final key = tile.key! as ValueKey<String>;
  return key.value.substring('catalog-'.length);
}

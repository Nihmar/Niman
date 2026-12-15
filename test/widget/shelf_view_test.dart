// #1523: the Shelf — its column beside the page on a desktop and a tablet in
// landscape, a Catalogs button heading the page on a phone and a tablet held
// upright; the Reading row; the catalogs added, changed, removed and
// followed (the switch, the library, a sync); and the first catalog offering
// the tab it can be reached from.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/settings/features.dart';
import 'package:niman/src/core/settings/library_config_repo.dart';
import 'package:niman/src/core/settings/library_features.dart';
import 'package:niman/src/opds/catalog/catalog_address.dart';
import 'package:niman/src/opds/catalog/catalog_probe_result.dart';
import 'package:niman/src/opds/catalog/catalog_service.dart';
import 'package:niman/src/shelf/grid/shelf_filter.dart';
import 'package:niman/src/shelf/grid/shelf_item.dart';
import 'package:niman/src/shelf/grid/shelf_read_state.dart';
import 'package:niman/src/ui/shelf/catalog_downloads.dart';
import 'package:niman/src/ui/shelf/catalog_row_state.dart';
import 'package:niman/src/ui/shelf/grid/shelf_grid_controller.dart';
import 'package:niman/src/ui/shelf/shelf_view.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:path/path.dart' as p;

import '../fakes/fake_catalog_downloads.dart';
import '../fakes/fake_catalog_feeds.dart';
import '../fakes/fake_catalog_probe.dart';
import '../fakes/fake_catalog_secret_store.dart';
import '../fakes/fake_shelf_grid_source.dart';
import '../fakes/shelf_fixture.dart';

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
    ShelfHeaderBuilder? headerBuilder,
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
          body: ShelfView(
            session: fx.session,
            openFile: opened.add,
            opener: (catalog, access) => feeds,
            probe: probe.call,
            grid: () async => gridSource ??= FakeShelfGridSource(reading),
            headerBuilder: headerBuilder,
            downloads: downloads,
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

  Finder tile(String name) => find.widgetWithText(ListTile, name);

  group('a desktop and a tablet in landscape: the column', () {
    for (final (name, size, variant) in [
      ('desktop', _desktop, _windows),
      ('tablet', _landscape, null),
    ]) {
      testWidgets(
        'on a $name: In the library, the catalogs and Add catalog',
        (tester) async {
          await boot(tester, size: size);
          expect(find.byKey(const Key('shelf-column')), findsOneWidget);
          expect(find.byKey(const Key('shelf-catalogs-button')), findsNothing);
          expect(tile(AppStrings.shelfInLibrary), findsOneWidget);
          expect(find.text(AppStrings.shelfCatalogs), findsOneWidget);
          expect(tile('Home'), findsOneWidget);
          expect(tile('Comics'), findsOneWidget);
          expect(find.byKey(const Key('shelf-add-catalog')), findsOneWidget);

          // The library's page is the first.
          expect(
            tester.widget<ListTile>(tile(AppStrings.shelfInLibrary)).selected,
            isTrue,
          );
          expect(
            find.byKey(const PageStorageKey<String>('shelf-library-page')),
            findsOneWidget,
          );
          expect(find.byKey(const Key('shelf-grid-heading')), findsOneWidget);
        },
        variant: variant ?? TargetPlatformVariant.only(TargetPlatform.android),
      );
    }

    testWidgets('a catalog opens in the page beside the column', (
      tester,
    ) async {
      await boot(tester);
      await tester.tap(tile('Home'));
      await tester.pumpAndSettle();
      expect(tester.widget<ListTile>(tile('Home')).selected, isTrue);
      expect(
        find.byKey(const PageStorageKey<String>('shelf-library-page')),
        findsNothing,
      );
      expect(entry('b0'), findsOneWidget);
      expect(find.byKey(const Key('shelf-column')), findsOneWidget);

      await tester.tap(tile(AppStrings.shelfInLibrary));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const PageStorageKey<String>('shelf-library-page')),
        findsOneWidget,
      );
    });

    testWidgets("the tablet keeps a thumb's targets in the column", (
      tester,
    ) async {
      await boot(tester);
      for (final name in ['Home', AppStrings.shelfInLibrary]) {
        expect(
          tester.getSize(tile(name)).height,
          greaterThanOrEqualTo(kMinInteractiveDimension),
        );
      }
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
        expect(find.byKey(const Key('shelf-catalogs-button')), findsOneWidget);
        expect(find.text(AppStrings.shelfCatalogs), findsOneWidget);
      });
    }

    testWidgets('the button opens the catalogs, and a catalog its page', (
      tester,
    ) async {
      await boot(tester, size: _phone);
      await tester.tap(find.byKey(const Key('shelf-catalogs-button')));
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
      await tester.tap(find.byKey(const Key('shelf-catalogs-button')));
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
      await tester.tap(find.byKey(const Key('shelf-catalogs-button')));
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
      await tester.tap(find.byKey(const Key('shelf-catalogs-button')));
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
      await tester.tap(find.byKey(const Key('shelf-catalogs-button')));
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
    testWidgets('keeps its filter, books and place across a catalog', (
      tester,
    ) async {
      ShelfGridController? grid;
      reading = [
        for (var i = 0; i < 120; i++)
          fakeShelfItem(i, state: ShelfReadState.unread),
      ];
      await boot(
        tester,
        headerBuilder: (context, controller) {
          grid = controller;
          return null;
        },
      );
      expect(grid!.items, hasLength(60));
      grid!.filter = const ShelfFilter(text: 'Book 0');
      await tester.pumpAndSettle();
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
      final items = grid!.items;

      await tester.tap(tile('Home'));
      await tester.pumpAndSettle();
      expect(find.byType(CustomScrollView), findsNothing);
      await tester.tap(tile(AppStrings.shelfInLibrary));
      await tester.pumpAndSettle();

      expect(grid!.filter.text, 'Book 0');
      expect(grid!.items, items);
      expect(offset(), before);
    });

    testWidgets('is made with the view and gone with it', (tester) async {
      ShelfGridController? grid;
      await boot(
        tester,
        headerBuilder: (context, controller) {
          grid = controller;
          return null;
        },
      );
      await tester.pumpWidget(const SizedBox());
      expect(() => grid!.addListener(() {}), throwsFlutterError);
    });

    testWidgets('a header is above the Catalogs button\'s place', (
      tester,
    ) async {
      await boot(
        tester,
        size: _phone,
        headerBuilder: (context, controller) =>
            const SizedBox(height: 30, key: Key('my-header')),
      );
      final button = tester.getTopLeft(
        find.byKey(const Key('shelf-catalogs-button')),
      );
      final mine = tester.getTopLeft(find.byKey(const Key('my-header')));
      expect(mine.dy, greaterThan(button.dy));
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

    testWidgets('off, the column keeps only the library', (tester) async {
      await boot(tester);
      fx.session.features.value = off();
      await tester.pumpAndSettle();
      expect(tile(AppStrings.shelfInLibrary), findsOneWidget);
      expect(find.text(AppStrings.shelfCatalogs), findsNothing);
      expect(tile('Home'), findsNothing);
      expect(find.byKey(const Key('shelf-add-catalog')), findsNothing);

      fx.session.features.value = const Features();
      await tester.pumpAndSettle();
      expect(tile('Home'), findsOneWidget);
    });

    testWidgets('off while a catalog is open, the page falls back', (
      tester,
    ) async {
      await boot(tester);
      await tester.tap(tile('Home'));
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
      expect(find.byKey(const Key('shelf-catalogs-button')), findsNothing);
      expect(
        find.byKey(const PageStorageKey<String>('shelf-library-page')),
        findsOneWidget,
      );
    });

    testWidgets('off, a catalog page that is open closes', (tester) async {
      await boot(tester, size: _phone);
      await tester.tap(find.byKey(const Key('shelf-catalogs-button')));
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
    testWidgets('Add catalog adds, selects, and offers the Shelf once', (
      tester,
    ) async {
      await boot(tester, catalogs: const []);
      expect(find.byKey(const Key('shelf-no-catalogs')), findsOneWidget);

      await tester.tap(find.byKey(const Key('shelf-add-catalog')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('catalog-address')),
        'https://books.test/opds',
      );
      await tester.tap(find.byKey(const Key('catalog-submit')));
      await pumpUntil(tester, () => tile('calibre-web').evaluate().isNotEmpty);

      expect(tile('calibre-web'), findsOneWidget);
      expect(tester.widget<ListTile>(tile('calibre-web')).selected, isTrue);
      expect(find.byKey(const Key('shelf-offer')), findsOneWidget);
      expect(find.text(AppStrings.shelfOfferBody), findsOneWidget);

      // Placed, hidden, until Show.
      var layout = (await fx.session.navigation).library!;
      expect(layout.order, contains('shelf'));
      expect(layout.hidden, contains('shelf'));
      await tester.tap(find.byKey(const Key('shelf-offer-show')));
      await tester.pumpAndSettle();
      layout = (await fx.session.navigation).library!;
      expect(layout.hidden, isNot(contains('shelf')));
    });

    testWidgets('a second catalog offers nothing again', (tester) async {
      await boot(tester, catalogs: const ['Home']);
      await tester.tap(find.byKey(const Key('shelf-add-catalog')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('catalog-address')),
        'https://books.test/opds',
      );
      await tester.tap(find.byKey(const Key('catalog-submit')));
      await pumpUntil(tester, () => tile('calibre-web').evaluate().isNotEmpty);
      expect(find.byKey(const Key('shelf-offer')), findsOneWidget);
      await tester.tap(find.byKey(const Key('shelf-offer-show')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('shelf-add-catalog')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('catalog-address')),
        'https://more.test/opds',
      );
      await tester.tap(find.byKey(const Key('catalog-submit')));
      await pumpUntil(tester, () => tile('calibre-web').evaluate().isNotEmpty);
      expect(find.byKey(const Key('shelf-offer')), findsNothing);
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
      await pumpUntil(tester, () => tile('Mine').evaluate().isNotEmpty);
      expect(tile('Mine'), findsOneWidget);
      expect(tile('Home'), findsNothing);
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
        () => tile('Home').evaluate().isEmpty && fx.secrets.secrets.isEmpty,
      );
      expect(tile('Home'), findsNothing);
      expect(fx.secrets.secrets, isEmpty);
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
      expect(tile('Home'), findsOneWidget);
    });
  });

  group('the list follows the library', () {
    testWidgets("a sync that brings another device's catalog shows it", (
      tester,
    ) async {
      await boot(tester, catalogs: const ['Home']);
      expect(tile('Kavita'), findsNothing);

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
      expect(tile('Kavita'), findsOneWidget);
      expect(tile('Home'), findsOneWidget);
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
      expect(tile('Elsewhere'), findsOneWidget);
      expect(tile('Home'), findsNothing);

      fx.session.catalogs = null;
      fx.session.notify();
      await realTurn(tester);
      expect(tile('Elsewhere'), findsNothing);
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

      await tester.tap(find.byKey(const Key('shelf-catalogs-button')));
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
  final tile = find.widgetWithText(ListTile, name).evaluate().single.widget;
  final key = tile.key! as ValueKey<String>;
  return key.value.substring('catalog-'.length);
}

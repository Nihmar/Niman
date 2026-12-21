// #1521: browsing a catalog - the trail and Back, the search the catalog may
// not offer, the server's facets, the next page as the list scrolls, a book's
// row and page (DRM, a format Niman cannot open, a download that is not wired
// yet), and what a feed that fails says and offers.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/opds/catalog/catalog.dart';
import 'package:niman/src/opds/catalog/catalog_access.dart';
import 'package:niman/src/opds/catalog/catalog_probe_result.dart';
import 'package:niman/src/opds/opds_drm.dart';
import 'package:niman/src/opds/opds_facet.dart';
import 'package:niman/src/opds/opds_facet_group.dart';
import 'package:niman/src/opds/opds_failure.dart';
import 'package:niman/src/opds/opds_format.dart';
import 'package:niman/src/opds/opds_page_stream.dart';
import 'package:niman/src/ui/shelf/catalog_actions.dart';
import 'package:niman/src/ui/shelf/catalog_browser.dart';
import 'package:niman/src/ui/shelf/catalog_format_list.dart';
import 'package:niman/src/ui/shelf/catalog_in_library_control.dart';
import 'package:niman/src/ui/shelf/catalog_row_state.dart';
import 'package:niman/src/ui/shelf/catalog_thumbnail.dart';
import 'package:niman/src/ui/shelf/shelf_catalogs.dart';
import 'package:niman/src/ui/shelf/shelf_routes.dart';
import 'package:niman/src/ui/strings.dart';

import '../fakes/fake_catalog_downloads.dart';
import '../fakes/fake_catalog_feeds.dart';
import '../fakes/fake_catalog_probe.dart';
import '../fakes/shelf_fixture.dart';

Uri _u(String path) => Uri.parse('https://books.test$path');

const _desktop = Size(1400, 900);
const _tablet = Size(1194, 834);
const _phone = Size(400, 800);

/// A mouse and keyboard: the book's page takes the list's place.
final _desktopVariant = TargetPlatformVariant.only(TargetPlatform.windows);

void main() {
  late ShelfFixture fx;
  late Catalog catalog;
  late FakeCatalogFeeds feeds;
  late FakeCatalogProbe probe;
  late List<CatalogAccess> opened;
  late List<Catalog> openedFor;
  final routes = ShelfRoutes();

  setUp(() {
    probe = FakeCatalogProbe();
    opened = [];
    openedFor = [];
    feeds = FakeCatalogFeeds(
      catalogFeed(
        '/opds',
        title: 'Home',
        searchable: true,
        entries: [
          catalogFolder('/opds/authors', 'Authors'),
          catalogBook('b0', 'Zeno'),
        ],
        facets: [
          OpdsFacetGroup(
            name: 'Sort',
            facets: [
              OpdsFacet(
                title: 'Title',
                url: _u('/opds?sort=title'),
                isActive: true,
              ),
              OpdsFacet(title: 'Newest', url: _u('/opds?sort=new')),
            ],
          ),
        ],
      ),
    );
    feeds.answers[_u('/opds/authors')] = catalogFeed(
      '/opds/authors',
      title: 'Authors',
      entries: [catalogFolder('/opds/svevo', 'Italo Svevo')],
    );
    feeds.answers[_u('/opds/svevo')] = catalogFeed(
      '/opds/svevo',
      entries: [
        catalogBook(
          'senilita',
          'Senilita',
          summary: 'A clerk and his love in Trieste.',
          formats: [
            catalogFormat(OpdsFormat.epub, length: 412000),
            catalogFormat(OpdsFormat.pdf, length: 1800000),
            catalogFormat(OpdsFormat.azw3),
          ],
        ),
        catalogBook(
          'racconti',
          'Racconti',
          formats: [
            catalogFormat(OpdsFormat.epub, indirect: [OpdsDrm.adept]),
          ],
        ),
        catalogBook(
          'corto',
          'Corto viaggio',
          formats: [catalogFormat(OpdsFormat.azw3)],
        ),
      ],
    );
    feeds.answers[_u('/opds?sort=new')] = catalogFeed(
      '/opds?sort=new',
      entries: [catalogBook('new1', 'Newest book')],
    );
  });

  late CatalogActions actions;
  late ({FakeCatalogDownloads downloads, double scale, bool pushed}) shown;

  /// The browser of [of], as the page draws it; drawn again with another
  /// catalog it is the same page after an edit.
  Future<void> render(WidgetTester tester, Catalog of) => tester.pumpWidget(
    MaterialApp(
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(shown.scale)),
        child: child!,
      ),
      home: Scaffold(
        body: CatalogBrowser(
          catalog: of,
          actions: actions,
          opener: (catalog, access) {
            opened.add(access);
            openedFor.add(catalog);
            return feeds;
          },
          downloads: shown.downloads,
          routes: routes,
          thumbnail: placeholderThumbnail,
          pushed: shown.pushed,
        ),
      ),
    ),
  );

  Future<void> boot(
    WidgetTester tester, {
    Size size = _desktop,
    double textScale = 1,
    String user = '',
    String? password,
    FakeCatalogDownloads? downloads,
    bool pushed = false,
    bool settle = true,
    Future<void>? gate,
  }) async {
    fx = (await tester.runAsync(ShelfFixture.open))!;
    addTearDown(() => tester.runAsync(fx.dispose));
    catalog = (await tester.runAsync(
      () => fx.addCatalog('Home', user: user, password: password),
    ))!;
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    fx.secrets.gate = gate;
    final catalogs = ShelfCatalogs(fx.session);
    addTearDown(catalogs.dispose);
    actions = CatalogActions(catalogs: catalogs, probe: probe.call);
    shown = (
      downloads: downloads ?? FakeCatalogDownloads(),
      scale: textScale,
      pushed: pushed,
    );
    await render(tester, catalog);
    // A catalog waiting for its password has a spinner behind the dialog,
    // which never settles: a few frames are what it takes to show it.
    if (settle) {
      await tester.pumpAndSettle();
    } else {
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }
  }

  Finder crumb(int i) => find.byKey(Key('catalog-crumb-$i'));
  Finder entry(String id) => find.byKey(Key('catalog-entry-$id'));
  Finder folder(String path) => find.byKey(Key('catalog-folder-folder:$path'));

  Future<void> walkToSvevo(WidgetTester tester) async {
    await tester.tap(folder('/opds/authors'));
    await tester.pumpAndSettle();
    await tester.tap(folder('/opds/svevo'));
    await tester.pumpAndSettle();
  }

  /// What follows a dialog that changes what the device keeps: the dialog
  /// goes, then the settings finish writing — the real event, awaited — and
  /// the screen takes the change up.
  Future<void> writesDone(WidgetTester tester) async {
    await tester.pump(const Duration(milliseconds: 300));
    await tester.runAsync(fx.settled);
    await tester.pumpAndSettle();
  }

  bool enabled(WidgetTester tester, Finder finder) =>
      tester.widget<ButtonStyleButton>(finder).enabled;

  Finder inRow(String id, Finder what) =>
      find.descendant(of: entry(id), matching: what);

  group('the trail', () {
    testWidgets('shows the feeds walked, and Back goes up one', (tester) async {
      await boot(tester);
      expect(crumb(0), findsOneWidget);
      expect(
        tester
            .widget<IconButton>(find.byKey(const Key('catalog-back')))
            .onPressed,
        isNull,
        reason: 'the root has no way up',
      );

      await walkToSvevo(tester);
      expect(crumb(2), findsOneWidget);
      expect(tester.widget<Text>(crumb(2)).data, 'Italo Svevo');

      await tester.tap(find.byKey(const Key('catalog-back')));
      await tester.pumpAndSettle();
      expect(crumb(2), findsNothing);
      expect(folder('/opds/svevo'), findsOneWidget);

      // A step of the trail goes up to it.
      await tester.tap(folder('/opds/svevo'));
      await tester.pumpAndSettle();
      await tester.tap(crumb(0));
      await tester.pumpAndSettle();
      expect(crumb(1), findsNothing);
      expect(folder('/opds/authors'), findsOneWidget);
    }, variant: _desktopVariant);

    testWidgets('a feed being read shows it, and an empty one says so', (
      tester,
    ) async {
      await boot(tester);
      feeds.hold(_u('/opds/authors'));
      await tester.tap(folder('/opds/authors'));
      await tester.pump();
      expect(find.byKey(const Key('catalog-loading')), findsOneWidget);

      feeds.release(_u('/opds/authors'), catalogFeed('/opds/authors'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('catalog-loading')), findsNothing);
      expect(find.byKey(const Key('catalog-empty')), findsOneWidget);
    });
  });

  group('search and facets', () {
    testWidgets('the search runs where the catalog offers it', (tester) async {
      feeds.searches['svevo'] = catalogFeed(
        '/s',
        entries: [catalogBook('found', 'Una vita')],
      );
      await boot(tester);
      await tester.enterText(find.byKey(const Key('catalog-search')), 'svevo');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();

      expect(feeds.searched, ['svevo']);
      expect(entry('found'), findsOneWidget);
      expect(crumb(1), findsOneWidget);
    });

    testWidgets(
      'the field keeps its place, disabled, where there is no search',
      (tester) async {
        feeds = FakeCatalogFeeds(catalogFeed('/opds', title: 'Home'));
        await boot(tester);
        final field = tester.widget<TextField>(
          find.byKey(const Key('catalog-search')),
        );
        expect(field.enabled, isFalse);
      },
    );

    testWidgets('the facets are chips, and a chip narrows the feed', (
      tester,
    ) async {
      await boot(tester);
      final active = tester.widget<ChoiceChip>(
        find.byKey(const Key('catalog-facet-0-0')),
      );
      expect(active.selected, isTrue);

      await tester.tap(find.byKey(const Key('catalog-facet-0-1')));
      await tester.pumpAndSettle();
      expect(entry('new1'), findsOneWidget);
      expect(crumb(1), findsNothing, reason: 'a facet is not a step');
    });
  });

  group('the next page', () {
    testWidgets('is read as the list scrolls to its end, once', (tester) async {
      feeds = FakeCatalogFeeds(
        catalogFeed(
          '/opds',
          title: 'Home',
          next: '/opds?page=2',
          entries: [for (var i = 0; i < 30; i++) catalogBook('b$i', 'Book $i')],
        ),
      );
      feeds.answers[_u('/opds?page=2')] = catalogFeed(
        '/opds?page=2',
        entries: [catalogBook('last', 'The last one')],
      );
      await boot(tester, size: const Size(1400, 500));
      expect(feeds.asked, isEmpty, reason: 'not before the end is near');

      await tester.drag(
        find.byKey(const Key('catalog-entries')),
        const Offset(0, -6000),
      );
      await tester.pumpAndSettle();
      expect(feeds.asked, [_u('/opds?page=2')]);
      expect(entry('last'), findsOneWidget);
    });

    testWidgets('a page that failed says so, and Retry reads it', (
      tester,
    ) async {
      feeds = FakeCatalogFeeds(
        catalogFeed(
          '/opds',
          title: 'Home',
          next: '/opds?page=2',
          entries: [catalogBook('b0', 'Book 0')],
        ),
      );
      feeds.answers[_u('/opds?page=2')] = const OpdsNetworkFailure('down');
      await boot(tester);
      expect(find.byKey(const Key('catalog-more-failed')), findsOneWidget);
      expect(find.text(AppStrings.catalogMoreFailed), findsOneWidget);

      feeds.answers[_u('/opds?page=2')] = catalogFeed(
        '/opds?page=2',
        entries: [catalogBook('b1', 'Book 1')],
      );
      await tester.tap(find.byKey(const Key('catalog-more-retry')));
      await tester.pumpAndSettle();
      expect(entry('b1'), findsOneWidget);
      expect(find.byKey(const Key('catalog-more-failed')), findsNothing);
    });
  });

  group("a book's row", () {
    testWidgets('Protected by DRM says why and cannot be downloaded', (
      tester,
    ) async {
      await boot(tester);
      await walkToSvevo(tester);
      expect(
        inRow('racconti', find.byKey(const Key('catalog-drm'))),
        findsOneWidget,
      );
      expect(find.text(AppStrings.catalogStateDrm), findsWidgets);
      expect(
        enabled(
          tester,
          inRow('racconti', find.byKey(const Key('catalog-download'))),
        ),
        isFalse,
      );
    });

    testWidgets('a format Niman cannot open says so', (tester) async {
      await boot(tester);
      await walkToSvevo(tester);
      expect(
        inRow('corto', find.byKey(const Key('catalog-no-format'))),
        findsOneWidget,
      );
      expect(
        enabled(
          tester,
          inRow('corto', find.byKey(const Key('catalog-download'))),
        ),
        isFalse,
      );
    });

    testWidgets('Download is there and disabled until the engine is wired', (
      tester,
    ) async {
      await boot(tester);
      await walkToSvevo(tester);
      final download = inRow(
        'senilita',
        find.byKey(const Key('catalog-download')),
      );
      expect(download, findsOneWidget);
      expect(enabled(tester, download), isFalse);
      expect(find.text('Senilita'), findsOneWidget);
      expect(find.text('Italo Svevo'), findsWidgets);
      expect(find.text('EPUB, PDF, AZW3'), findsOneWidget);
    });

    testWidgets(
      'what the engine says about a book shows, and what it offers works',
      (tester) async {
        final downloads = FakeCatalogDownloads();
        await boot(tester, downloads: downloads);
        await walkToSvevo(tester);
        final started = <String>[];
        downloads
          ..states['senilita'] = const CatalogInLibrary('Libri/Senilita.epub')
          ..states['racconti'] = const CatalogDownloading(0.42)
          ..onDownload = ((catalog, entry, format) => started.add(entry.id))
          ..changed();
        await tester.pumpAndSettle();
        expect(
          inRow('senilita', find.byKey(const Key('catalog-in-library'))),
          findsOneWidget,
        );
        // The check, the words and Open are one control.
        final control = inRow('senilita', find.byType(CatalogInLibraryControl));
        expect(control, findsOneWidget);
        for (final part in [
          find.byIcon(Icons.check_circle_outline),
          find.byKey(const Key('catalog-in-library')),
          find.byKey(const Key('catalog-read')),
        ]) {
          expect(find.descendant(of: control, matching: part), findsOneWidget);
        }
        expect(
          inRow('racconti', find.text(AppStrings.catalogDownloading('42'))),
          findsOneWidget,
        );
        expect(
          inRow('racconti', find.byKey(const Key('catalog-cancel-download'))),
          findsOneWidget,
        );

        await tester.tap(
          inRow('corto', find.byKey(const Key('catalog-download'))),
        );
        expect(started, isEmpty, reason: 'it opens no format Niman reads');
      },
    );
  });

  group("a book's page", () {
    Future<void> open(WidgetTester tester) async {
      await boot(tester);
      await walkToSvevo(tester);
      await tester.tap(entry('senilita'));
      await tester.pumpAndSettle();
    }

    testWidgets("on a desktop takes the list's place, one step down", (
      tester,
    ) async {
      await open(tester);
      expect(find.byKey(const Key('catalog-book-page')), findsOneWidget);
      expect(entry('racconti'), findsNothing);
      expect(crumb(3), findsOneWidget);
      expect(find.byKey(const Key('catalog-book-origin')), findsOneWidget);
      expect(find.text(AppStrings.catalogFromCatalog('Home')), findsOneWidget);
      expect(find.byKey(const Key('catalog-book-summary')), findsOneWidget);

      await tester.tap(find.byKey(const Key('catalog-back')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('catalog-book-page')), findsNothing);
      expect(entry('racconti'), findsOneWidget);
    }, variant: _desktopVariant);

    testWidgets(
      'lists the formats, EPUB chosen and one Niman cannot open disabled',
      (tester) async {
        await open(tester);
        Icon iconOf(int i) => tester.widget<Icon>(
          find.descendant(
            of: find.byKey(Key('catalog-format-$i')),
            matching: find.byType(Icon),
          ),
        );
        expect(iconOf(0).icon, Icons.radio_button_checked);
        expect(iconOf(1).icon, Icons.radio_button_unchecked);
        expect(find.text('412 KB'), findsOneWidget);
        expect(find.text('1.8 MB'), findsOneWidget);

        await tester.tap(find.byKey(const Key('catalog-format-1')));
        await tester.pump();
        expect(iconOf(1).icon, Icons.radio_button_checked);
        expect(iconOf(0).icon, Icons.radio_button_unchecked);

        // AZW3: listed, disabled, with its reason, and it cannot be chosen.
        expect(find.text(AppStrings.catalogFormatNoOpen), findsOneWidget);
        await tester.tap(find.byKey(const Key('catalog-format-2')));
        await tester.pump();
        expect(iconOf(2).icon, Icons.radio_button_unchecked);
        expect(iconOf(1).icon, Icons.radio_button_checked);
      },
      variant: _desktopVariant,
    );

    testWidgets(
      'Download into the library is disabled while nothing can be done for it',
      (tester) async {
        await open(tester);
        expect(
          enabled(tester, find.byKey(const Key('catalog-download'))),
          isFalse,
        );
      },
      variant: _desktopVariant,
    );

    testWidgets("Download is the engine's once it answers", (tester) async {
      final downloads = FakeCatalogDownloads();
      await boot(tester, downloads: downloads);
      final started = <String>[];
      downloads.onDownload = (catalog, entry, format) => started.add(entry.id);
      await walkToSvevo(tester);
      await tester.tap(entry('senilita'));
      await tester.pumpAndSettle();
      expect(
        enabled(tester, find.byKey(const Key('catalog-download'))),
        isTrue,
      );
      await tester.tap(find.byKey(const Key('catalog-download')));
      expect(started, ['senilita']);
    }, variant: _desktopVariant);

    testWidgets('on a tablet in landscape sits beside the list', (
      tester,
    ) async {
      await boot(tester, size: _tablet);
      await walkToSvevo(tester);
      await tester.tap(entry('senilita'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('catalog-book-page')), findsOneWidget);
      expect(entry('racconti'), findsOneWidget, reason: 'the list stays');
      expect(crumb(3), findsNothing, reason: 'it is not a step');

      // Another book of the list changes the page without leaving the catalog.
      await tester.tap(entry('racconti'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('catalog-page-racconti')), findsOneWidget);
      expect(find.byKey(const Key('catalog-page-senilita')), findsNothing);
    });

    testWidgets('on a phone is pushed, and Back returns to the list', (
      tester,
    ) async {
      await boot(tester, size: _phone);
      await walkToSvevo(tester);
      await tester.tap(entry('senilita'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('catalog-book-page')), findsOneWidget);
      expect(entry('racconti'), findsNothing);

      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('catalog-book-page')), findsNothing);
      expect(entry('racconti'), findsOneWidget);
    });
  });

  group('a feed that fails', () {
    testWidgets('the catalog being out of reach offers a retry', (
      tester,
    ) async {
      feeds.rootFailure = const OpdsNetworkFailure('down');
      await boot(tester);
      expect(find.text(AppStrings.catalogUnreachable), findsOneWidget);

      feeds.rootFailure = null;
      await tester.tap(find.byKey(const Key('catalog-failure-retry')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('catalog-failure')), findsNothing);
      expect(entry('b0'), findsOneWidget);
    });

    testWidgets('a page that is not there says so', (tester) async {
      await boot(tester);
      feeds.answers[_u('/opds/authors')] = const OpdsNotFound(
        'gone',
        status: 404,
      );
      await tester.tap(folder('/opds/authors'));
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.catalogNotFound), findsOneWidget);
      expect(find.byKey(const Key('catalog-failure-auth')), findsNothing);
    });

    testWidgets(
      'a refused password asks for it again, and carries on with the new one',
      (tester) async {
        feeds.rootFailure = const OpdsAuthFailure(
          'no',
          status: 401,
          credentialsSent: true,
        );
        await boot(tester, user: 'reader', password: 'old');
        expect(find.text(AppStrings.catalogCredentialsRefused), findsOneWidget);

        feeds.rootFailure = null;
        await tester.tap(find.byKey(const Key('catalog-failure-auth')));
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byKey(const Key('catalog-password-field')),
          'new',
        );
        await tester.tap(find.byKey(const Key('catalog-password-ok')));
        await writesDone(tester);

        expect(probe.tries.single.password, 'new');
        expect(opened, hasLength(2));
        expect(opened.last.credentials?.password, 'new');
        expect(entry('b0'), findsOneWidget);
      },
    );

    testWidgets('a certificate the device cannot verify is offered for trust', (
      tester,
    ) async {
      feeds.rootFailure = const OpdsCertificateFailure(
        'self-signed',
        host: 'nas.home',
        fingerprint: 'AB:CD',
      );
      await boot(tester);
      expect(find.text(AppStrings.syncTestCertificate), findsOneWidget);
      expect(find.text('AB:CD'), findsOneWidget);

      feeds.rootFailure = null;
      await tester.tap(find.byKey(const Key('catalog-failure-trust')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('sync-trust-confirm')));
      await writesDone(tester);

      expect(opened.last.trustedFingerprint, 'AB:CD');
      expect(entry('b0'), findsOneWidget);
    });
  });

  group('the password this device lacks', () {
    testWidgets('is asked for when the catalog is opened', (tester) async {
      await boot(tester, user: 'reader', settle: false);
      expect(find.byKey(const Key('catalog-password-dialog')), findsOneWidget);
      expect(opened, isEmpty);

      await tester.enterText(
        find.byKey(const Key('catalog-password-field')),
        'pw',
      );
      await tester.tap(find.byKey(const Key('catalog-password-ok')));
      await writesDone(tester);
      expect(opened.single.credentials?.password, 'pw');
      expect(entry('b0'), findsOneWidget);
    });

    testWidgets('a password the catalog refuses keeps the dialog open', (
      tester,
    ) async {
      probe.answer = (a, user, password, trusted) =>
          CatalogCredentialsRefused(address: a);
      await boot(tester, user: 'reader', settle: false);
      await tester.enterText(
        find.byKey(const Key('catalog-password-field')),
        'bad',
      );
      await tester.tap(find.byKey(const Key('catalog-password-ok')));
      // The spinner behind the dialog never settles: frames, not a wait.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byKey(const Key('catalog-password-dialog')), findsOneWidget);
      expect(find.text(AppStrings.catalogCredentialsRefused), findsOneWidget);
      expect(opened, isEmpty);
    });

    testWidgets('cancelled, the catalog waits for it', (tester) async {
      await boot(tester, user: 'reader', settle: false);
      await tester.tap(find.byKey(const Key('catalog-password-cancel')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('catalog-denied')), findsOneWidget);
      expect(opened, isEmpty);

      await tester.tap(find.byKey(const Key('catalog-enter-password')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('catalog-password-dialog')), findsOneWidget);
    });
  });

  group('a catalog edited while it is being opened', () {
    testWidgets('never has the old account sent to the new address', (
      tester,
    ) async {
      final gate = Completer<void>();
      await boot(
        tester,
        user: 'reader',
        password: 'old-password',
        settle: false,
        gate: gate.future,
      );
      expect(opened, isEmpty, reason: 'the device has not answered yet');

      // The address moves to another server while the account is read.
      await render(
        tester,
        catalog.copyWith(url: 'https://elsewhere.test/opds'),
      );
      gate.complete();
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }

      // The password was for the old server: this one asks for its own, and
      // nothing was opened with the old one.
      expect(opened, isEmpty);
      expect(find.byKey(const Key('catalog-password-dialog')), findsOneWidget);
    });

    testWidgets('opens once, for the catalog as it is now', (tester) async {
      final gate = Completer<void>();
      await boot(
        tester,
        user: 'reader',
        password: 'pw',
        settle: false,
        gate: gate.future,
      );
      await render(tester, catalog.copyWith(name: 'Renamed'));
      gate.complete();
      await tester.pumpAndSettle();

      expect(opened, hasLength(1), reason: 'the loser opened nothing');
      expect(openedFor.single.name, 'Renamed');
      expect(opened.single.credentials?.password, 'pw');
      expect(entry('b0'), findsOneWidget);
      expect(feeds.closed, isFalse);
    });

    testWidgets('a password asked for before the edit does not reopen the old '
        'catalog', (tester) async {
      feeds.rootFailure = const OpdsAuthFailure(
        'no',
        status: 401,
        credentialsSent: true,
      );
      await boot(tester, user: 'reader', password: 'old');
      final before = opened.length;

      feeds.rootFailure = null;
      await tester.tap(find.byKey(const Key('catalog-failure-auth')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('catalog-password-field')),
        'new',
      );
      await tester.tap(find.byKey(const Key('catalog-password-ok')));
      // The catalog is edited while the password is being kept.
      await tester.pump(const Duration(milliseconds: 300));
      await render(tester, catalog.copyWith(name: 'Renamed'));
      await writesDone(tester);

      // Whatever opened after the edit opened the edited catalog.
      expect(opened.length, greaterThan(before));
      expect(openedFor.skip(before).every((c) => c.name == 'Renamed'), isTrue);
    });
  });

  group('the format a row downloads', () {
    testWidgets('is the one the page chooses first, EPUB before a PDF listed '
        'earlier', (tester) async {
      feeds.answers[_u('/opds/authors')] = catalogFeed(
        '/opds/authors',
        entries: [
          catalogBook(
            'both',
            'Both',
            formats: [
              catalogFormat(OpdsFormat.pdf),
              catalogFormat(OpdsFormat.epub),
            ],
          ),
        ],
      );
      final downloads = FakeCatalogDownloads();
      final chosen = <OpdsFormat>[];
      downloads.onDownload = (catalog, entry, format) =>
          chosen.add(format.format);
      await boot(tester, downloads: downloads);
      await tester.tap(folder('/opds/authors'));
      await tester.pumpAndSettle();

      await tester.tap(
        inRow('both', find.byKey(const Key('catalog-download'))),
      );
      expect(chosen, [OpdsFormat.epub]);
    });

    testWidgets('and the page, preselected, is the same one', (tester) async {
      final both = catalogBook(
        'both',
        'Both',
        formats: [
          catalogFormat(OpdsFormat.pdf),
          catalogFormat(OpdsFormat.epub),
        ],
      );
      final index = CatalogFormatList.preselected(both.acquisitions);
      expect(both.acquisitions[index!].format, OpdsFormat.epub);
      expect(
        CatalogFormatList.preselectedOf(both),
        same(both.acquisitions[index]),
      );
    });
  });

  group('on the narrowest phone, with large text', () {
    testWidgets('the trail, the rows and the page do not overflow', (
      tester,
    ) async {
      feeds.answers[_u('/opds/svevo')] = catalogFeed(
        '/opds/svevo',
        entries: [
          catalogBook(
            'long',
            'A very long title that goes on and on across several lines',
            authors: ['An author with a rather long name', 'Another one'],
            summary: 'A summary. ' * 30,
            formats: [
              catalogFormat(OpdsFormat.epub, indirect: [OpdsDrm.adept]),
              catalogFormat(OpdsFormat.azw3),
            ],
          ),
          catalogBook('ok', 'Short'),
        ],
      );
      await boot(tester, size: const Size(320, 640), textScale: 2);
      await walkToSvevo(tester);
      expect(tester.takeException(), isNull);
      expect(entry('long'), findsOneWidget);

      await tester.tap(entry('long'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byKey(const Key('catalog-book-page')), findsOneWidget);
    });
  });
  testWidgets('a book in the library keeps its control within a narrow row', (
    tester,
  ) async {
    final downloads = FakeCatalogDownloads();
    await boot(
      tester,
      size: const Size(320, 640),
      textScale: 2,
      downloads: downloads,
    );
    await walkToSvevo(tester);
    downloads
      ..states['senilita'] = const CatalogInLibrary('Libri/Senilita.epub')
      ..changed();
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byType(CatalogInLibraryControl), findsOneWidget);
  });

  group('a comic the catalog serves page by page (#1526)', () {
    OpdsPageStream pages() => OpdsPageTemplate(
      template: '/pages/{pageNumber}',
      base: _u('/opds'),
      count: 12,
    );

    void serve() {
      feeds.answers[_u('/opds/svevo')] = catalogFeed(
        '/opds/svevo',
        entries: [
          // Only pages: no file to download.
          catalogBook(
            'pages',
            'Only pages',
            formats: const [],
            pageStream: pages(),
          ),
          // A file and its pages.
          catalogBook('both', 'File and pages', pageStream: pages()),
          // A file only.
          catalogBook('file', 'File only'),
        ],
      );
    }

    testWidgets('with no file is readable, not a book with no format', (
      tester,
    ) async {
      serve();
      final downloads = FakeCatalogDownloads();
      final read = <String>[];
      downloads.readOnlines['pages'] = () => read.add('pages');
      await boot(tester, downloads: downloads);
      await walkToSvevo(tester);
      expect(
        inRow('pages', find.byKey(const Key('catalog-read-online'))),
        findsOneWidget,
      );
      expect(
        inRow('pages', find.byKey(const Key('catalog-no-format'))),
        findsNothing,
      );
      expect(
        inRow('pages', find.byKey(const Key('catalog-download'))),
        findsNothing,
      );
      await tester.tap(
        inRow('pages', find.byKey(const Key('catalog-read-online'))),
      );
      expect(read, ['pages']);
    });

    testWidgets('with a file keeps Download on its row, and has both on its '
        'page', (tester) async {
      serve();
      final downloads = FakeCatalogDownloads();
      final read = <String>[];
      downloads.readOnlines['both'] = () => read.add('both');
      await boot(tester, downloads: downloads);
      await walkToSvevo(tester);
      expect(
        inRow('both', find.byKey(const Key('catalog-download'))),
        findsOneWidget,
      );
      expect(
        inRow('both', find.byKey(const Key('catalog-read-online'))),
        findsNothing,
      );
      await tester.tap(entry('both'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('catalog-download')), findsOneWidget);
      await tester.tap(find.byKey(const Key('catalog-read-online')));
      expect(read, ['both']);
    }, variant: _desktopVariant);

    testWidgets('on its page with no file there is no list of formats and no '
        'Download', (tester) async {
      serve();
      final downloads = FakeCatalogDownloads();
      downloads.readOnlines['pages'] = () {};
      await boot(tester, downloads: downloads);
      await walkToSvevo(tester);
      await tester.tap(entry('pages'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('catalog-read-online')), findsOneWidget);
      expect(find.byKey(const Key('catalog-download')), findsNothing);
      expect(find.text(AppStrings.catalogFormats), findsNothing);
    }, variant: _desktopVariant);

    testWidgets('is disabled while nothing can be done for it', (tester) async {
      serve();
      await boot(tester);
      await walkToSvevo(tester);
      expect(
        enabled(
          tester,
          inRow('pages', find.byKey(const Key('catalog-read-online'))),
        ),
        isFalse,
      );
    });

    testWidgets('on a phone fits its row and its page', (tester) async {
      serve();
      final downloads = FakeCatalogDownloads();
      downloads.readOnlines['both'] = () {};
      await boot(tester, size: const Size(360, 640), downloads: downloads);
      await walkToSvevo(tester);
      expect(tester.takeException(), isNull);
      await tester.tap(entry('both'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byKey(const Key('catalog-read-online')), findsOneWidget);
      expect(find.byKey(const Key('catalog-download')), findsOneWidget);
    });
  });
}

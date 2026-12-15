// #1523: the Shelf in the shell — hidden until a catalog offers it, reached
// by its key while hidden, a destination of the rail and of the phone's bar
// once shown, and gone with the readers; and in Settings, the way to the
// first catalog that needs no Shelf.
import 'dart:async';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/app.dart';
import 'package:niman/src/core/name_sort_key.dart';
import 'package:niman/src/core/settings/features.dart';
import 'package:niman/src/core/settings/library_config_repo.dart';
import 'package:niman/src/core/settings/library_features.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/library/library_state.dart';
import 'package:niman/src/opds/catalog/catalog.dart';
import 'package:niman/src/opds/catalog/catalog_service.dart';
import 'package:niman/src/opds/library_books.dart';
import 'package:niman/src/shelf/grid/shelf_filter.dart';
import 'package:niman/src/shelf/library_shelf.dart';
import 'package:niman/src/todo/todo_source.dart';
import 'package:niman/src/ui/settings_area_features.dart';
import 'package:niman/src/ui/settings_areas.dart';
import 'package:niman/src/ui/shelf/filters/shelf_header.dart';
import 'package:niman/src/ui/shelf/filters/shelf_search_field.dart';
import 'package:niman/src/ui/shelf/settings_catalogs.dart';
import 'package:niman/src/ui/shelf/shelf_offer.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/window_controller.dart';
import 'package:path/path.dart' as p;

import '../fakes/fake_catalog_secret_store.dart';
import '../fakes/fake_library_session.dart';
import '../fakes/fake_opds_server.dart';
import '../fakes/fake_todo_source.dart';
import '../fakes/fake_window_controller.dart';
import '../fakes/opds_samples.dart';
import '../fakes/shelf_fixture.dart';
import '../fakes/shell_harness.dart';
import '../fakes/tablet_shell.dart';

Features _off(LibraryFeature feature) =>
    const Features().withSwitch(feature, on: false);

void main() {
  late FakeLibrarySession controller;
  late FakeFilePicker filePicker;

  setUp(() {
    controller = FakeLibrarySession();
    filePicker = useFakeFilePicker();
  });

  tearDown(() async {
    await controller.close();
    await controller.dispose();
  });

  Future<void> shelfKey(WidgetTester tester) async {
    // A key goes to the focused widget: a note opened gives the shell one.
    await tester.tap(noteRow('alpha.md'));
    await settle(tester);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.digit8);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await settle(tester);
  }

  Future<void> offer(WidgetTester tester) async {
    final context = tester.element(find.byType(Scaffold).first);
    await offerShelf(context, controller);
    await settle(tester);
  }

  Future<void> bootPhone(WidgetTester tester) async {
    setSurfaceSize(tester, const Size(400, 800));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          librarySessionProvider.overrideWithValue(controller),
          todoSourceFactoryProvider.overrideWithValue((_) => FakeTodoSource()),
          windowControllerProvider.overrideWithValue(FakeWindowController()),
        ],
        child: const NimanApp(),
      ),
    );
    await tester.pump();
    await openLibrary(tester, filePicker);
    await controller.createNote(parentPath: '', name: 'alpha');
    await settle(tester);
  }

  group('a tablet in landscape', () {
    testWidgets(
      'the Shelf is hidden, Ctrl+8 opens it, and the offer shows it',
      (tester) async {
        await pumpTabletShell(
          tester,
          controller: controller,
          filePicker: filePicker,
        );
        expect(find.byKey(const Key('rail-shelf')), findsNothing);

        await shelfKey(tester);
        expect(find.byKey(const Key('shelf-view')), findsOneWidget);
        expect(find.byKey(const Key('shelf-column')), findsOneWidget);
        expect(
          find.byKey(const PageStorageKey<String>('shelf-library-page')),
          findsOneWidget,
        );
        expect(find.byKey(const Key('rail-shelf')), findsNothing);

        await offer(tester);
        expect(find.byKey(const Key('shelf-offer')), findsOneWidget);
        await tester.tap(find.byKey(const Key('shelf-offer-show')));
        await settle(tester);
        expect(find.byKey(const Key('rail-shelf')), findsOneWidget);
        expect(
          (await controller.navigation).library?.hidden,
          isNot(contains('shelf')),
        );

        // It sits between Home and Study in the rail's order.
        final order = [
          for (final name in ['home', 'shelf', 'study', 'settings'])
            if (find.byKey(Key('rail-$name')).evaluate().isNotEmpty)
              tester.getTopLeft(find.byKey(Key('rail-$name'))).dy,
        ];
        expect(order, [...order]..sort());
      },
      variant: tabletPlatform,
    );

    testWidgets('with the readers off there is no Shelf, shown or not', (
      tester,
    ) async {
      await pumpTabletShell(
        tester,
        controller: controller,
        filePicker: filePicker,
      );
      await offer(tester);
      await tester.tap(find.byKey(const Key('shelf-offer-show')));
      await settle(tester);
      expect(find.byKey(const Key('rail-shelf')), findsOneWidget);

      controller.features.value = _off(LibraryFeature.readers);
      await settle(tester);
      expect(find.byKey(const Key('rail-shelf')), findsNothing);

      controller.features.value = const Features();
      await settle(tester);
      expect(find.byKey(const Key('rail-shelf')), findsOneWidget);
    }, variant: tabletPlatform);

    testWidgets('upright, the page has no column and a Catalogs button', (
      tester,
    ) async {
      await pumpTabletShell(
        tester,
        controller: controller,
        filePicker: filePicker,
        size: tabletPortrait,
      );
      // The tree lies closed over the page in portrait: the rail it is.
      await offer(tester);
      await tester.tap(find.byKey(const Key('shelf-offer-show')));
      await settle(tester);
      await tester.tap(find.byKey(const Key('rail-shelf')));
      await settle(tester);
      expect(
        find.byKey(const PageStorageKey<String>('shelf-library-page')),
        findsOneWidget,
      );
      expect(find.byKey(const Key('shelf-column')), findsNothing);
      expect(find.byKey(const Key('shelf-catalogs')), findsOneWidget);
    }, variant: tabletPlatform);
  });

  group('a download that fails', () {
    testWidgets('is said from wherever the user is, the Shelf out of sight', (
      tester,
    ) async {
      await pumpTabletShell(
        tester,
        controller: controller,
        filePicker: filePicker,
      );
      final dir = Directory.systemTemp.createTempSync('niman_shell_books_');
      addTearDown(() => dir.deleteSync(recursive: true));
      final server = (await tester.runAsync(
        () => FakeOpdsServer.start((r) => r.response.statusCode = 404),
      ))!;
      addTearDown(() => tester.runAsync(server.close));
      final books = (await tester.runAsync(() async {
        final repo = LibraryConfigRepo(dir.path);
        return LibraryBooks(
          root: dir.path,
          config: repo,
          catalogs: CatalogService(
            libraryPath: dir.path,
            config: repo,
            secrets: FakeCatalogSecretStore(),
          ),
          wrote: (root, files) async {},
          cacheDirectory: () async => Directory(p.join(dir.path, '.cache')),
        );
      }))!;
      addTearDown(books.dispose);
      controller
        ..books = books
        ..notify();
      await tester.pump();
      // Files is on screen: the Shelf was never visited.
      expect(find.byKey(const Key('shelf-view')), findsNothing);

      await tester.runAsync(() async {
        final failed = books.failures.first;
        final download = books.download(
          catalog: Catalog(
            id: 'c1',
            name: 'x',
            url: server.url('/opds').toString(),
          ),
          entry: sampleEntry(),
          acquisition: sampleAcquisition(server.url('/get/1.epub')),
          defaultFolder: 'Libri',
          unknownAuthor: 'Autore',
        );
        try {
          await download.result;
        } on Object {
          // Said, below.
        }
        await failed.timeout(const Duration(minutes: 2));
      });
      await tester.pump();
      expect(find.byKey(const Key('download-failed')), findsOneWidget);
      expect(
        find.text(
          AppStrings.catalogDownloadFailed(
            'Senilità',
            AppStrings.catalogNotFound,
          ),
        ),
        findsOneWidget,
      );
    }, variant: tabletPlatform);
  });

  group('a phone', () {
    testWidgets('the bar has the Shelf once it is shown, and its title', (
      tester,
    ) async {
      await bootPhone(tester);
      expect(find.byKey(const Key('tab-shelf')), findsNothing);

      await offer(tester);
      await tester.tap(find.byKey(const Key('shelf-offer-show')));
      await settle(tester);
      expect(find.byKey(const Key('tab-shelf')), findsOneWidget);

      await tester.tap(find.byKey(const Key('tab-shelf')));
      await settle(tester);
      expect(
        find.byKey(const PageStorageKey<String>('shelf-library-page')),
        findsOneWidget,
      );
      expect(find.byKey(const Key('shelf-column')), findsNothing);
      // One title, the page's own: the bar is the status bar's room.
      expect(tester.getSize(find.byType(AppBar)).height, 0);
      expect(
        find.descendant(
          of: find.byType(ShelfHeader),
          matching: find.text(AppStrings.tabShelf),
        ),
        findsOneWidget,
      );
      expect(find.byKey(const Key('shelf-catalogs')), findsOneWidget);
    });
  });

  group('Back with the search of the Shelf open', () {
    Future<void> showShelf(WidgetTester tester, String destination) async {
      await offer(tester);
      await tester.tap(find.byKey(const Key('shelf-offer-show')));
      await settle(tester);
      await tester.tap(find.byKey(Key('$destination-shelf')));
      await settle(tester);
      await tester.tap(find.byKey(const Key('shelf-search-open')));
      await settle(tester);
      await tester.enterText(find.byKey(const Key('shelf-search')), 'dune');
      await tester.pump(ShelfSearchField.pause);
      await settle(tester);
    }

    ShelfFilter filter(WidgetTester tester) =>
        tester.widget<ShelfHeader>(find.byType(ShelfHeader)).filter;

    Future<void> backCloses(WidgetTester tester) async {
      expect(filter(tester).text, 'dune');
      expect(await tester.binding.handlePopRoute(), isTrue);
      await settle(tester);
      expect(find.byType(ShelfHeader), findsOneWidget, reason: 'still here');
      expect(find.byKey(const Key('shelf-search')), findsNothing);
      expect(filter(tester).isNone, isTrue);
    }

    testWidgets('closes it and stays, on a phone', (tester) async {
      await bootPhone(tester);
      await showShelf(tester, 'tab');
      await backCloses(tester);
    }, variant: tabletPlatform);

    testWidgets('closes it and stays, on a tablet held upright', (
      tester,
    ) async {
      await pumpTabletShell(
        tester,
        controller: controller,
        filePicker: filePicker,
        size: tabletPortrait,
      );
      await showShelf(tester, 'rail');
      await backCloses(tester);
    }, variant: tabletPlatform);

    testWidgets('a Shelf out of sight takes no Back', (tester) async {
      await bootPhone(tester);
      await showShelf(tester, 'tab');
      await tester.tap(find.byKey(const Key('tab-files')));
      await settle(tester);
      // Nothing to step back from: the app is left.
      expect(await tester.binding.handlePopRoute(), isFalse);
      await tester.tap(find.byKey(const Key('tab-shelf')));
      await settle(tester);
      expect(filter(tester).text, 'dune');
    }, variant: tabletPlatform);
  });

  group('the first book', () {
    testWidgets('offers the Shelf, once', (tester) async {
      final db = IndexDatabase(NativeDatabase.memory());
      final index = StreamController<void>.broadcast();
      await pumpTabletShell(
        tester,
        controller: controller,
        filePicker: filePicker,
      );
      final shelf = LibraryShelf(
        root: 'library',
        db: db,
        indexChanges: index.stream,
      );
      controller.shelf = shelf;

      Future<void> change() async {
        controller.notify();
        await settle(tester);
      }

      await change();
      expect(find.byKey(const Key('shelf-offer')), findsNothing);

      // The index answers in the test's own zone, as the app's asks it.
      unawaited(
        db
            .into(db.notes)
            .insert(
              NotesCompanion.insert(
                path: 'Dune.epub',
                parent: 0,
                name: 'Dune.epub',
                nameKey: nameSortKey('Dune.epub'),
                isDir: false,
                size: 1,
                modified: DateTime(2026),
                created: DateTime(2026),
              ),
            ),
      );
      await settle(tester);
      await change();
      expect(find.byKey(const Key('shelf-offer')), findsOneWidget);
      // Left alone it goes, and does not come back.
      ScaffoldMessenger.of(tester.element(find.byType(Scaffold).first))
          .removeCurrentSnackBar();
      await settle(tester);
      await change();
      expect(find.byKey(const Key('shelf-offer')), findsNothing);
      expect((await controller.navigation).library?.hidden, contains('shelf'));
      shelf.dispose();
      unawaited(index.close());
      unawaited(db.close());
      await settle(tester);
    }, variant: tabletPlatform);
  });

  group('Settings → Catalogs', () {
    test('is an area of the library, and goes with the catalogs switch', () {
      expect(featureOfArea(SettingsAreaId.catalogs), LibraryFeature.catalogs);
      expect(areaShown(SettingsAreaId.catalogs, const Features()), isTrue);
      expect(
        areaShown(SettingsAreaId.catalogs, _off(LibraryFeature.catalogs)),
        isFalse,
      );
      expect(
        areaShown(SettingsAreaId.catalogs, _off(LibraryFeature.readers)),
        isFalse,
        reason: 'the catalogs need the readers',
      );
    });

    testWidgets("lists the library's catalogs, to change from there", (
      tester,
    ) async {
      final fx = (await tester.runAsync(ShelfFixture.open))!;
      addTearDown(() => tester.runAsync(fx.dispose));
      await tester.runAsync(() => fx.addCatalog('Home'));
      await tester.pumpWidget(
        MaterialApp(home: SettingsCatalogsScreen(controller: fx.session)),
      );
      await tester.pump();
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('catalogs-setting')), findsOneWidget);
      expect(find.widgetWithText(ListTile, 'Home'), findsOneWidget);
      expect(find.byKey(const Key('shelf-add-catalog')), findsOneWidget);

      // A catalog is changed here, browsed on the Shelf.
      await tester.tap(find.widgetWithText(ListTile, 'Home'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('catalog-dialog')), findsOneWidget);
      expect(find.text(AppStrings.catalogEditTitle), findsOneWidget);
    });

    testWidgets('shows where the books go, the default name until one is '
        "set, and changes it from the library's folders", (tester) async {
      final fx = (await tester.runAsync(ShelfFixture.open))!;
      addTearDown(() => tester.runAsync(fx.dispose));
      await fx.session.ops!.createFolder(parentPath: '', name: 'Shelves');
      await tester.pumpWidget(
        MaterialApp(home: SettingsCatalogsScreen(controller: fx.session)),
      );
      await tester.pump();
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pumpAndSettle();

      final row = find.byKey(const Key('books-folder-setting'));
      expect(row, findsOneWidget);
      expect(
        find.descendant(
          of: row,
          matching: find.text(AppStrings.booksFolderDefault),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: row,
          matching: find.text(AppStrings.settingsFolderToCreate),
        ),
        findsOneWidget,
        reason: 'the folder is made by the first download',
      );

      await tester.tap(row);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('folder-picker-row-Shelves')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('folder-picker-choose')));
      // The choice goes down the settings' chain and into the file; the row
      // shows it once it has landed.
      final deadline = DateTime.now().add(const Duration(seconds: 20));
      while (find
          .descendant(of: row, matching: find.text('Shelves'))
          .evaluate()
          .isEmpty) {
        if (DateTime.now().isAfter(deadline)) fail('the folder never landed');
        await tester.runAsync(() => Future<void>.delayed(Duration.zero));
        await tester.pump();
      }
      expect(
        await tester.runAsync(fx.books.downloads.folder.current),
        'Shelves',
      );
      expect(
        find.descendant(
          of: row,
          matching: find.text(AppStrings.settingsFolderToCreate),
        ),
        findsNothing,
      );
    });
  });
}

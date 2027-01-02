// #1523: the Shelf in the shell — a destination of the rail and of the
// phone's bar, reached by its key, and gone with the readers; a page in the
// pane on a tablet, with its column lying over it; and in Settings, the way
// to the first catalog that needs no Shelf.
import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/gestures.dart';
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
import 'package:niman/src/shelf/grid/shelf_read_state.dart';
import 'package:niman/src/shelf/library_shelf.dart';
import 'package:niman/src/todo/todo_source.dart';
import 'package:niman/src/ui/note_view.dart';
import 'package:niman/src/ui/phone/phone_bar_view.dart';
import 'package:niman/src/ui/settings_area_features.dart';
import 'package:niman/src/ui/settings_areas.dart';
import 'package:niman/src/ui/shelf/book/local_book_page.dart';
import 'package:niman/src/ui/shelf/catalog_browser.dart';
import 'package:niman/src/ui/shelf/filters/shelf_header.dart';
import 'package:niman/src/ui/shelf/filters/shelf_search_field.dart';
import 'package:niman/src/ui/shelf/settings_catalogs.dart';
import 'package:niman/src/ui/shelf/shelf_library_page.dart';
import 'package:niman/src/ui/shelf/shelf_shape.dart';
import 'package:niman/src/ui/shelf/shelf_view.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/window_controller.dart';
import 'package:path/path.dart' as p;

import '../fakes/epub_builder.dart';
import '../fakes/fake_catalog_secret_store.dart';
import '../fakes/fake_library_session.dart';
import '../fakes/fake_opds_server.dart';
import '../fakes/fake_todo_source.dart';
import '../fakes/fake_window_controller.dart';
import '../fakes/opds_samples.dart';
import '../fakes/phone_nav.dart';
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
    await tester.sendKeyEvent(LogicalKeyboardKey.digit5);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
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

  testWidgets('the Books delete through the shell, as the tree does', (
    tester,
  ) async {
    await pumpTabletShell(
      tester,
      controller: controller,
      filePicker: filePicker,
    );
    for (final name in ['a.epub', 'b.epub', 'c.epub']) {
      await controller.seedFile(name);
    }
    await shelfKey(tester);
    final host = tester.widget<ShelfView>(find.byType(ShelfView)).place.host!;
    final context = tester.element(find.byType(ShelfView));
    unawaited(host.delete!(context, ['a.epub']));
    await settle(tester);
    expect(await controller.ops!.trashItems(), hasLength(1));
    unawaited(host.delete!(context, ['b.epub', 'c.epub']));
    await settle(tester);
    expect(await controller.ops!.trashItems(), hasLength(3));
    expect(host.saveFile, isNotNull);
    expect(host.pickFolder, isNotNull);
  }, variant: tabletPlatform);

  testWidgets('a delete the shell is too busy for says so', (tester) async {
    await pumpTabletShell(
      tester,
      controller: controller,
      filePicker: filePicker,
    );
    for (final name in ['a.epub', 'b.epub', 'c.epub', 'd.epub']) {
      await controller.seedFile(name);
    }
    await shelfKey(tester);
    final host = tester.widget<ShelfView>(find.byType(ShelfView)).place.host!;
    final context = tester.element(find.byType(ShelfView));
    unawaited(host.delete!(context, ['a.epub', 'b.epub']));
    unawaited(host.delete!(context, ['c.epub', 'd.epub']));
    await settle(tester);
    expect(await controller.ops!.trashItems(), hasLength(2));
    // The refusal comes first, the other delete being under way still.
    expect(find.textContaining(AppStrings.shellActionFailed), findsOne);
  }, variant: tabletPlatform);

  testWidgets('Back ends the selection of the Books beside the notes, and '
      'leaves the pane and the note', (tester) async {
    await pumpTabletShell(
      tester,
      controller: controller,
      filePicker: filePicker,
      // Two panes, each wide enough for the header in the font of the tests.
      size: const Size(1900, 900),
    );
    await controller.seedFile('a.epub');
    await tester.tap(noteRow('alpha.md'));
    await settle(tester);
    await tester.longPress(find.byKey(const Key('rail-shelf')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('rail-menu-beside')));
    await settle(tester);
    final selection =
        tester.widget<ShelfView>(find.byType(ShelfView)).place.selection
          ..start('a.epub');
    await tester.pump();
    expect(selection.selecting, isTrue);

    expect(await tester.binding.handlePopRoute(), isTrue);
    await settle(tester);
    expect(selection.selecting, isFalse);
    expect(find.byType(ShelfView).hitTestable(), findsOne);
    expect(controller.workspace.activePath, 'alpha.md');
  }, variant: tabletPlatform);

  group('a tablet in landscape', () {
    testWidgets('the Shelf is in the rail, and Ctrl+5 opens it', (
      tester,
    ) async {
      await pumpTabletShell(
        tester,
        controller: controller,
        filePicker: filePicker,
      );
      expect(find.byKey(const Key('rail-shelf')), findsOneWidget);

      await shelfKey(tester);
      expect(find.byKey(const Key('shelf-view')), findsOneWidget);
      expect(
        find.byKey(const PageStorageKey<String>('shelf-library-page')),
        findsOneWidget,
      );
      expect(find.byKey(const Key('rail-shelf')), findsOneWidget);
      expect(find.byKey(const Key('shelf-column')), findsNothing);

      // It sits between Home and Study in the rail's order.
      final order = [
        for (final name in ['home', 'shelf', 'study', 'settings'])
          if (find.byKey(Key('rail-$name')).evaluate().isNotEmpty)
            tester.getTopLeft(find.byKey(Key('rail-$name'))).dy,
      ];
      expect(order, [...order]..sort());
    }, variant: tabletPlatform);

    testWidgets('with the readers off there is no Shelf, shown or not', (
      tester,
    ) async {
      await pumpTabletShell(
        tester,
        controller: controller,
        filePicker: filePicker,
      );
      expect(find.byKey(const Key('rail-shelf')), findsOneWidget);

      controller.features.value = _off(LibraryFeature.readers);
      await settle(tester);
      expect(find.byKey(const Key('rail-shelf')), findsNothing);

      controller.features.value = const Features();
      await settle(tester);
      expect(find.byKey(const Key('rail-shelf')), findsOneWidget);
    }, variant: tabletPlatform);

    testWidgets('the column lies over the page, and closes on a pick', (
      tester,
    ) async {
      await pumpTabletShell(
        tester,
        controller: controller,
        filePicker: filePicker,
      );
      await tester.tap(find.byKey(const Key('rail-shelf')));
      await settle(tester);
      final toggle = find.byKey(const Key('tabs-toggle-sidebar'));
      final scrim = find.byKey(const Key('tree-scrim'));
      // The page has what the column, closed, does not offer.
      expect(find.byKey(const Key('shelf-column')), findsNothing);
      expect(find.byKey(const Key('shelf-state-reading')), findsOneWidget);
      expect(find.byKey(const Key('shelf-catalogs')), findsOneWidget);

      await tester.tap(toggle);
      await settle(tester);
      expect(find.byKey(const Key('shelf-column')).hitTestable(), findsOne);
      expect(scrim, findsOne);
      // Opening it moves nothing on the page: its chips stay under it.
      expect(find.byKey(const Key('shelf-state-reading')), findsOneWidget);

      await tester.tap(find.byKey(const Key('shelf-column-reading')));
      await settle(tester);
      expect(find.byKey(const Key('shelf-column')).hitTestable(), findsNothing);
      expect(scrim, findsNothing);
      final page = tester.widget<ShelfLibraryPage>(
        find.byType(ShelfLibraryPage),
      );
      expect(page.controller.filter.state, ShelfReadState.reading);
      expect(
        tester.widget<Text>(find.byKey(const Key('shelf-title'))).data,
        AppStrings.shelfReading,
      );
    }, variant: tabletPlatform);

    testWidgets('upright, the page has a Catalogs button and its column over '
        'it', (tester) async {
      await pumpTabletShell(
        tester,
        controller: controller,
        filePicker: filePicker,
        size: tabletPortrait,
      );
      // The tree lies closed over the page in portrait: the rail it is.
      await tester.tap(find.byKey(const Key('rail-shelf')));
      await settle(tester);
      expect(
        find.byKey(const PageStorageKey<String>('shelf-library-page')),
        findsOneWidget,
      );
      expect(find.byKey(const Key('shelf-column')), findsNothing);
      expect(find.byKey(const Key('shelf-catalogs')), findsOneWidget);

      await tester.tap(find.byKey(const Key('tabs-toggle-sidebar')));
      await settle(tester);
      expect(find.byKey(const Key('shelf-column')).hitTestable(), findsOne);
      expect(find.byKey(const Key('shelf-catalogs')), findsOneWidget);
    }, variant: tabletPlatform);

    testWidgets("a book's page is pushed when the tablet is held upright, "
        "whatever the pane's width", (tester) async {
      await pumpTabletShell(
        tester,
        controller: controller,
        filePicker: filePicker,
        size: tabletPortrait,
      );
      await tester.tap(find.byKey(const Key('rail-shelf')));
      await settle(tester);
      final context = tester.element(find.byType(ShelfLibraryPage));
      expect(ShelfShape.inPane(context), isFalse);
      expect(
        ShelfShape.bookPage(context, 800),
        BookPageShape.pushed,
        reason: 'held upright, whatever the pane holds',
      );
    }, variant: tabletPlatform);

    testWidgets("a book's page stands in the pane in landscape, by the "
        "pane's own width", (tester) async {
      await pumpTabletShell(
        tester,
        controller: controller,
        filePicker: filePicker,
      );
      await tester.tap(find.byKey(const Key('rail-shelf')));
      await settle(tester);
      final landscape = tester.element(find.byType(ShelfLibraryPage));
      expect(ShelfShape.inPane(landscape), isTrue);
      expect(
        ShelfShape.bookPage(landscape, ShelfShape.besideMinWidth),
        BookPageShape.beside,
      );
      expect(
        ShelfShape.bookPage(landscape, ShelfShape.besideMinWidth - 1),
        BookPageShape.pushed,
        reason: "the width is the pane's own",
      );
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

  testWidgets("the tab row's arrow on a tablet goes up from a catalog", (
    tester,
  ) async {
    await pumpTabletShell(
      tester,
      controller: controller,
      filePicker: filePicker,
    );
    final fx = (await tester.runAsync(ShelfFixture.open))!;
    addTearDown(() => tester.runAsync(fx.dispose));
    final catalog = (await tester.runAsync(() => fx.addCatalog('Home')))!;
    controller
      ..catalogs = fx.service
      ..books = fx.books;
    await tester.tap(find.byKey(const Key('rail-shelf')));
    await settle(tester);
    final place = tester.widget<ShelfView>(find.byType(ShelfView)).place;
    final arrow = find.byKey(const Key('tabs-back'));
    expect(tester.widget<IconButton>(arrow).onPressed, isNull);
    final deadline = DateTime.now().add(const Duration(minutes: 1));
    while (place.catalogs.byId(catalog.id) == null) {
      if (DateTime.now().isAfter(deadline)) fail('the catalogs never came');
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pump();
    }

    place.showCatalog(catalog);
    await settle(tester);
    expect(find.byType(CatalogBrowser), findsOne);
    await tester.tap(arrow);
    await settle(tester);
    expect(find.byType(CatalogBrowser), findsNothing);
    expect(find.byType(ShelfLibraryPage), findsOne);
    expect(tester.widget<IconButton>(arrow).onPressed, isNull);
  }, variant: tabletPlatform);

  group('a phone', () {
    testWidgets('More has the Shelf, a page with its title', (tester) async {
      await bootPhone(tester);
      expect(find.byKey(const Key('tab-shelf')), findsNothing);

      await openPlace(tester, 'shelf');
      await settle(tester);
      expect(
        find.byKey(const PageStorageKey<String>('shelf-library-page')),
        findsOneWidget,
      );
      expect(find.byKey(const Key('shelf-column')), findsNothing);
      // One title, the page's own: the bar holds the way back, and More
      // stays marked under the page.
      expect(find.byKey(const Key('hidden-tab-back')), findsOneWidget);
      expect(
        tester.widget<PhoneBarView>(find.byType(PhoneBarView)).moreSelected,
        isTrue,
      );
      expect(
        find.descendant(
          of: find.byType(ShelfHeader),
          matching: find.text(AppStrings.tabShelf),
        ),
        findsOneWidget,
      );
      expect(find.byKey(const Key('shelf-catalogs')), findsOneWidget);
    });

    testWidgets('the Shelf as a page has one row, with the way back in it', (
      tester,
    ) async {
      await bootPhone(tester);
      await openPlace(tester, 'shelf');

      final back = find.byKey(const Key('hidden-tab-back'));
      expect(
        find.descendant(of: find.byType(ShelfHeader), matching: back),
        findsOneWidget,
      );
      // The bar above the page is the status bar's alone, and the arrow
      // shares the title's row.
      expect(tester.getSize(find.byType(AppBar)).height, 0);
      final title = find.descendant(
        of: find.byType(ShelfHeader),
        matching: find.text(AppStrings.tabShelf),
      );
      expect(tester.getCenter(back).dy, closeTo(tester.getCenter(title).dy, 1));
      expect(tester.getTopLeft(back).dy, lessThan(80));

      await tester.tap(back);
      await settle(tester);
      expect(find.byKey(const Key('more-sheet')), findsOneWidget);
      expect(back, findsNothing);
    });
  });

  group('Back with the search of the Shelf open', () {
    Future<void> showShelf(WidgetTester tester, String destination) async {
      if (destination == 'tab') {
        await openPlace(tester, 'shelf');
      } else {
        await tester.tap(find.byKey(Key('$destination-shelf')));
        await settle(tester);
      }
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
      await openPlace(tester, 'shelf');
      await settle(tester);
      expect(filter(tester).text, 'dune');
    }, variant: tabletPlatform);
  });

  group('Back in the Books, on a desktop', () {
    final page = find.byType(LocalBookPage);
    final grid = find.byType(ShelfLibraryPage);
    final review = find.byKey(const Key('local-book-review'));

    String? note() => controller.workspace.activePath;

    /// Turns both event loops until [done]; what is awaited is awaited, not
    /// a time.
    Future<void> until(WidgetTester tester, bool Function() done) async {
      final deadline = DateTime.now().add(const Duration(minutes: 1));
      while (!done()) {
        if (DateTime.now().isAfter(deadline)) fail('it never came');
        await tester.runAsync(() => Future<void>.delayed(Duration.zero));
        await tester.pump(const Duration(milliseconds: 50));
      }
    }

    /// The app in a window of [size] over a library with a book, [notes]
    /// looked at one after the other.
    Future<void> boot(
      WidgetTester tester,
      Size size, {
      List<String> notes = const ['alpha.md', 'beta.md'],
      bool twice = false,
    }) async {
      driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
      setSurfaceSize(tester, size);
      final dir = Directory.systemTemp.createTempSync('niman_shell_mouse_');
      addTearDown(() => dir.deleteSync(recursive: true));
      final db = IndexDatabase(NativeDatabase.memory());
      addTearDown(() => tester.runAsync(db.close));
      final names = ['Zeno.epub', if (twice) 'Zeno again.epub'];
      for (final name in names) {
        final book = writeTestEpub(
          p.join(dir.path, name),
          chapters: [(path: 'c1.xhtml', body: '<p>Text.</p>')],
          title: 'Zeno',
          metadata: '<dc:creator>Italo Svevo</dc:creator>',
        ).statSync();
        await tester.runAsync(
          () => db
              .into(db.notes)
              .insert(
                NotesCompanion.insert(
                  path: name,
                  parent: 0,
                  name: name,
                  nameKey: nameSortKey(name),
                  isDir: false,
                  size: book.size,
                  modified: book.modified,
                  created: book.modified,
                ),
              ),
        );
      }
      final shelf = controller.shelf = LibraryShelf(
        root: dir.path,
        db: db,
        indexChanges: const Stream.empty(),
      );
      addTearDown(shelf.dispose);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            librarySessionProvider.overrideWithValue(controller),
            todoSourceFactoryProvider.overrideWithValue(
              (_) => FakeTodoSource(),
            ),
            windowControllerProvider.overrideWithValue(
              FakeWindowController(customTitleBar: true),
            ),
          ],
          child: const NimanApp(),
        ),
      );
      await tester.pump();
      await openLibrary(tester, filePicker);
      for (final name in ['alpha', 'beta']) {
        await controller.createNote(parentPath: '', name: name);
      }
      for (final name in names) {
        await controller.seedFile(name);
      }
      await settle(tester);
      for (final name in notes) {
        await tester.tap(noteRow(name));
        await settle(tester);
      }
    }

    Future<void> openBook(WidgetTester tester) async {
      final tile = find.byKey(const Key('shelf-book-Zeno.epub'));
      await until(tester, () => tile.evaluate().isNotEmpty);
      await tester.tap(tile);
      await until(
        tester,
        () =>
            review.evaluate().isNotEmpty &&
            (tester.widget<TextField>(review).enabled ?? false),
      );
      await settle(tester);
    }

    Future<void> press(WidgetTester tester, Finder over, int button) async {
      final gesture = await tester.createGesture(
        kind: PointerDeviceKind.mouse,
        buttons: button,
      );
      await gesture.down(tester.getCenter(over));
      await gesture.up();
      await settle(tester);
    }

    Future<void> alt(WidgetTester tester, LogicalKeyboardKey key) async {
      await sendWithModifiers(tester, key, [LogicalKeyboardKey.altLeft]);
      await settle(tester);
    }

    final arrow = find.byKey(const Key('title-back'));
    bool enabled(WidgetTester tester) =>
        tester.widget<IconButton>(arrow).onPressed != null;

    for (final (way, back) in <(String, Future<void> Function(WidgetTester))>[
      ('Alt+Left', (tester) => alt(tester, LogicalKeyboardKey.arrowLeft)),
      (
        "the title bar's arrow",
        (tester) async {
          await tester.tap(arrow);
          await settle(tester);
        },
      ),
    ]) {
      testWidgets("$way goes from a book's page up to the grid, and only from "
          'there to the notes', (tester) async {
        await boot(tester, const Size(1400, 900));
        await tester.tap(find.byKey(const Key('rail-shelf')));
        await openBook(tester);

        await back(tester);
        expect(page, findsNothing);
        expect(grid.hitTestable(), findsOne);
        expect(note(), 'beta.md');

        await back(tester);
        expect(grid.hitTestable(), findsNothing);
        expect(note(), 'alpha.md');
      }, variant: desktopDensity);
    }

    testWidgets('a book that is there twice is kept once, by the library '
        'itself', (tester) async {
      await boot(tester, const Size(1400, 900), notes: const [], twice: true);
      await tester.tap(find.byKey(const Key('rail-shelf')));
      await settle(tester);
      await tester.tap(find.byKey(const Key('shelf-column-duplicates')));
      final keep = find.byKey(const Key('book-duplicates-keep-Zeno.epub'));
      await until(tester, () => keep.evaluate().isNotEmpty);
      await tester.tap(keep);
      await settle(tester);
      await tester.tap(find.byKey(const Key('keep-book-confirm')));
      await until(tester, () => controller.merges.isNotEmpty);
      await settle(tester);
      final (paths, kept) = controller.merges.single;
      expect(paths.toSet(), {'Zeno.epub', 'Zeno again.epub'});
      expect(kept, 'Zeno.epub');
      expect(find.text(AppStrings.attachmentsTrashed(1)), findsOne);
    }, variant: desktopDensity);

    testWidgets("the title bar's arrow is there for a book's page with no note "
        'to go back to', (tester) async {
      await boot(tester, const Size(1400, 900), notes: const []);
      await tester.tap(find.byKey(const Key('rail-shelf')));
      await settle(tester);
      expect(enabled(tester), isFalse);
      await openBook(tester);
      expect(enabled(tester), isTrue);

      // Another place on screen: the page is not what Back goes up from.
      await tester.tap(find.byKey(const Key('rail-home')));
      await settle(tester);
      expect(enabled(tester), isFalse);
      await tester.tap(find.byKey(const Key('rail-shelf')));
      await settle(tester);
      expect(enabled(tester), isTrue);

      await tester.tap(arrow);
      await settle(tester);
      expect(grid.hitTestable(), findsOne);
      expect(enabled(tester), isFalse);
    }, variant: desktopDensity);

    for (final typing in [false, true]) {
      testWidgets("Alt+Left closes a book's page over a narrow window, "
          '${typing ? 'its review being written' : 'nothing focused'}', (
        tester,
      ) async {
        await boot(tester, const Size(1400, 900));
        setSurfaceSize(tester, const Size(400, 800));
        await settle(tester);
        await openPlace(tester, 'shelf');
        await openBook(tester);
        if (typing) {
          await tester.ensureVisible(review);
          await tester.tap(review);
        } else {
          FocusManager.instance.primaryFocus?.unfocus();
        }
        await settle(tester);

        await alt(tester, LogicalKeyboardKey.arrowLeft);
        expect(page, findsNothing);
        expect(grid.hitTestable(), findsOne);
        expect(note(), 'beta.md');
      }, variant: desktopDensity);
    }

    testWidgets("the mouse goes from a book's page up to the grid, and only "
        'from there to the notes', (tester) async {
      await boot(tester, const Size(1400, 900));
      await tester.tap(find.byKey(const Key('rail-shelf')));
      await openBook(tester);

      await press(tester, page, kBackMouseButton);
      expect(page, findsNothing);
      expect(grid.hitTestable(), findsOne);
      expect(note(), 'beta.md');
      // The history did not move: there is nothing after it.
      await press(tester, grid, kForwardMouseButton);
      expect(grid.hitTestable(), findsOne);

      await press(tester, grid, kBackMouseButton);
      expect(grid.hitTestable(), findsNothing);
      expect(note(), 'alpha.md');
    }, variant: desktopDensity);

    testWidgets(
      'the mouse goes up wherever in the window it is pressed, and loses '
      'nothing of the review being written',
      (tester) async {
        await boot(tester, const Size(1400, 900));
        await tester.tap(find.byKey(const Key('rail-shelf')));
        await openBook(tester);
        await tester.enterText(review, 'A clerk quits smoking.');

        await press(
          tester,
          find.byKey(const Key('title-bar')),
          kBackMouseButton,
        );
        expect(grid.hitTestable(), findsOne);
        await openBook(tester);
        expect(
          tester.widget<TextField>(review).controller!.text,
          'A clerk quits smoking.',
        );
      },
      variant: desktopDensity,
    );

    testWidgets(
      'the mouse, beside the notes, goes up over the book and through the '
      'notes over them',
      (tester) async {
        await boot(tester, const Size(1900, 900));
        await tester.longPress(find.byKey(const Key('rail-shelf')));
        await settle(tester);
        await tester.tap(find.byKey(const Key('rail-menu-beside')));
        await openBook(tester);

        await press(
          tester,
          find.byType(NoteView).hitTestable(),
          kBackMouseButton,
        );
        expect(note(), 'alpha.md');
        expect(page, findsOneWidget);
        await press(tester, page, kBackMouseButton);
        expect(page, findsNothing);
        expect(grid.hitTestable(), findsOne);
      },
      variant: desktopDensity,
    );

    testWidgets("the mouse closes a book's page over a narrow window", (
      tester,
    ) async {
      await boot(tester, const Size(1400, 900));
      setSurfaceSize(tester, const Size(400, 800));
      await settle(tester);
      await openPlace(tester, 'shelf');
      await openBook(tester);

      await press(tester, page, kBackMouseButton);
      expect(page, findsNothing);
      expect(grid.hitTestable(), findsOne);
      expect(note(), 'beta.md');
    }, variant: desktopDensity);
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

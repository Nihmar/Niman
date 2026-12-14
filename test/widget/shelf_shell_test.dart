// #1523: the Shelf in the shell — hidden until a catalog offers it, reached
// by its key while hidden, a destination of the rail and of the phone's bar
// once shown, and gone with the readers; and in Settings, the way to the
// first catalog that needs no Shelf.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/app.dart';
import 'package:niman/src/core/settings/features.dart';
import 'package:niman/src/core/settings/library_features.dart';
import 'package:niman/src/library/library_state.dart';
import 'package:niman/src/todo/todo_source.dart';
import 'package:niman/src/ui/settings_area_features.dart';
import 'package:niman/src/ui/settings_areas.dart';
import 'package:niman/src/ui/shelf/settings_catalogs.dart';
import 'package:niman/src/ui/shelf/shelf_offer.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/window_controller.dart';

import '../fakes/fake_library_session.dart';
import '../fakes/fake_todo_source.dart';
import '../fakes/fake_window_controller.dart';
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
        expect(find.byKey(const Key('shelf-library-page')), findsOneWidget);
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
      expect(find.byKey(const Key('shelf-library-page')), findsOneWidget);
      expect(find.byKey(const Key('shelf-column')), findsNothing);
      expect(find.byKey(const Key('shelf-catalogs-button')), findsOneWidget);
    }, variant: tabletPlatform);
  });

  group('a phone', () {
    Future<void> boot(WidgetTester tester) async {
      setSurfaceSize(tester, const Size(400, 800));
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            librarySessionProvider.overrideWithValue(controller),
            todoSourceFactoryProvider.overrideWithValue(
              (_) => FakeTodoSource(),
            ),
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

    testWidgets('the bar has the Shelf once it is shown, and its title', (
      tester,
    ) async {
      await boot(tester);
      expect(find.byKey(const Key('tab-shelf')), findsNothing);

      await offer(tester);
      await tester.tap(find.byKey(const Key('shelf-offer-show')));
      await settle(tester);
      expect(find.byKey(const Key('tab-shelf')), findsOneWidget);

      await tester.tap(find.byKey(const Key('tab-shelf')));
      await settle(tester);
      expect(find.byKey(const Key('shelf-library-page')), findsOneWidget);
      expect(find.byKey(const Key('shelf-column')), findsNothing);
      expect(
        find.descendant(
          of: find.byType(AppBar),
          matching: find.text(AppStrings.tabShelf),
        ),
        findsOneWidget,
      );
      expect(find.byKey(const Key('shelf-catalogs-button')), findsOneWidget);
    });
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
  });
}

// #536: Settings → Library → Navigation — each destination once, in the bar,
// under More or hidden; a row dragged or moved by its menu, what is refused
// said, and "Only on this device" keeping the layout on the device instead of
// in the library.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/settings/features.dart';
import 'package:niman/src/core/settings/library_features.dart';
import 'package:niman/src/core/settings/navigation_layout.dart';
import 'package:niman/src/ui/menu_choice_button.dart';
import 'package:niman/src/ui/phone/phone_bar_view.dart';
import 'package:niman/src/ui/rail/shell_rail.dart';
import 'package:niman/src/ui/settings_keys.dart';
import 'package:niman/src/ui/settings_navigation_layout.dart';
import 'package:niman/src/ui/settings_tab.dart';
import 'package:niman/src/ui/shell_navigation.dart';
import 'package:niman/src/ui/strings.dart';

import '../fakes/fake_library_session.dart';

void main() {
  late FakeLibrarySession session;

  setUp(() async {
    session = FakeLibrarySession();
    await session.open('/lib', create: true);
  });

  tearDown(() => session.dispose());

  Future<void> pump(
    WidgetTester tester, {
    // Tall enough for every row.
    Size size = const Size(400, 1400),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(home: SettingsNavigationLayoutScreen(controller: session)),
    );
    await tester.pumpAndSettle();
  }

  // The phone's preview is its bar: the places, then More.
  List<String> previewed(WidgetTester tester) => [
    for (final d
        in tester.widget<PhoneBarView>(find.byType(PhoneBarView)).places)
      d.name,
  ];

  const defaults = [
    ['home', 'files', 'todo', 'journal'],
    ['shelf', 'study', 'projects', 'statistics', 'settings'],
    ['search', 'quicknote'],
  ];

  /// The rows by section, from top to bottom, as they are drawn.
  List<List<String>> sectionsShown(WidgetTester tester) {
    double top(Finder finder) => tester.getTopLeft(finder).dy;
    final titles = [
      top(find.byKey(SettingsKeys.navigationPhoneBar)),
      top(find.byKey(const Key('navigation-section-more'))),
      top(find.byKey(const Key('navigation-section-hidden'))),
    ];
    final off = find.byKey(const Key('navigation-section-off'));
    titles.add(off.evaluate().isEmpty ? double.infinity : top(off));
    final rows = [
      for (final d in shellDestinations())
        (name: d.name, y: top(find.byKey(Key('navigation-row-${d.name}')))),
    ]..sort((a, b) => a.y.compareTo(b.y));
    return [
      for (var i = 0; i < 3; i++)
        [
          for (final row in rows)
            if (row.y > titles[i] && row.y < titles[i + 1]) row.name,
        ],
    ];
  }

  /// Drags the row called [name] by its handle until its top is [to].
  Future<void> dragTo(WidgetTester tester, String name, double to) async {
    final row = find.byKey(Key('navigation-row-$name'));
    final gesture = await tester.startGesture(
      tester.getCenter(
        find.descendant(of: row, matching: find.byIcon(Icons.drag_handle)),
      ),
    );
    await tester.pump();
    final dy = to - tester.getTopLeft(row).dy;
    // Two steps: the first tells the list a drag has begun.
    await gesture.moveBy(Offset(0, dy / 2));
    await tester.pump(const Duration(milliseconds: 300));
    await gesture.moveBy(Offset(0, dy / 2));
    await tester.pump(const Duration(milliseconds: 300));
    await gesture.up();
    await tester.pumpAndSettle();
  }

  double rowTop(WidgetTester tester, String name) =>
      tester.getTopLeft(find.byKey(Key('navigation-row-$name'))).dy;

  Future<void> openMenu(WidgetTester tester, String name) async {
    await tester.ensureVisible(find.byKey(Key('navigation-menu-$name')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(Key('navigation-menu-$name')));
    await tester.pumpAndSettle();
  }

  /// Chooses [move] (`bar`, `more`, `hidden`, `up`, `down`) in [name]'s menu.
  Future<void> choose(WidgetTester tester, String name, String move) async {
    await openMenu(tester, name);
    await tester.tap(find.byKey(Key('navigation-move-$move')));
    await tester.pumpAndSettle();
  }

  ListTile entry(WidgetTester tester, String move) =>
      tester.widget<ListTile>(find.byKey(Key('navigation-move-$move')));

  testWidgets('each destination is on the page once, under where it ends up; '
      'nothing is written by looking', (tester) async {
    await pump(tester);
    expect(sectionsShown(tester), defaults);
    for (final d in shellDestinations()) {
      final row = find.byKey(Key('navigation-row-${d.name}'));
      expect(row, findsOne, reason: d.name);
      expect(
        find.descendant(of: row, matching: find.text(d.label)),
        findsOne,
        reason: d.name,
      );
      expect(
        find.descendant(of: row, matching: find.byIcon(d.icon)),
        findsOne,
        reason: d.name,
      );
    }
    expect(find.text(AppStrings.navigationSectionBar), findsOne);
    expect(find.text(AppStrings.todoFilteredCount(4, 4)), findsOne);
    expect(find.text(AppStrings.navigationSectionMore), findsOne);
    expect(find.text(AppStrings.navigationSectionHidden), findsOne);
    expect(find.byKey(const Key('navigation-section-off')), findsNothing);
    expect(find.byKey(const Key('navigation-empty-hidden')), findsNothing);
    // Settings has a lock where the others have their menu.
    expect(find.byKey(const Key('navigation-menu-settings')), findsNothing);
    expect(find.byIcon(Icons.lock_outline), findsOne);

    // The bar they make is over them.
    expect(previewed(tester), defaults.first);
    expect(
      tester.getBottomLeft(find.byType(PhoneBarView)).dy,
      lessThan(rowTop(tester, 'home')),
    );
    expect((await session.navigation).library, isNull);
  });

  group('a drag', () {
    testWidgets('within a section moves the place in it', (tester) async {
      await pump(tester);
      await dragTo(tester, 'todo', rowTop(tester, 'home') + 4);
      expect(sectionsShown(tester).first, ['todo', 'home', 'files', 'journal']);
      expect(previewed(tester), ['todo', 'home', 'files', 'journal']);
      final saved = (await session.navigation).library!;
      expect(saved.order.first, 'todo');
      expect(saved.bar, isNull, reason: 'the default rule gives the same bar');
    });

    testWidgets('from the bar to More, and another one in', (tester) async {
      await pump(tester);
      await dragTo(tester, 'journal', rowTop(tester, 'shelf') - 4);
      expect(sectionsShown(tester), [
        ['home', 'files', 'todo'],
        ['shelf', 'journal', 'study', 'projects', 'statistics', 'settings'],
        ['search', 'quicknote'],
      ]);
      expect(find.text(AppStrings.todoFilteredCount(3, 4)), findsOne);

      await dragTo(tester, 'quicknote', rowTop(tester, 'files') + 4);
      expect(previewed(tester), ['home', 'quicknote', 'files', 'todo']);
      final saved = (await session.navigation).library!;
      expect(saved.bar, ['home', 'quicknote', 'files', 'todo']);
      expect(saved.hidden, {'search'});
    });

    testWidgets('to Hidden, no other place taking the room', (tester) async {
      await pump(tester);
      await dragTo(tester, 'home', rowTop(tester, 'quicknote') + 4);
      expect(sectionsShown(tester).first, ['files', 'todo', 'journal']);
      expect(sectionsShown(tester).last, contains('home'));
      expect(previewed(tester), ['files', 'todo', 'journal']);
    });

    testWidgets('of a fifth into the bar is refused, and says why', (
      tester,
    ) async {
      await pump(tester);
      await dragTo(tester, 'study', rowTop(tester, 'files') + 4);
      expect(find.text(AppStrings.navigationBarFull), findsOne);
      expect(sectionsShown(tester), defaults);
      expect((await session.navigation).library, isNull);
    });

    testWidgets('of Search or Settings where they cannot be is refused', (
      tester,
    ) async {
      await session.setNavigation(
        const NavigationLayout(bar: ['home', 'files']),
        onDevice: false,
      );
      await pump(tester);
      final before = sectionsShown(tester);
      await dragTo(tester, 'search', rowTop(tester, 'home') + 4);
      expect(
        find.text(AppStrings.navigationNotInBar(AppStrings.tabSearch)),
        findsOne,
      );
      await dragTo(tester, 'settings', rowTop(tester, 'quicknote') + 4);
      expect(find.text(AppStrings.navigationAlwaysShown), findsOne);
      expect(sectionsShown(tester), before);

      // Inside More it goes where it is put.
      await dragTo(tester, 'settings', rowTop(tester, before[1].first) + 4);
      expect(sectionsShown(tester)[1].first, 'settings');
    });

    testWidgets('of the last one out of the bar is refused', (tester) async {
      await session.setNavigation(
        const NavigationLayout(bar: ['files']),
        onDevice: false,
      );
      await pump(tester);
      await dragTo(tester, 'files', rowTop(tester, 'quicknote') + 4);
      expect(find.text(AppStrings.navigationLastInBar), findsOne);
      expect(previewed(tester), ['files']);
    });

    testWidgets('into an empty section, which keeps its title and a line', (
      tester,
    ) async {
      await pump(tester);
      await choose(tester, 'search', 'more');
      await choose(tester, 'quicknote', 'more');
      expect(sectionsShown(tester).last, isEmpty);
      expect(find.text(AppStrings.navigationNothingHidden), findsOne);

      final line = find.byKey(const Key('navigation-empty-hidden'));
      await dragTo(tester, 'study', tester.getTopLeft(line).dy + 8);
      expect(sectionsShown(tester).last, ['study']);
      expect(line, findsNothing);
    });

    testWidgets('the moves of a screen reader are the same, and a title has '
        'nowhere to go', (tester) async {
      await pump(tester);
      final list = tester.widget<ReorderableListView>(
        find.byKey(const Key('navigation-layout-list')),
      );
      // The title of More, asked up over Journal.
      list.onReorderItem!(5, 4);
      await tester.pumpAndSettle();
      expect((await session.navigation).library, isNull);
      // Journal down, over that title: under More.
      list.onReorderItem!(4, 5);
      await tester.pumpAndSettle();
      expect(sectionsShown(tester)[1].first, 'journal');
    });
  });

  group('the menu', () {
    testWidgets('moves a place without dragging', (tester) async {
      await pump(tester);
      await choose(tester, 'todo', 'more');
      expect(sectionsShown(tester)[1], [
        'todo',
        'shelf',
        'study',
        'projects',
        'statistics',
        'settings',
      ]);
      await choose(tester, 'study', 'bar');
      expect(sectionsShown(tester).first, [
        'home',
        'files',
        'journal',
        'study',
      ]);
      await choose(tester, 'study', 'up');
      expect(sectionsShown(tester).first, [
        'home',
        'files',
        'study',
        'journal',
      ]);
      await choose(tester, 'home', 'down');
      expect(sectionsShown(tester).first, [
        'files',
        'home',
        'study',
        'journal',
      ]);
      await choose(tester, 'home', 'hidden');
      expect(sectionsShown(tester).last, ['home', 'search', 'quicknote']);
      expect(previewed(tester), ['files', 'study', 'journal']);
      expect((await session.navigation).library?.bar, [
        'files',
        'study',
        'journal',
      ]);
    });

    testWidgets('leaves out where the place is, and says what cannot be', (
      tester,
    ) async {
      await pump(tester);
      await openMenu(tester, 'shelf');
      expect(find.byKey(const Key('navigation-move-more')), findsNothing);
      expect(entry(tester, 'bar').enabled, isFalse);
      expect(find.text(AppStrings.navigationBarFull), findsOne);
      expect(entry(tester, 'hidden').enabled, isTrue);
      expect(entry(tester, 'up').enabled, isFalse);
      expect(entry(tester, 'down').enabled, isTrue);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      await openMenu(tester, 'search');
      expect(entry(tester, 'bar').enabled, isFalse);
      expect(
        find.text(AppStrings.navigationNotInBar(AppStrings.tabSearch)),
        findsOne,
      );
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      await session.setNavigation(
        const NavigationLayout(bar: ['files']),
        onDevice: false,
      );
      session.notify();
      await tester.pumpAndSettle();
      await openMenu(tester, 'files');
      expect(entry(tester, 'more').enabled, isFalse);
      expect(entry(tester, 'hidden').enabled, isFalse);
      expect(find.text(AppStrings.navigationLastInBar), findsExactly(2));
      expect(entry(tester, 'up').enabled, isFalse);
      expect(entry(tester, 'down').enabled, isFalse);
    });
  });

  testWidgets('it fits a narrow phone with large text, the menu too', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.6;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    session.features.value = const Features()
        .withSwitch(LibraryFeature.todo, on: false)
        .withSwitch(LibraryFeature.journal, on: false);
    await pump(tester, size: const Size(320, 2600));
    expect(tester.takeException(), isNull);
    for (final d in shellDestinations()) {
      final row = find.byKey(Key('navigation-row-${d.name}'));
      expect(tester.getSize(row).height, greaterThanOrEqualTo(48));
    }
    expect(
      tester.getSize(find.byKey(const Key('navigation-menu-home'))),
      const Size(48, 48),
    );
    await openMenu(tester, 'search');
    expect(tester.takeException(), isNull);
  });

  test('a layout that hides all but Settings shows the first back (#667)', () {
    final names = [for (final d in shellDestinations()) d.name];
    final layout = NavigationLayout(
      order: names,
      hidden: {
        for (final n in names)
          if (!lockedDestinations.contains(n)) n,
      },
    );
    expect(
      [for (final d in visibleDestinations(layout)) d.name],
      [names.first, 'settings'],
    );
  });

  testWidgets('only on this device keeps the layout on the device', (
    tester,
  ) async {
    await session.setNavigation(
      const NavigationLayout(hidden: {'todo'}, order: ['todo']),
      onDevice: false,
    );
    await pump(tester);

    await tester.tap(find.text('Only on this device'));
    await tester.pumpAndSettle();
    await choose(tester, 'journal', 'hidden');

    var saved = await session.navigation;
    expect(saved.library?.hidden, {'todo'}, reason: 'the library untouched');
    expect(saved.library?.bar, isNull);
    expect(saved.device?.hidden, {'todo', 'journal', 'search', 'quicknote'});
    expect(saved.device?.bar, ['home', 'files', 'shelf']);

    await tester.tap(find.text('This library'));
    await tester.pumpAndSettle();
    saved = await session.navigation;
    expect(saved.device, isNull);
    expect(previewed(tester), ['home', 'files', 'journal', 'shelf']);
  });

  testWidgets('a wide window previews the rail beside the list', (
    tester,
  ) async {
    await pump(tester, size: const Size(1200, 800));
    expect(find.byType(PhoneBarView), findsNothing);
    List<String> rail() => [
      for (final d
          in tester.widget<ShellRail>(find.byType(ShellRail)).destinations)
        d.name,
    ];
    expect(rail(), [...defaults[0], ...defaults[1]]);
    // All but the hidden, in the order of the page.
    await choose(tester, 'files', 'hidden');
    await choose(tester, 'search', 'more');
    expect(rail(), [
      'home',
      'todo',
      'journal',
      'shelf',
      'study',
      'projects',
      'statistics',
      'search',
      'settings',
    ]);
  });

  testWidgets('the start is chosen among the shown, and a hidden one says '
      'which took its place (#706)', (tester) async {
    await pump(tester);
    await tester.tap(find.byKey(const Key('navigation-start')));
    await tester.pumpAndSettle();
    // Settings and the quick note are no place to open on.
    expect(find.byKey(const Key('navigation-start-settings')), findsNothing);
    expect(find.byKey(const Key('navigation-start-quicknote')), findsNothing);
    await tester.tap(find.byKey(const Key('navigation-start-home')).last);
    await tester.pumpAndSettle();
    expect((await session.navigation).library?.start, 'home');

    await choose(tester, 'home', 'hidden');
    final saved = (await session.navigation).library!;
    expect(saved.start, 'home', reason: 'kept, to come back with Home');
    expect(saved.hidden, {'home', 'search', 'quicknote'});
    expect(
      find.text(
        AppStrings.navigationStartHidden(
          AppStrings.tabHome,
          AppStrings.tabFiles,
        ),
      ),
      findsOne,
    );
    expect(
      find.byKey(const Key('navigation-start-home')),
      findsNothing,
      reason: 'a hidden destination cannot be picked',
    );
  });

  // #1109: the two layers. A feature that is off greys the row, at the end
  // of the page with the link to Features, and writes nothing.
  group('a feature that is off', () {
    Future<void> turnOff(WidgetTester tester, LibraryFeature feature) async {
      session.features.value = const Features().withSwitch(feature, on: false);
      await tester.pumpAndSettle();
    }

    testWidgets('stands apart, greyed, with the link to Features', (
      tester,
    ) async {
      final opened = <bool>[];
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await session.setNavigation(
        const NavigationLayout(order: ['search', 'files', 'todo']),
        onDevice: false,
      );
      await tester.pumpWidget(
        MaterialApp(
          home: SettingsNavigationLayoutScreen(
            controller: session,
            openFeatures: () => opened.add(true),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await turnOff(tester, LibraryFeature.todo);

      final row = find.byKey(const Key('navigation-row-todo'));
      expect(row, findsOne);
      expect(find.text(AppStrings.featureOffInLibrary), findsOne);
      final title = find.byKey(const Key('navigation-section-off'));
      expect(
        tester.getTopLeft(row).dy,
        greaterThan(tester.getTopLeft(title).dy),
      );
      expect(
        find.descendant(of: row, matching: find.byIcon(Icons.drag_handle)),
        findsNothing,
      );
      expect(find.byKey(const Key('navigation-menu-todo')), findsNothing);

      await tester.tap(find.byKey(const Key('navigation-features-todo')));
      expect(opened, [true]);
    });

    testWidgets('is left out of the preview, and nothing is written', (
      tester,
    ) async {
      await pump(tester);
      expect(previewed(tester), contains('todo'));
      await turnOff(tester, LibraryFeature.todo);

      expect(previewed(tester), isNot(contains('todo')));
      expect((await session.navigation).library, isNull);
      expect((await session.navigation).device, isNull);

      session.features.value = const Features();
      await tester.pumpAndSettle();
      expect(previewed(tester), contains('todo'));
      expect(sectionsShown(tester), defaults);
    });

    testWidgets('keeps the section it was put in, to come back to', (
      tester,
    ) async {
      await pump(tester);
      await choose(tester, 'todo', 'hidden');
      await turnOff(tester, LibraryFeature.todo);
      await choose(tester, 'files', 'up');

      expect((await session.navigation).library?.hidden, contains('todo'));
      session.features.value = const Features();
      await tester.pumpAndSettle();
      expect(sectionsShown(tester).last, contains('todo'));
      expect(previewed(tester), isNot(contains('todo')));
    });

    testWidgets('Opens on is chosen among what is shown', (tester) async {
      await session.setNavigation(
        const NavigationLayout(
          order: ['todo', 'files', 'settings'],
          start: 'todo',
        ),
        onDevice: false,
      );
      await pump(tester);
      expect(
        tester
            .widget<MenuChoiceButton<ShellTab>>(
              find.byKey(const Key('navigation-start')),
            )
            .value,
        ShellTab.todo,
      );
      await turnOff(tester, LibraryFeature.todo);
      expect(
        tester
            .widget<MenuChoiceButton<ShellTab>>(
              find.byKey(const Key('navigation-start')),
            )
            .value,
        ShellTab.files,
      );
    });
  });

  testWidgets('the settings search finds the phone bar', (tester) async {
    tester.view.physicalSize = const Size(1200, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: SettingsTab(controller: session)),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('settings-search-field')),
      AppStrings.navigationPhoneBar,
    );
    await tester.pump(const Duration(milliseconds: 250));
    await tester.pumpAndSettle();
    final found = find.byKey(
      const Key('settings-search-navigation-phone-bar-setting'),
    );
    expect(found, findsOne);
    await tester.tap(found);
    await tester.pumpAndSettle();
    expect(find.byKey(SettingsKeys.navigationPhoneBar), findsOne);
  });
}

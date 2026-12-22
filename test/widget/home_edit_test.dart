// #535: editing the Home in place — on the desktop's grid, in the phone's
// column at sizes of its own — and where each change is kept.
import 'dart:ui' show GestureSettings;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/app.dart';
import 'package:niman/src/home/home_layout.dart';
import 'package:niman/src/home/home_phone_size.dart';
import 'package:niman/src/home/home_tile.dart';
import 'package:niman/src/home/home_tile_move.dart';
import 'package:niman/src/library/library_state.dart';
import 'package:niman/src/search/search_repo.dart';
import 'package:niman/src/todo/todo_source.dart';
import 'package:niman/src/ui/home/home_screen.dart';
import 'package:niman/src/ui/strings.dart';

import '../fakes/fake_library_session.dart';
import '../fakes/fake_todo_source.dart';
import '../fakes/shell_harness.dart';

const _phone = Size(390, 844);
// Wide enough that the Home's pane holds the grid (#712: Home is a pane
// tab on a wide window, and the grid needs HomeGridMetrics.minWidth).
const _desktop = Size(1600, 900);

void main() {
  late FakeLibrarySession controller;
  late FakeFilePicker filePicker;

  setUp(() {
    controller = FakeLibrarySession();
    filePicker = useFakeFilePicker();
  });

  Future<void> open(WidgetTester tester, Size size) async {
    setSurfaceSize(tester, size);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          librarySessionProvider.overrideWithValue(controller),
          todoSourceFactoryProvider.overrideWithValue((_) => FakeTodoSource()),
        ],
        child: const NimanApp(),
      ),
    );
    await tester.pump();
    await openLibrary(tester, filePicker);
    await tester.tap(
      find.byKey(Key(size == _desktop ? 'rail-home' : 'tab-home')),
    );
    await settle(tester);
    await tester.tap(find.byKey(const Key('home-edit')));
    await settle(tester);
  }

  HomeTile saved(String id) => controller.libraryHome![id]!;

  group('desktop', () {
    testWidgets('a tile dragged down a row lands there', (tester) async {
      await open(tester, _desktop);
      expect(find.byKey(const Key('home-add-panel')), findsOne);

      await tester.drag(
        find.byKey(const Key('home-drag-pinned')),
        const Offset(0, 124),
        kind: PointerDeviceKind.mouse,
      );
      await settle(tester);
      expect(saved('pinned').cell, (x: 2, y: 3, w: 2, h: 1));
    });

    testWidgets('a drag the pointer cancels leaves the tile (#686)', (
      tester,
    ) async {
      await open(tester, _desktop);
      final gesture = await tester.startGesture(
        tester.getCenter(find.byKey(const Key('home-drag-pinned'))),
        kind: PointerDeviceKind.mouse,
      );
      for (var i = 0; i < 6; i++) {
        await gesture.moveBy(const Offset(0, 24));
        await tester.pump();
      }
      await gesture.cancel();
      await settle(tester);

      expect(controller.libraryHome, isNull, reason: 'nothing written');
    });

    testWidgets('a tile drawn settled is dropped from where it is drawn '
        '(#681)', (tester) async {
      // A tile with no cell yet, as a merge can leave one: drawn at the
      // foot, stored a million rows down.
      final pinned = HomeLayout.defaults['pinned']!;
      controller.libraryHome = HomeLayout.defaults.put(
        pinned.copyWith(cell: (x: 0, y: HomeTile.unplaced, w: 2, h: 1)),
      );
      await open(tester, _desktop);

      await tester.drag(
        find.byKey(const Key('home-drag-pinned')),
        const Offset(0, -124),
        kind: PointerDeviceKind.mouse,
      );
      await settle(tester);

      expect(
        saved('pinned').cell.y,
        lessThan(20),
        reason: 'a row above the foot, not a million rows down',
      );
    });

    testWidgets('a corner dragged right makes the tile wider', (tester) async {
      await open(tester, _desktop);
      // A column and its gap, whatever the pane the Home is drawn in is
      // wide (#712): the drag is a column, not a fixed number of pixels.
      final column = tester
          .getSize(find.byKey(const Key('home-tile-recent')))
          .width;
      await tester.drag(
        find.byKey(const Key('home-resize-recent')),
        Offset(column + 12, 0),
        kind: PointerDeviceKind.mouse,
      );
      await settle(tester);
      expect(saved('recent').cell.w, 2);
      final journal = saved('journalToday').cell;
      final recent = saved('recent').cell;
      expect(
        journal.y >= recent.y + recent.h || journal.y + journal.h <= recent.y,
        isTrue,
        reason: 'the tile it grew into moved out of its way',
      );
    });

    testWidgets('a hidden tile waits in the panel and comes back', (
      tester,
    ) async {
      await open(tester, _desktop);
      await tester.tap(find.byKey(const Key('home-hide-tasksDue')));
      await settle(tester);
      expect(saved('tasksDue').hidden, isTrue);
      expect(find.byKey(const Key('home-edit-tasksDue')), findsNothing);

      await tester.tap(find.byKey(const Key('home-show-tasksDue')));
      await settle(tester);
      expect(saved('tasksDue').hidden, isFalse);
      expect(find.byKey(const Key('home-edit-tasksDue')), findsOne);
    });

    testWidgets('a kind is added from the panel, once', (tester) async {
      await open(tester, _desktop);
      await tester.ensureVisible(find.byKey(const Key('home-add-topTags')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('home-add-topTags')));
      await settle(tester);
      expect(saved('topTags').hidden, isFalse);
      final row = tester.widget<ListTile>(
        find.byKey(const Key('home-add-topTags')),
      );
      expect(row.enabled, isFalse, reason: 'a Home holds one');
    });

    testWidgets('the menu moves a tile without a pointer', (tester) async {
      await open(tester, _desktop);
      final before = HomeLayout.defaults['actions']!.cell;
      await tester.tap(find.byKey(const Key('home-move-actions')));
      await settle(tester);
      await tester.tap(find.text('Wider').last);
      await settle(tester);
      expect(saved('actions').cell.w, before.w + 1);
    });

    testWidgets('only on this device, and back to the library', (tester) async {
      await open(tester, _desktop);
      await tester.tap(find.text('Only on this device'));
      await settle(tester);
      expect(controller.deviceHome, isNotNull);

      await tester.tap(find.byKey(const Key('home-hide-pinned')));
      await settle(tester);
      expect(controller.deviceHome!['pinned']!.hidden, isTrue);
      expect(controller.libraryHome, isNull, reason: 'library untouched');

      await tester.tap(find.text('This library'));
      await settle(tester);
      await tester.tap(
        find.byKey(const Key('home-use-library-dialog-confirm')),
      );
      await settle(tester);
      expect(controller.deviceHome, isNull);
      expect(find.byKey(const Key('home-edit-pinned')), findsOne);
    });

    testWidgets('reset asks, then puts the defaults back', (tester) async {
      controller.libraryHome = HomeLayout.defaults.hide('pinned');
      await open(tester, _desktop);
      await tester.tap(find.byKey(const Key('home-reset')));
      await settle(tester);
      await tester.tap(find.byKey(const Key('home-reset-dialog-confirm')));
      await settle(tester);
      expect(controller.libraryHome, HomeLayout.defaults);
    });

    testWidgets('done leaves the editor for the Home', (tester) async {
      await open(tester, _desktop);
      await tester.tap(find.byKey(const Key('home-edit-done')));
      await settle(tester);
      expect(find.byKey(const Key('home-add-panel')), findsNothing);
      expect(find.byKey(const Key('home-tile-actions')), findsOne);
    });
  });

  group('phone', () {
    Finder tile(String id) => find.byKey(Key('home-edit-$id'));
    Finder handle(String id) => find.byKey(Key('home-resize-$id'));

    /// The Home's own scroll position.
    ScrollPosition page(WidgetTester tester) => tester
        .state<ScrollableState>(
          find
              .descendant(
                of: find.byKey(const Key('home-screen')),
                matching: find.byType(Scrollable),
              )
              .first,
        )
        .position;

    /// Brings [what] to the middle of the page: off its edges, where a held
    /// tile scrolls it.
    Future<void> reveal(WidgetTester tester, Finder what) async {
      await Scrollable.ensureVisible(tester.element(what), alignment: 0.5);
      await tester.pump();
    }

    /// Drags [what] by [by] with a finger, in steps; held a moment first
    /// with [hold]. The finger is left down with [up] false.
    Future<TestGesture> finger(
      WidgetTester tester,
      Finder what,
      Offset by, {
      bool hold = false,
      bool up = true,
    }) async {
      await reveal(tester, what);
      final gesture = await tester.startGesture(tester.getCenter(what));
      await tester.pump(hold ? kLongPressTimeout * 2 : Duration.zero);
      for (var i = 0; i < 10; i++) {
        await gesture.moveBy(by / 10);
        await tester.pump();
      }
      if (up) {
        await gesture.up();
        await settle(tester);
      }
      return gesture;
    }

    Future<void> menu(WidgetTester tester, String id, String move) async {
      await reveal(tester, find.byKey(Key('home-move-$id')));
      await tester.tap(find.byKey(Key('home-move-$id')));
      await settle(tester);
      await tester.tap(find.byKey(Key('home-menu-$move')));
      await settle(tester);
    }

    testWidgets('the pencil shows the real tiles, and writes nothing', (
      tester,
    ) async {
      await open(tester, _phone);
      expect(tile('actions'), findsOne);
      expect(find.byKey(const Key('home-tile-recent')), findsOne);
      expect(tester.getSize(handle('actions')), const Size(48, 48));
      await finger(tester, handle('recent'), const Offset(4, 10));
      await finger(tester, tile('recent'), const Offset(0, 10), hold: true);
      page(tester).jumpTo(0);
      await tester.pump();
      await tester.tap(find.byKey(const Key('home-edit-done')));
      await settle(tester);
      expect(tile('actions'), findsNothing);
      expect(find.byKey(const Key('home-tile-actions')), findsOne);
      expect(controller.libraryHome, isNull, reason: 'nothing was changed');
    });

    testWidgets('the + leaves the corners to the tiles meanwhile', (
      tester,
    ) async {
      await open(tester, _phone);
      expect(find.byKey(const Key('shell-tab-fab')), findsNothing);
      await tester.tap(find.byKey(const Key('home-edit-done')));
      await settle(tester);
      expect(find.byKey(const Key('shell-tab-fab')), findsOne);
    });

    testWidgets('Back ends the editing and stays on the Home', (tester) async {
      await open(tester, _phone);
      await tester.binding.handlePopRoute();
      await settle(tester);
      expect(tile('actions'), findsNothing);
      expect(find.byKey(const Key('home-tile-actions')), findsOne);
      expect(find.byKey(const Key('home-edit')).hitTestable(), findsOne);
    });

    testWidgets('Back of another place does not wait for the editing', (
      tester,
    ) async {
      await open(tester, _phone);
      await tester.tap(find.byKey(const Key('tab-files')));
      await settle(tester);
      await tester.tap(find.byKey(const Key('tab-home')));
      await settle(tester);
      expect(tile('actions'), findsOne, reason: 'still being edited');
      await tester.tap(find.byKey(const Key('tab-files')));
      await settle(tester);
      expect(
        tester
            .widgetList<PopScope<Object?>>(
              find.descendant(
                of: find.byType(HomeScreen, skipOffstage: false),
                matching: find.byType(PopScope<Object?>, skipOffstage: false),
                skipOffstage: false,
              ),
            )
            .every((scope) => scope.canPop),
        isTrue,
      );
    });

    testWidgets('the corner dragged in halves a tile, dragged down makes it '
        'taller; the grid stays', (tester) async {
      await open(tester, _phone);
      final before = HomeLayout.defaults['journalToday']!.cell;
      final full = tester.getSize(tile('journalToday'));
      await finger(tester, handle('journalToday'), Offset(-full.width / 2, 0));
      expect(saved('journalToday').phoneSize, (columns: 1, rows: 2));
      final half = tester.getSize(tile('journalToday'));
      expect(half.width, (full.width - 12) / 2);
      expect(half.height, full.height);

      await finger(tester, handle('journalToday'), const Offset(0, 124));
      expect(saved('journalToday').phoneSize, (columns: 1, rows: 3));
      expect(tester.getSize(tile('journalToday')).height, full.height + 124);
      expect(saved('journalToday').cell, before);
      for (final t in HomeLayout.defaults.tiles) {
        expect(saved(t.id).cell, t.cell, reason: t.id);
      }
    });

    testWidgets('an outline shows the size it will have, by whole columns and '
        'rows', (tester) async {
      await open(tester, _phone);
      final full = tester.getRect(tile('journalToday'));
      final gesture = await finger(
        tester,
        handle('journalToday'),
        Offset(-full.width * 0.4, 90),
        up: false,
      );
      final scrolled = Offset(0, page(tester).pixels);
      final ghost = tester.getRect(find.byKey(const Key('home-drop-ghost')));
      expect(ghost.topLeft, full.topLeft - scrolled);
      expect(ghost.width, (full.width - 12) / 2);
      expect(ghost.height, full.height + 124);
      final held = tester.getRect(tile('journalToday'));
      expect(held.width, closeTo(full.width * 0.6, 20), reason: 'follows');
      expect(controller.libraryHome, isNull, reason: 'not before the drop');

      // Back to where it was: a drop there is no change.
      await gesture.moveBy(Offset(full.width * 0.4, -90));
      await tester.pump();
      await gesture.up();
      await settle(tester);
      expect(controller.libraryHome, isNull);
      expect(find.byKey(const Key('home-drop-ghost')), findsNothing);
    });

    testWidgets('a tile in the right column grows from its left corner', (
      tester,
    ) async {
      controller.libraryHome = const HomeLayout([
        HomeTile(
          id: 'recent',
          kind: HomeTileKind.recent,
          cell: (x: 0, y: 0, w: 1, h: 2),
          at: 0,
          phoneColumns: 1,
        ),
        HomeTile(
          id: 'pinned',
          kind: HomeTileKind.pinned,
          cell: (x: 1, y: 0, w: 1, h: 1),
          at: 1,
          phoneColumns: 1,
        ),
      ]);
      await open(tester, _phone);
      final right = tester.getRect(tile('pinned'));
      expect(right.left, greaterThan(tester.getRect(tile('recent')).right));
      expect(tester.getRect(handle('pinned')).left, right.left);
      expect(
        tester.getRect(handle('recent')).right,
        tester.getRect(tile('recent')).right,
      );
      await finger(tester, handle('pinned'), const Offset(-150, 0));
      expect(saved('pinned').phoneSize, (columns: 2, rows: 1));
      expect(
        tester.getRect(tile('pinned')).top,
        greaterThan(tester.getRect(tile('recent')).bottom),
      );
    });

    testWidgets('a drag from the corner beats the scroll at the slop of the '
        'device', (tester) async {
      // Android gives its scroll views a smaller slop than the framework's.
      tester.view.gestureSettings = const GestureSettings(physicalTouchSlop: 4);
      addTearDown(tester.view.resetGestureSettings);
      await open(tester, _phone);
      await reveal(tester, handle('journalToday'));
      final before = page(tester).pixels;
      await finger(tester, handle('journalToday'), const Offset(0, -124));
      expect(page(tester).pixels, before);
      expect(saved('journalToday').phoneSize, (columns: 2, rows: 1));
    });

    testWidgets('a swipe over a tile scrolls; held first, it moves the tile', (
      tester,
    ) async {
      await open(tester, _phone);
      await finger(tester, tile('journalToday'), const Offset(0, -200));
      expect(page(tester).pixels, greaterThan(100));
      expect(controller.libraryHome, isNull);
      page(tester).jumpTo(0);
      await tester.pump();

      await finger(tester, tile('tasksDue'), const Offset(0, -220), hold: true);
      final order = controller.libraryHome!.column.map((t) => t.id).toList();
      expect(
        order.indexOf('tasksDue'),
        lessThan(order.indexOf('journalToday')),
      );
      expect(saved('tasksDue').cell, HomeLayout.defaults['tasksDue']!.cell);
    });

    testWidgets('a half tile is moved to the other side', (tester) async {
      controller.libraryHome = HomeLayout([
        for (final (i, id) in ['recent', 'pinned'].indexed)
          HomeTile(
            id: id,
            kind: HomeTileKind.values.byName(id),
            cell: (x: i, y: 0, w: 1, h: 1),
            at: i,
            phoneColumns: 1,
          ),
      ]);
      await open(tester, _phone);
      await finger(tester, tile('recent'), const Offset(170, 0), hold: true);
      expect(controller.libraryHome!.column.map((t) => t.id), [
        'pinned',
        'recent',
      ]);
      expect(
        tester.getRect(tile('recent')).left,
        greaterThan(tester.getRect(tile('pinned')).right),
      );
    });

    testWidgets('a tile held at the edge scrolls the page under it', (
      tester,
    ) async {
      await open(tester, _phone);
      final gesture = await finger(
        tester,
        tile('actions'),
        Offset.zero,
        hold: true,
        up: false,
      );
      final screen = tester.getRect(find.byKey(const Key('home-screen')));
      await gesture.moveTo(Offset(200, screen.bottom - 4));
      final end = page(tester).maxScrollExtent;
      for (var i = 0; i < 600 && page(tester).pixels < end / 2; i++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
      expect(page(tester).pixels, greaterThanOrEqualTo(end / 2));
      expect(
        tester.getRect(tile('actions')).bottom,
        greaterThan(screen.bottom - 200),
        reason: 'it stays under the finger',
      );
      await gesture.up();
      await settle(tester);
      final order = controller.libraryHome!.column.map((t) => t.id).toList();
      expect(order.indexOf('actions'), greaterThan(2));
    });

    testWidgets('a drag taken away leaves the Home as it was (#686)', (
      tester,
    ) async {
      await open(tester, _phone);
      for (final what in [tile('tasksDue'), handle('journalToday')]) {
        final gesture = await finger(
          tester,
          what,
          const Offset(-150, -200),
          hold: true,
          up: false,
        );
        expect(find.byKey(const Key('home-drop-ghost')), findsOne);
        await gesture.cancel();
        await settle(tester);
        expect(find.byKey(const Key('home-drop-ghost')), findsNothing);
      }
      expect(controller.libraryHome, isNull);
    });

    testWidgets('a tile a sync hides while it is dragged stays hidden', (
      tester,
    ) async {
      await open(tester, _phone);
      final gesture = await finger(
        tester,
        handle('journalToday'),
        const Offset(0, 124),
        up: false,
      );
      expect(find.byKey(const Key('home-drop-ghost')), findsOne);

      final synced = HomeLayout.defaults.hide('journalToday').hide('pinned');
      controller
        ..libraryHome = synced
        ..notify();
      await settle(tester);
      await gesture.moveBy(const Offset(0, 12));
      await tester.pump();
      expect(find.byKey(const Key('home-drop-ghost')), findsNothing);
      await gesture.up();
      await settle(tester);
      expect(controller.libraryHome, synced, reason: 'nothing written');
    });

    testWidgets('a step of the menu is made on the tile as a sync left it', (
      tester,
    ) async {
      await open(tester, _phone);
      Future<void> choose(String id, HomeLayout synced) async {
        await reveal(tester, find.byKey(Key('home-move-$id')));
        await tester.tap(find.byKey(Key('home-move-$id')));
        await settle(tester);
        controller
          ..libraryHome = synced
          ..notify();
        await settle(tester);
        await tester.tap(find.byKey(const Key('home-menu-taller')));
        await settle(tester);
      }

      // Made half as wide elsewhere: it stays so, a row taller.
      final tasks = HomeLayout.defaults['tasksDue']!;
      await choose(
        'tasksDue',
        HomeLayout.defaults.put(tasks.sizedOnPhone((columns: 1, rows: 1))),
      );
      expect(saved('tasksDue').phoneSize, (columns: 1, rows: 2));

      // Hidden elsewhere: it is not put back.
      final hidden = controller.libraryHome!.hide('actions');
      await choose('actions', hidden);
      expect(controller.libraryHome, hidden);
    });

    testWidgets('a second finger does not take over a drag', (tester) async {
      await open(tester, _phone);
      final first = await finger(
        tester,
        handle('journalToday'),
        const Offset(0, 124),
        up: false,
      );
      final second = await tester.startGesture(
        tester.getCenter(handle('actions')),
        pointer: 7,
      );
      for (var i = 0; i < 5; i++) {
        await second.moveBy(const Offset(0, 12));
        await tester.pump();
      }
      await second.up();
      await tester.pump();
      expect(find.byKey(const Key('home-drop-ghost')), findsOne);
      await first.up();
      await settle(tester);
      expect(saved('journalToday').phoneSize, (columns: 2, rows: 3));
      expect(saved('actions').phoneSize, (columns: 2, rows: null));
    });

    testWidgets('the menu sizes and moves without a drag, what cannot be is '
        'disabled', (tester) async {
      await open(tester, _phone);
      await menu(tester, 'journalToday', 'narrower');
      expect(saved('journalToday').phoneSize, (columns: 1, rows: 2));
      await menu(tester, 'journalToday', 'taller');
      expect(saved('journalToday').phoneSize, (columns: 1, rows: 3));
      await menu(tester, 'journalToday', 'shorter');
      await menu(tester, 'journalToday', 'wider');
      expect(
        controller.libraryHome,
        HomeLayout.defaults,
        reason: 'back where it was: nothing of it is kept',
      );
      await menu(tester, 'journalToday', 'up');
      expect(controller.libraryHome!.column.first.id, 'journalToday');
      await menu(tester, 'journalToday', 'down');
      expect(controller.libraryHome!.column.first.id, 'actions');

      await tester.tap(find.byKey(const Key('home-move-actions')));
      await settle(tester);
      Map<String, bool> steps() => {
        for (final item in tester.widgetList<PopupMenuItem<HomeTileMove>>(
          find.byType(PopupMenuItem<HomeTileMove>),
        ))
          item.value!.name: item.enabled,
      };
      expect(steps(), {
        'wider': false,
        'narrower': true,
        'taller': true,
        'shorter': false,
        'up': false,
        'down': true,
      });
    });

    testWidgets('a calendar stops at the smallest it is any use at', (
      tester,
    ) async {
      controller.libraryHome = const HomeLayout([
        HomeTile(
          id: 'month',
          kind: HomeTileKind.journalCalendar,
          cell: (x: 0, y: 0, w: 1, h: 3),
          at: 0,
        ),
      ]);
      await open(tester, _phone);
      await finger(tester, handle('month'), const Offset(-250, -330));
      expect(saved('month').phoneSize, (columns: 2, rows: 2));
      await tester.tap(find.byKey(const Key('home-move-month')));
      await settle(tester);
      for (final move in ['narrower', 'shorter', 'wider', 'up', 'down']) {
        final item = tester.widget<PopupMenuItem<HomeTileMove>>(
          find.byKey(Key('home-menu-$move')),
        );
        expect(item.enabled, isFalse, reason: move);
      }
    });

    testWidgets('an actions tile is never shorter than its buttons', (
      tester,
    ) async {
      await open(tester, _phone);
      final fitted = tester.getSize(tile('actions')).height;
      // To one row, which its two rows of buttons do not fit in.
      await finger(tester, handle('actions'), const Offset(0, -100));
      expect(controller.libraryHome, isNull);
      expect(tester.getSize(tile('actions')).height, fitted);

      await menu(tester, 'actions', 'taller');
      final taller = tester.getSize(tile('actions')).height;
      expect(taller, greaterThan(fitted), reason: 'a step that shows');
      await menu(tester, 'actions', 'narrower');
      for (final id in ['note', 'journal', 'task']) {
        final button = tester.getRect(find.byKey(Key('home-action-$id')));
        final frame = tester.getRect(tile('actions'));
        expect(frame.contains(button.topLeft), isTrue, reason: id);
        expect(frame.contains(button.bottomRight), isTrue, reason: id);
      }
      await menu(tester, 'actions', 'wider');
      await menu(tester, 'actions', 'shorter');
      expect(tester.getSize(tile('actions')).height, fitted);
      expect(controller.libraryHome, HomeLayout.defaults);
    });

    testWidgets('a screen reader has the steps on the tile itself', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await open(tester, _phone);
      final node = tester.getSemantics(
        find
            .descendant(of: tile('actions'), matching: find.byType(Semantics))
            .first,
      );
      expect(node.label, AppStrings.homeTileActions);
      List<String> steps(SemanticsNode node) => [
        for (final id in node.getSemanticsData().customSemanticsActionIds!)
          CustomSemanticsAction.getAction(id)!.label!,
      ];
      expect(steps(node), [
        AppStrings.homeNarrower,
        AppStrings.homeTaller,
        AppStrings.homeMoveDown,
        AppStrings.homeTileHide,
      ]);
      final narrower = CustomSemanticsAction.getIdentifier(
        CustomSemanticsAction(label: AppStrings.homeNarrower),
      );
      node.owner!.performAction(
        node.id,
        SemanticsAction.customAction,
        narrower,
      );
      await settle(tester);
      expect(saved('actions').phoneSize.columns, 1);
      semantics.dispose();
    });

    testWidgets('a tile is hidden on every device, and shown again', (
      tester,
    ) async {
      await open(tester, _phone);
      await menu(tester, 'recent', 'narrower');
      await tester.ensureVisible(find.byKey(const Key('home-hide-recent')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('home-hide-recent')));
      await settle(tester);
      expect(saved('recent').hidden, isTrue);
      expect(tile('recent'), findsNothing);

      final show = find.byKey(const Key('home-show-recent'));
      await tester.ensureVisible(show);
      await tester.pump();
      await tester.tap(show);
      await settle(tester);
      expect(saved('recent').hidden, isFalse);
      expect(saved('recent').phoneSize.columns, 1, reason: 'as it was');
    });

    testWidgets('sizes set only on this device stay on it', (tester) async {
      await open(tester, _phone);
      await tester.tap(find.text('Only on this device'));
      await settle(tester);
      await menu(tester, 'journalToday', 'narrower');
      expect(controller.deviceHome!['journalToday']!.phoneSize.columns, 1);
      expect(controller.libraryHome, isNull);
      page(tester).jumpTo(0);
      await tester.pump();
      await tester.tap(find.byKey(const Key('home-reset')));
      await settle(tester);
      await tester.tap(find.byKey(const Key('home-reset-dialog-confirm')));
      await settle(tester);
      expect(controller.deviceHome, HomeLayout.defaults);
    });

    testWidgets("a phone's size leaves the desktop's grid as it was", (
      tester,
    ) async {
      await open(tester, _desktop);
      Map<String, Rect> rects() => {
        for (final t in HomeLayout.defaults.tiles)
          t.id: tester.getRect(tile(t.id)),
      };
      final before = rects();
      controller.libraryHome = HomeLayout([
        for (final t in HomeLayout.defaults.tiles)
          t.sizedOnPhone((columns: 1, rows: 4)),
      ]);
      await tester.tap(find.byKey(const Key('home-edit-done')));
      await settle(tester);
      await controller.createNote(parentPath: '', name: 'Moves the Home on');
      await settle(tester);
      await tester.tap(find.byKey(const Key('home-edit')));
      await settle(tester);
      expect(rects(), before);
      // And a tile moved there keeps the phone's size.
      await tester.tap(find.byKey(const Key('home-move-recent')));
      await settle(tester);
      await tester.tap(find.byKey(const Key('home-menu-wider')));
      await settle(tester);
      expect(saved('recent').cell.w, 2);
      expect(saved('recent').phoneSize, (columns: 1, rows: 4));
    });

    testWidgets('in a narrow pane a mouse drags at once', (tester) async {
      await open(tester, _phone);
      await reveal(tester, tile('tasksDue'));
      final gesture = await tester.startGesture(
        tester.getCenter(tile('tasksDue')),
        kind: PointerDeviceKind.mouse,
      );
      for (var i = 0; i < 10; i++) {
        await gesture.moveBy(const Offset(0, -25));
        await tester.pump();
      }
      await gesture.up();
      await settle(tester);
      final order = controller.libraryHome!.column.map((t) => t.id).toList();
      expect(
        order.indexOf('tasksDue'),
        lessThan(order.indexOf('journalToday')),
      );
      await tester.tapAt(
        tester.getCenter(tile('tasksDue')),
        buttons: kSecondaryButton,
        kind: PointerDeviceKind.mouse,
      );
      await settle(tester);
      await tester.tap(find.byKey(const Key('home-menu-hide-tasksDue')));
      await settle(tester);
      expect(saved('tasksDue').hidden, isTrue);
    });

    testWidgets('a pointer sets a tile in the inspector beside the grid, and '
        'a right click gives its menu (#712)', (tester) async {
      await open(tester, _desktop);
      await tester.ensureVisible(find.byKey(const Key('home-add-search')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('home-add-search')));
      await settle(tester);
      final searchId = controller.libraryHome!.tiles
          .firstWhere((t) => t.kind == HomeTileKind.search)
          .id;
      await tester.ensureVisible(find.byKey(Key('home-settings-$searchId')));
      await tester.pump();
      final id = controller.libraryHome!.tiles
          .firstWhere((t) => t.kind == HomeTileKind.search)
          .id;
      await tester.tap(find.byKey(Key('home-settings-$id')));
      await settle(tester);
      expect(find.byKey(const Key('home-tile-inspector')), findsOne);
      expect(find.byType(AlertDialog), findsNothing);
      await tester.enterText(
        find.byKey(const Key('home-search-title')),
        'Plans',
      );
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await settle(tester);
      expect(saved(id).title, 'Plans');

      await tester.tap(
        find.byKey(Key('home-drag-$id')),
        buttons: kSecondaryButton,
      );
      await settle(tester);
      await tester.tap(find.byKey(Key('home-menu-hide-$id')));
      await settle(tester);
      expect(saved(id).hidden, isTrue);
      expect(
        find.byKey(const Key('home-tile-inspector')),
        findsNothing,
        reason: 'a hidden tile is not inspected',
      );
    }, variant: TargetPlatformVariant.only(TargetPlatform.linux));

    testWidgets('a saved search is added, set and shown', (tester) async {
      await controller.createNote(parentPath: '', name: 'Plans');
      controller.searchHits = [
        const SearchHit(
          noteId: 0,
          path: 'Plans.md',
          title: 'Plans',
          snippet: '',
        ),
      ];
      await open(tester, _phone);
      final add = find.byKey(const Key('home-add-search'));
      await tester.ensureVisible(add);
      await settle(tester);
      await tester.tap(add);
      await settle(tester);
      final id = controller.libraryHome!.tiles
          .firstWhere((t) => t.kind == HomeTileKind.search)
          .id;

      final settings = find.byKey(Key('home-settings-$id'));
      await tester.ensureVisible(settings);
      await tester.pump();
      await tester.tap(settings);
      await settle(tester);
      await tester.enterText(
        find.byKey(const Key('home-search-title')),
        'Plans',
      );
      await tester.enterText(
        find.byKey(const Key('home-search-query')),
        'plans',
      );
      await tester.tap(find.byKey(const Key('home-search-save')));
      await settle(tester);
      expect(saved(id).query, 'plans');
      expect(saved(id).title, 'Plans');

      await tester.binding.handlePopRoute();
      await settle(tester);
      // Plans is a recent note too: the one wanted is the search's.
      final row = find.descendant(
        of: find.byKey(Key('home-tile-$id')),
        matching: find.byKey(const Key('home-note-Plans.md')),
      );
      await tester.scrollUntilVisible(
        row,
        200,
        scrollable: find
            .descendant(
              of: find.byKey(const Key('home-screen')),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      expect(row, findsOne);
    });
  });
}

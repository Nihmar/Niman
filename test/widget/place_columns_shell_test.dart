// The wide shell's places each have the column that suits them in the left
// island: the notes' tree, the search, the decks, the task views, the
// books' read states and catalogs. Home has none, and the island gives up
// its width. Every page and column opened stays mounted, and a move from one
// place to the next builds none of them again.
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/app.dart';
import 'package:niman/src/core/language.dart';
import 'package:niman/src/core/settings/library_features.dart';
import 'package:niman/src/core/settings/library_settings.dart';
import 'package:niman/src/library/library_state.dart';
import 'package:niman/src/shelf/grid/shelf_read_state.dart';
import 'package:niman/src/sync/sync_engine.dart';
import 'package:niman/src/sync/sync_status.dart';
import 'package:niman/src/todo/todo_source.dart';
import 'package:niman/src/ui/column_row.dart';
import 'package:niman/src/ui/hidden_slot.dart';
import 'package:niman/src/ui/home/home_screen.dart';
import 'package:niman/src/ui/journal/journal_column.dart';
import 'package:niman/src/ui/journal/journal_day_page.dart';
import 'package:niman/src/ui/note_tab_bar.dart';
import 'package:niman/src/ui/note_view.dart';
import 'package:niman/src/ui/rail/shell_rail.dart';
import 'package:niman/src/ui/search_screen.dart';
import 'package:niman/src/ui/shelf/shelf_column.dart';
import 'package:niman/src/ui/shelf/shelf_library_page.dart';
import 'package:niman/src/ui/shelf/shelf_place.dart';
import 'package:niman/src/ui/shelf/shelf_view.dart';
import 'package:niman/src/ui/shell_detail_pane.dart';
import 'package:niman/src/ui/shell_navigation.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/todo_column/todo_column.dart';
import 'package:niman/src/ui/todo_tab.dart';
import 'package:niman/src/ui/tree.dart';
import 'package:niman/src/ui/window_controller.dart';

import '../fakes/fake_library_session.dart';
import '../fakes/fake_sync_service.dart';
import '../fakes/fake_todo_source.dart';
import '../fakes/fake_window_controller.dart';
import '../fakes/shell_harness.dart';

void main() {
  late FakeLibrarySession controller;
  late FakeFilePicker filePicker;

  setUp(() {
    controller = FakeLibrarySession();
    filePicker = useFakeFilePicker();
  });

  Future<void> pumpWide(WidgetTester tester, {bool everyPlace = true}) async {
    if (everyPlace) await controller.showEveryPlace();
    setSurfaceSize(tester, const Size(1400, 900));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          librarySessionProvider.overrideWithValue(controller),
          todoSourceFactoryProvider.overrideWithValue(
            (_) => FakeTodoSource(todo: ['call the bank +home', 'buy bread']),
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
    await settle(tester);
  }

  Future<void> go(WidgetTester tester, String place) async {
    await tester.tap(find.byKey(Key('rail-$place')));
    await settle(tester);
  }

  final toggle = find.byKey(const Key('toggle-sidebar'));
  final treeHeader = find.byKey(const Key('tree-header'));
  final todoHeader = find.byKey(const Key('todo-header'));
  final shelfHeader = find.byKey(const Key('shelf-header'));
  final island = find.byKey(const Key('tree-island'));
  final panes = find.byKey(const Key('panes-island'));

  bool toggleEnabled(WidgetTester tester) =>
      tester.widget<IconButton>(toggle).onPressed != null;

  ShellTab place(WidgetTester tester) =>
      tester.widget<ShellRail>(find.byType(ShellRail)).current;

  testWidgets('each place shows its column', (tester) async {
    await pumpWide(tester);
    expect(treeHeader, findsOne);

    await go(tester, 'todo');
    expect(todoHeader, findsOne);
    expect(treeHeader, findsNothing);
    expect(find.byKey(const Key('todo-column-all')), findsOne);

    await go(tester, 'search');
    expect(find.byType(SearchScreen).hitTestable(), findsOne);
    expect(todoHeader, findsNothing);

    await go(tester, 'shelf');
    expect(shelfHeader, findsOne);
    expect(find.byKey(const Key('shelf-column-all')), findsOne);
    expect(find.byType(ShelfView), findsOne);
    expect(treeHeader, findsNothing);

    await go(tester, 'journal');
    expect(find.byKey(const Key('journal-header')), findsOne);
    expect(treeHeader, findsNothing);
    expect(find.byType(JournalDayPage), findsOne);

    await go(tester, 'files');
    expect(treeHeader, findsOne);
    expect(todoHeader, findsNothing);
  }, variant: desktopDensity);

  testWidgets('Home has no column: the island gives up its width, the toggle '
      'stays where it is, disabled', (tester) async {
    await pumpWide(tester);
    final toggleAt = tester.getRect(toggle);
    final panesAt = tester.getRect(panes);
    expect(toggleEnabled(tester), isTrue);

    await go(tester, 'home');
    expect(island, findsNothing);
    expect(find.byKey(const Key('tree-divider')), findsNothing);
    expect(tester.getRect(toggle), toggleAt);
    expect(toggleEnabled(tester), isFalse);
    expect(tester.getRect(panes).left, lessThan(panesAt.left));
    expect(
      tester.getRect(panes).right,
      greaterThanOrEqualTo(panesAt.right),
      reason: 'the dock is the notes',
    );

    // F9 has nothing to show or hide there, and the choice is as it was.
    await tester.sendKeyEvent(LogicalKeyboardKey.f9);
    await settle(tester);
    expect(island, findsNothing);
    await go(tester, 'files');
    expect(island, findsOne);
    expect(tester.getRect(panes), panesAt);
    expect(toggleEnabled(tester), isTrue);
  }, variant: desktopDensity);

  testWidgets("the notes' tabs stay where they are around every page", (
    tester,
  ) async {
    await pumpWide(tester);
    await tester.tap(noteRow('alpha.md'));
    await settle(tester);
    final add = find.byKey(const Key('tab-new'));
    final at = tester.getTopLeft(add);
    for (final page in ['home', 'todo', 'journal', 'files']) {
      await go(tester, page);
      expect(tester.getTopLeft(add), at, reason: page);
    }
  }, variant: desktopDensity);

  testWidgets('the choice to hide the column is remembered, and applies '
      'again at the next place with one', (tester) async {
    await pumpWide(tester);
    await tester.tap(toggle);
    await settle(tester);
    expect(island, findsNothing);

    await go(tester, 'home');
    expect(toggleEnabled(tester), isFalse);
    await go(tester, 'todo');
    expect(toggleEnabled(tester), isTrue);
    expect(todoHeader, findsNothing, reason: 'hidden, as it was left');

    await tester.tap(toggle);
    await settle(tester);
    expect(todoHeader, findsOne);
    await go(tester, 'home');
    await go(tester, 'files');
    expect(treeHeader, findsOne, reason: 'shown, as it was left');
  }, variant: desktopDensity);

  testWidgets('pressing the active Todo shows or hides its column, as F9 '
      'does', (tester) async {
    await pumpWide(tester);
    await go(tester, 'todo');
    expect(todoHeader, findsOne);

    await go(tester, 'todo');
    expect(todoHeader, findsNothing);
    expect(place(tester), ShellTab.todo, reason: 'still on Todo');
    await go(tester, 'todo');
    expect(todoHeader, findsOne);

    await tester.sendKeyEvent(LogicalKeyboardKey.f9);
    await settle(tester);
    expect(todoHeader, findsNothing);
    await tester.sendKeyEvent(LogicalKeyboardKey.f9);
    await settle(tester);
    expect(todoHeader, findsOne);
  }, variant: desktopDensity);

  testWidgets('a row of the Todo column filters the page beside it', (
    tester,
  ) async {
    await pumpWide(tester);
    await go(tester, 'todo');
    expect(find.textContaining('buy bread'), findsOne);

    await tester.tap(find.byKey(const Key('todo-column-+home')));
    await settle(tester);
    expect(find.textContaining('buy bread'), findsNothing);
    expect(find.textContaining('call the bank'), findsOne);
  }, variant: desktopDensity);

  testWidgets("the Books are a page in the pane with a chip, the notes' tabs "
      'where they were, and no slot of their own', (tester) async {
    await pumpWide(tester);
    await tester.tap(noteRow('alpha.md'));
    await settle(tester);
    final add = find.byKey(const Key('tab-new'));
    final at = tester.getTopLeft(add);
    final note = tester.state(find.byType(NoteView));

    await go(tester, 'shelf');
    expect(find.byKey(const Key('content-tab-shelf')), findsOne);
    expect(find.byKey(const Key('content-pane-shelf')), findsOne);
    expect(
      tester.getRect(find.byType(ShelfView)).left,
      tester.getRect(panes).left,
      reason: 'in the pane, beside the column and not over it',
    );
    expect(tester.getTopLeft(add), at);

    await go(tester, 'files');
    expect(tester.state(find.byType(NoteView)), same(note));
  }, variant: desktopDensity);

  testWidgets('the Books column shows or hides as the others do, and the '
      'page gives its header what the column does not offer', (tester) async {
    await pumpWide(tester);
    await go(tester, 'shelf');
    expect(find.byKey(const Key('shelf-state-all')), findsNothing);
    expect(find.byKey(const Key('shelf-catalogs')), findsNothing);
    final title = find.byKey(const Key('shelf-title'));
    final page = tester.getRect(find.byType(ShelfView));

    await go(tester, 'shelf');
    expect(shelfHeader, findsNothing);
    expect(place(tester), ShellTab.shelf, reason: 'still on the Books');
    for (final state in ['all', 'reading', 'unread', 'read']) {
      expect(find.byKey(Key('shelf-state-$state')), findsOne);
    }
    expect(find.byKey(const Key('shelf-catalogs')), findsOne);
    expect(tester.getRect(find.byType(ShelfView)).left, lessThan(page.left));
    expect(title, findsOne);

    await tester.sendKeyEvent(LogicalKeyboardKey.f9);
    await settle(tester);
    expect(shelfHeader, findsOne);
    expect(find.byKey(const Key('shelf-state-all')), findsNothing);
    expect(find.byKey(const Key('shelf-catalogs')), findsNothing);
    expect(tester.getRect(find.byType(ShelfView)), page);
  }, variant: desktopDensity);

  testWidgets('the Books header knows its column, the page built again while '
      'Home shows', (tester) async {
    await pumpWide(tester);
    await go(tester, 'shelf');
    await go(tester, 'home');
    tester.view.physicalSize = tester.view.physicalSize + const Offset(40, 0);
    await settle(tester);
    await go(tester, 'shelf');
    expect(shelfHeader, findsOne);
    expect(find.byKey(const Key('shelf-state-all')), findsNothing);
    expect(find.byKey(const Key('shelf-catalogs')), findsNothing);
  }, variant: desktopDensity);

  testWidgets('a row of the Books column sets what the page shows, and the '
      'selected row is the one the page matches', (tester) async {
    await pumpWide(tester);
    await go(tester, 'shelf');
    ColumnRow row(String state) =>
        tester.widget<ColumnRow>(find.byKey(Key('shelf-column-$state')));
    ShelfPlace placeOfShelf() => tester
        .widget<ShelfColumn>(find.byType(ShelfColumn, skipOffstage: false))
        .place;
    expect(row('all').selected, isTrue);

    await tester.tap(find.byKey(const Key('shelf-column-unread')));
    await settle(tester);
    expect(placeOfShelf().grid.filter.state, ShelfReadState.unread);
    expect(row('unread').selected, isTrue);
    expect(row('all').selected, isFalse);
    expect(
      tester.widget<Text>(find.byKey(const Key('shelf-title'))).data,
      AppStrings.shelfUnread,
    );
  }, variant: desktopDensity);

  testWidgets('Back leaves the Books page for the notes', (tester) async {
    await pumpWide(tester);
    await tester.tap(noteRow('alpha.md'));
    await settle(tester);
    await go(tester, 'shelf');
    expect(await tester.binding.handlePopRoute(), isTrue);
    await settle(tester);
    expect(place(tester), ShellTab.files);
    expect(find.byType(NoteView), findsOne);
  }, variant: desktopDensity);

  group('going round every place', () {
    /// The widgets whose instance and State a move must keep.
    final kept = <String, Finder>{
      'the tree': find.byType(NoteTree, skipOffstage: false),
      'the notes': find.byType(ShellDetailPane, skipOffstage: false),
      'the Todo column': find.byType(TodoColumn, skipOffstage: false),
      'the Todo page': find.byType(TodoTab, skipOffstage: false),
      'the Books column': find.byType(ShelfColumn, skipOffstage: false),
      'the Books page': find.byType(ShelfView, skipOffstage: false),
      'the Books grid': find.byType(ShelfLibraryPage, skipOffstage: false),
      'Home': find.byType(HomeScreen, skipOffstage: false),
      'the Journal column': find.byType(JournalColumn, skipOffstage: false),
      'the Journal page': find.byType(JournalDayPage, skipOffstage: false),
      'the search': find.byType(SearchScreen, skipOffstage: false),
    };

    Future<void> visitAll(WidgetTester tester) async {
      await tester.tap(noteRow('alpha.md'));
      await settle(tester);
      for (final name in [
        'search',
        'todo',
        'shelf',
        'home',
        'journal',
        'files',
      ]) {
        await go(tester, name);
      }
    }

    testWidgets('keeps every page and column mounted once, in its State', (
      tester,
    ) async {
      await pumpWide(tester);
      await visitAll(tester);
      for (final MapEntry(:key, value: finder) in kept.entries) {
        expect(finder, findsOne, reason: '$key is mounted, and once');
      }
      final mounted = {
        for (final MapEntry(:key, value: finder) in kept.entries)
          key: tester.element(finder),
      };
      final note = tester.state(find.byType(NoteView, skipOffstage: false));
      final tabs = tester.getRect(find.byKey(const Key('note-tab-0')));

      for (final name in [
        'todo',
        'shelf',
        'home',
        'journal',
        'search',
        'files',
      ]) {
        await go(tester, name);
        for (final MapEntry(:key, value: finder) in kept.entries) {
          expect(finder, findsOne, reason: '$name: $key');
          expect(
            tester.element(finder),
            same(mounted[key]),
            reason: '$name: $key',
          );
        }
      }
      // The notes' tabs are where they were, the note the one it was.
      expect(tester.state(find.byType(NoteView)), same(note));
      expect(tester.getRect(find.byKey(const Key('note-tab-0'))), tabs);
      expect(controller.workspace.activePath, 'alpha.md');
    }, variant: desktopDensity);

    testWidgets('builds none of them again: their widgets are the instances '
        'they were', (tester) async {
      await pumpWide(tester);
      await visitAll(tester);
      final built = {
        for (final MapEntry(:key, value: finder) in kept.entries)
          key: tester.widget(finder),
      };

      for (final name in [
        'todo',
        'shelf',
        'home',
        'journal',
        'search',
        'files',
      ]) {
        await go(tester, name);
        for (final MapEntry(:key, value: finder) in kept.entries) {
          expect(
            tester.widget(finder),
            same(built[key]),
            reason: '$name: $key was built again',
          );
        }
      }
    }, variant: desktopDensity);

    group('a shell that builds again', () {
      /// The places' columns and pages: the notes' own panes are not among
      /// them, which a note opened or a tab switched do make again.
      final places = {
        for (final key in [
          'the Todo column',
          'the Todo page',
          'the Books column',
          'the Books page',
          'the Books grid',
          'Home',
          'the Journal column',
          'the Journal page',
          'the search',
        ])
          key: kept[key]!,
      };

      Future<Map<String, Widget>> visited(WidgetTester tester) async {
        await pumpWide(tester);
        await visitAll(tester);
        return {
          for (final MapEntry(:key, value: finder) in places.entries)
            key: tester.widget(finder),
        };
      }

      void expectKept(
        WidgetTester tester,
        Map<String, Widget> built,
        String by, {
        Set<String> except = const {},
      }) {
        for (final MapEntry(:key, value: finder) in places.entries) {
          if (except.contains(key)) continue;
          expect(
            tester.widget(finder),
            same(built[key]),
            reason: '$by: $key was built again',
          );
        }
      }

      testWidgets('a note opened from the tree builds none of the places', (
        tester,
      ) async {
        final built = await visited(tester);
        await tester.tap(noteRow('beta.md'));
        await settle(tester);
        expect(controller.workspace.activePath, 'beta.md');
        expectKept(tester, built, 'a note opened');
        expect(find.byType(NoteView), findsOne, reason: 'the note shows');
        expect(
          tester.widget<NoteTree>(kept['the tree']!).selectedPath,
          'beta.md',
          reason: 'the tree selects it, drawn by the selection alone',
        );
      }, variant: desktopDensity);

      testWidgets('the sidebar toggled builds none of the places, and the '
          'column goes and comes back', (tester) async {
        final built = await visited(tester);
        // The Books' page is the one that leaves out what its column
        // offers: its own view follows the column, in the State it was.
        const follows = {'the Books page', 'the Books grid'};
        final grid = tester.state(kept['the Books grid']!);
        final tree = tester.widget(kept['the tree']!);
        final panes = tester.widget(kept['the notes']!);
        await tester.tap(toggle);
        await settle(tester);
        expect(island, findsNothing);
        expectKept(tester, built, 'the sidebar hidden', except: follows);
        await tester.tap(toggle);
        await settle(tester);
        expect(island, findsOne);
        expectKept(tester, built, 'the sidebar shown', except: follows);
        expect(tester.state(kept['the Books grid']!), same(grid));
        // The shell did not build: not the tree, not the notes' panes.
        expect(tester.widget(kept['the tree']!), same(tree));
        expect(tester.widget(kept['the notes']!), same(panes));
      }, variant: desktopDensity);

      testWidgets('the dock toggled builds none of the places', (tester) async {
        final built = await visited(tester);
        final dock = find.byKey(const Key('dock-toggle'));
        final tree = tester.widget(kept['the tree']!);
        final open = controller.workspace.dockOpen;
        await tester.tap(dock);
        await settle(tester);
        expect(controller.workspace.dockOpen, !open);
        expectKept(tester, built, 'the dock toggled');
        await tester.tap(dock);
        await settle(tester);
        expect(controller.workspace.dockOpen, open);
        expectKept(tester, built, 'the dock toggled back');
        expect(tester.widget(kept['the tree']!), same(tree));
      }, variant: desktopDensity);

      /// The places whose widget is not the one built before.
      Set<String> rebuilt(WidgetTester tester, Map<String, Widget> built) => {
        for (final MapEntry(:key, value: finder) in places.entries)
          if (!identical(tester.widget(finder), built[key])) key,
      };

      testWidgets('a feature switched off builds the places again', (
        tester,
      ) async {
        final built = await visited(tester);
        await controller.setFeatures(
          controller.features.value.withSwitch(
            LibraryFeature.calendar,
            on: false,
          ),
        );
        await settle(tester);
        expect(rebuilt(tester, built), places.keys.toSet());
      }, variant: desktopDensity);

      testWidgets('a language chosen builds the places again', (tester) async {
        addTearDown(AppLanguages.reset);
        final built = await visited(tester);
        AppLanguages.choice = AppLanguage.italian;
        await settle(tester);
        expect(rebuilt(tester, built), places.keys.toSet());
      }, variant: desktopDensity);

      testWidgets('a sync wired after the notes column was made gets its '
          'strip at the foot', (tester) async {
        await pumpWide(tester);
        expect(find.byKey(const Key('sync-progress-strip')), findsNothing);
        controller.syncService = FakeSyncService()
          ..status = SyncStatus(
            destination: FakeSyncService.destination(),
            running: true,
            stage: SyncStage.applying,
            done: 1,
            total: 4,
          );
        await tester.tap(noteRow('beta.md'));
        await settle(tester);
        expect(find.byKey(const Key('sync-progress-strip')), findsOne);
      }, variant: desktopDensity);

      testWidgets('a whiteboard text a sync kept twice is told, by name '
          '(#1613)', (tester) async {
        final sync = FakeSyncService();
        controller.syncService = sync;
        await pumpWide(tester);
        sync.emitKeptTwice('Work/Plan.canvas');
        await tester.pump();
        await tester.pump();
        expect(find.text(AppStrings.whiteboardKeptTwice('Plan')), findsOne);
      }, variant: desktopDensity);

      testWidgets('a setting the Todo page draws from builds it, and not '
          'the others', (tester) async {
        final built = await visited(tester);
        await controller.setNoteColumnWidth(640);
        controller.notify();
        await settle(tester);
        // The Journal is drawn from the library's revision, which the
        // settings' notice moves too.
        expect(rebuilt(tester, built), {
          'the Todo page',
          'the Journal column',
          'the Journal page',
        });
      }, variant: desktopDensity);

      testWidgets(
        'the tree sorted builds the tree again, and no place of its own',
        (tester) async {
          final built = await visited(tester);
          final tree = tester.widget<NoteTree>(kept['the tree']!);
          await controller.setTreeSort(TreeSort.nameDesc);
          controller.notify();
          await settle(tester);
          expect(
            tester.widget<NoteTree>(kept['the tree']!).sort,
            TreeSort.nameDesc,
          );
          expect(tree.sort, TreeSort.nameAsc);
          expect(rebuilt(tester, built), {
            'the Journal column',
            'the Journal page',
          });
        },
        variant: desktopDensity,
      );

      testWidgets('a switch between two notes builds none of the places', (
        tester,
      ) async {
        final built = await visited(tester);
        await tester.tap(noteRow('beta.md'), buttons: kMiddleMouseButton);
        await settle(tester);
        expect(find.byKey(const Key('note-tab-1')), findsOne);
        for (final tab in ['note-tab-0', 'note-tab-1', 'note-tab-0']) {
          await tester.tap(find.byKey(Key(tab)));
          await settle(tester);
          expectKept(tester, built, tab);
        }
        expect(controller.workspace.activePath, 'alpha.md');
        expect(
          tester.widget<NoteTree>(kept['the tree']!).selectedPath,
          'alpha.md',
          reason: 'the tree follows the tab',
        );
      }, variant: desktopDensity);
    });

    testWidgets('shows one page, the others hidden and still', (tester) async {
      await pumpWide(tester);
      await visitAll(tester);
      bool hidden(String name) => tester
          .widget<HiddenSlot>(find.byKey(Key('content-pane-$name')))
          .hidden;

      await go(tester, 'todo');
      expect(hidden('todo'), isFalse);
      expect(hidden('home'), isTrue);
      expect(hidden('journal'), isTrue);
      expect(hidden('shelf'), isTrue);
      await go(tester, 'shelf');
      expect(hidden('shelf'), isFalse);
      expect(hidden('todo'), isTrue);
      await go(tester, 'journal');
      expect(hidden('todo'), isTrue);
      expect(hidden('journal'), isFalse);
      await go(tester, 'files');
      expect([
        hidden('todo'),
        hidden('home'),
        hidden('journal'),
        hidden('shelf'),
      ], everyElement(isTrue));
      // A page out of sight is not on a ticker either.
      expect(
        TickerMode.valuesOf(
          tester.element(find.byType(TodoTab, skipOffstage: false)),
        ).enabled,
        isFalse,
      );
    }, variant: desktopDensity);

    testWidgets('the chip closes its page, and the others stay', (
      tester,
    ) async {
      await pumpWide(tester);
      await visitAll(tester);
      await go(tester, 'todo');
      await tester.tap(find.byKey(const Key('content-tab-close-todo')));
      await settle(tester);
      expect(kept['the Todo page'], findsNothing);
      expect(kept['Home'], findsOne);
      expect(kept['the Journal page'], findsOne);
      expect(place(tester), ShellTab.files);
    }, variant: desktopDensity);
  });

  // The search column heads itself like the other places' columns, and its
  // ✕ — or Esc in the field once it is empty — gives the island back to the
  // place it covered.
  group('the search column', () {
    // The column stays mounted, out of sight: what is on screen is what a hit
    // reaches.
    final header = find.byKey(const Key('search-header')).hitTestable();
    final close = find.byKey(const Key('search-close')).hitTestable();
    final field = find.byKey(const Key('search-query')).hitTestable();

    Future<void> openOver(WidgetTester tester, String place) async {
      await go(tester, place);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyF);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await settle(tester);
    }

    testWidgets("has its header at the tab row's height, with its tools", (
      tester,
    ) async {
      await pumpWide(tester, everyPlace: false);
      await openOver(tester, 'files');
      expect(header, findsOne);
      expect(
        find.descendant(of: header, matching: find.text(AppStrings.tabSearch)),
        findsOne,
      );
      expect(tester.getSize(header).height, NoteTabBar.rowHeight(touch: false));
      // The replace and the bookmark are in it, and only there.
      for (final tool in ['search-replace', 'search-save', 'search-close']) {
        expect(find.byKey(Key(tool)), findsOne, reason: tool);
        expect(
          find.descendant(of: header, matching: find.byKey(Key(tool))),
          findsOne,
          reason: tool,
        );
      }
      // The filters, the tags and the order stay reachable in the bar.
      expect(find.byKey(const Key('open-tags')), findsOne);
      expect(find.byKey(const Key('search-filters')), findsOne);
    }, variant: desktopDensity);

    testWidgets('its ✕ gives the left column back to the place it covered', (
      tester,
    ) async {
      await pumpWide(tester, everyPlace: false);
      for (final covered in [ShellTab.files, ShellTab.todo, ShellTab.journal]) {
        await openOver(tester, covered.name);
        expect(close, findsOne);
        expect(place(tester), covered, reason: 'the rail marks it');
        await tester.tap(close);
        await settle(tester);
        expect(place(tester), covered);
        expect(header, findsNothing);
        expect(find.byType(SearchScreen).hitTestable(), findsNothing);
      }
      expect(treeHeader, findsNothing);
      expect(find.byKey(const Key('journal-header')), findsOne);
    }, variant: desktopDensity);

    testWidgets('Esc in its field clears the text, and closes it once empty', (
      tester,
    ) async {
      await pumpWide(tester, everyPlace: false);
      await openOver(tester, 'todo');
      await tester.enterText(field, 'budget');
      await tester.pump();

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      expect(tester.widget<TextField>(field).controller?.text, isEmpty);
      expect(header, findsOne);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await settle(tester);
      expect(header, findsNothing);
      expect(todoHeader, findsOne);
      expect(place(tester), ShellTab.todo);
    }, variant: desktopDensity);

    testWidgets('is mounted once and kept: away and back builds neither it nor '
        'the notes', (tester) async {
      await pumpWide(tester, everyPlace: false);
      await openOver(tester, 'files');
      final screen = tester.state(find.byType(SearchScreen));
      await tester.enterText(field, 'budget');
      await tester.pump();
      final tree = tester.state(find.byType(NoteTree, skipOffstage: false));

      await go(tester, 'files');
      await openOver(tester, 'files');
      expect(tester.state(find.byType(SearchScreen)), same(screen));
      expect(tester.widget<TextField>(field).controller?.text, 'budget');
      expect(
        tester.state(find.byType(NoteTree, skipOffstage: false)),
        same(tree),
      );
    }, variant: desktopDensity);

    testWidgets('off the rail, opening and closing it builds none of the '
        'places again', (tester) async {
      await pumpWide(tester, everyPlace: false);
      for (final name in ['todo', 'journal', 'files']) {
        await go(tester, name);
      }
      await openOver(tester, 'files');
      await tester.tap(close);
      await settle(tester);
      final parts = <String, Finder>{
        'the tree': find.byType(NoteTree, skipOffstage: false),
        'the notes': find.byType(ShellDetailPane, skipOffstage: false),
        'the Todo column': find.byType(TodoColumn, skipOffstage: false),
        'the Todo page': find.byType(TodoTab, skipOffstage: false),
        'the Journal column': find.byType(JournalColumn, skipOffstage: false),
        'the Journal page': find.byType(JournalDayPage, skipOffstage: false),
        'the search': find.byType(SearchScreen, skipOffstage: false),
      };
      final built = {
        for (final MapEntry(:key, value: finder) in parts.entries)
          key: tester.widget(finder),
      };

      for (final covered in ['todo', 'files', 'journal']) {
        await openOver(tester, covered);
        await tester.tap(close);
        await settle(tester);
        for (final MapEntry(:key, value: widget) in built.entries) {
          expect(
            tester.widget(parts[key]!),
            same(widget),
            reason: 'over $covered: $key was built again',
          );
        }
      }
    }, variant: desktopDensity);

    testWidgets('Back on the column closes it too', (tester) async {
      await pumpWide(tester, everyPlace: false);
      await openOver(tester, 'todo');
      expect(await tester.binding.handlePopRoute(), isTrue);
      await settle(tester);
      expect(header, findsNothing);
      expect(place(tester), ShellTab.todo);
    }, variant: desktopDensity);
  });
}

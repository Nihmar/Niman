// The phone's More sheet: the New sheet's panel over the place on screen —
// what Settings → Navigation has under More as tiles, the library's own rows
// as smaller rows. Back and a tap outside put it away; Back from a place
// opened under More brings it back over the place it came from.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/app.dart';
import 'package:niman/src/core/settings/navigation_layout.dart';
import 'package:niman/src/library/library_state.dart';
import 'package:niman/src/sync/sync_conflict.dart';
import 'package:niman/src/sync/sync_report.dart';
import 'package:niman/src/sync/sync_service.dart';
import 'package:niman/src/todo/todo_source.dart';
import 'package:niman/src/ui/known_library_list.dart';
import 'package:niman/src/ui/note_view.dart';
import 'package:niman/src/ui/phone/phone_bar_view.dart';
import 'package:niman/src/ui/rail/rail_sync_badge.dart';
import 'package:niman/src/ui/shell_navigation.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/trash.dart';
import 'package:niman/src/ui/tree.dart';

import '../fakes/fake_library_session.dart';
import '../fakes/fake_sync_service.dart';
import '../fakes/fake_todo_source.dart';
import '../fakes/shell_harness.dart';

void main() {
  late FakeLibrarySession controller;
  late FakeFilePicker filePicker;
  late FakeSyncService sync;
  final previousCheck = missingFolders;

  setUp(() {
    // The check made in place: the fake clock does not drive an isolate.
    missingFolders = (paths) async => <String>{};
    controller = FakeLibrarySession();
    filePicker = useFakeFilePicker();
    sync = FakeSyncService();
  });
  tearDown(() async {
    missingFolders = previousCheck;
    await controller.close();
    await controller.dispose();
  });

  Future<void> boot(
    WidgetTester tester, {
    Size size = const Size(390, 844),
  }) async {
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
  }

  Finder key(String name) => find.byKey(Key(name));

  Future<void> openMore(WidgetTester tester) async {
    await tester.tap(key('tab-more'));
    await settle(tester);
  }

  PhoneBarView bar(WidgetTester tester) =>
      tester.widget<PhoneBarView>(find.byType(PhoneBarView));

  testWidgets("is the New sheet's panel: tiles for the places and Settings, "
      'then the library rows', (tester) async {
    await boot(tester);
    await openMore(tester);

    // A bottom sheet, as the New sheet is.
    expect(
      find.ancestor(of: key('more-sheet'), matching: find.byType(BottomSheet)),
      findsOneWidget,
    );
    expect(find.text(AppStrings.tabMore), findsWidgets);
    for (final name in ['shelf', 'study', 'projects', 'statistics']) {
      expect(key('more-place-$name'), findsOneWidget, reason: name);
    }
    for (final name in ['home', 'files', 'todo', 'journal']) {
      expect(key('more-place-$name'), findsNothing, reason: name);
    }
    expect(key('more-settings'), findsOneWidget);
    expect(key('more-library'), findsOneWidget);
    expect(key('more-import'), findsOneWidget);
    expect(key('more-trash'), findsOneWidget);
    expect(key('more-sync'), findsNothing, reason: 'no sync set up');

    // Three tiles across, the same shape as the New sheet's; the library
    // rows below them.
    final shelf = tester.getRect(key('more-place-shelf'));
    final study = tester.getRect(key('more-place-study'));
    final projects = tester.getRect(key('more-place-projects'));
    final settings = tester.getRect(key('more-settings'));
    expect(shelf.width, closeTo(study.width, 0.1));
    expect(study.width, closeTo(settings.width, 0.1));
    expect(shelf.top, closeTo(study.top, 0.1));
    expect(study.top, closeTo(projects.top, 0.1));
    expect(projects.left, greaterThan(study.left));
    expect(settings.top, greaterThan(study.bottom - 0.1));
    expect(
      tester.getRect(key('more-library')).top,
      greaterThan(settings.bottom),
    );

    // The tab stays underneath, with its own title, not a More page.
    expect(find.byType(NoteTree), findsOneWidget);
    expect(find.text(AppStrings.tabFiles), findsWidgets);
  });

  testWidgets('a place put out of the bar is listed, and opens as a page', (
    tester,
  ) async {
    await boot(tester);
    await controller.ops!.setNavigation(
      const NavigationLayout(bar: ['files', 'journal']),
      onDevice: false,
    );
    controller.notify();
    await settle(tester);
    await openMore(tester);
    for (final name in ['home', 'todo', 'shelf', 'study']) {
      expect(key('more-place-$name'), findsOneWidget, reason: name);
    }
    expect(key('more-place-files'), findsNothing);

    await tester.tap(key('more-place-todo'));
    await settle(tester);
    expect(key('more-sheet'), findsNothing);
    expect(key('hidden-tab-back'), findsOneWidget);
    expect(bar(tester).moreSelected, isTrue);

    await tester.tap(key('hidden-tab-back'));
    await settle(tester);
    expect(key('more-sheet'), findsOneWidget);
    expect(bar(tester).moreSelected, isTrue);
  });

  /// The tiles, in the order they are drawn: a row at a time.
  List<String> tiles(WidgetTester tester) {
    final found = [
      for (final d in shellDestinations())
        (
          name: d.name,
          at: key(
            d.name == 'settings' ? 'more-settings' : 'more-place-${d.name}',
          ),
        ),
    ].where((tile) => tile.at.evaluate().isNotEmpty).toList();
    Offset at(Finder finder) => tester.getTopLeft(finder);
    found.sort((a, b) {
      final (one, two) = (at(a.at), at(b.at));
      return one.dy == two.dy
          ? one.dx.compareTo(two.dx)
          : one.dy.compareTo(two.dy);
    });
    return [for (final tile in found) tile.name];
  }

  /// What Settings writes with Search and the quick note put under More, and
  /// Settings first.
  Future<void> allUnderMore(WidgetTester tester) async {
    await controller.ops!.setNavigation(
      const NavigationLayout(
        order: [
          'home',
          'files',
          'todo',
          'journal',
          'settings',
          'search',
          'quicknote',
          'study',
          'shelf',
        ],
      ),
      onDevice: false,
    );
    controller.notify();
    await settle(tester);
  }

  testWidgets('draws what Navigation has under More, in its order', (
    tester,
  ) async {
    await boot(tester);
    await openMore(tester);
    expect(tiles(tester), [
      'shelf',
      'study',
      'projects',
      'statistics',
      'settings',
    ]);
    await tester.binding.handlePopRoute();
    await settle(tester);

    await allUnderMore(tester);
    await openMore(tester);
    expect(tiles(tester), [
      'settings',
      'search',
      'quicknote',
      'study',
      'projects',
      'statistics',
      'shelf',
    ]);
  });

  testWidgets('Search from More is a page of More; from the magnifier it is '
      "the place's", (tester) async {
    await boot(tester);
    await allUnderMore(tester);
    await openMore(tester);
    await tester.tap(key('more-place-search'));
    await settle(tester);
    expect(key('more-sheet'), findsNothing);
    expect(key('hidden-tab-back'), findsOneWidget);
    expect(bar(tester).moreSelected, isTrue);
    await tester.tap(key('hidden-tab-back'));
    await settle(tester);
    expect(key('more-sheet'), findsOneWidget);
    expect(bar(tester).moreSelected, isTrue);

    await tester.binding.handlePopRoute();
    await settle(tester);
    await tester.tap(key('phone-search'));
    await settle(tester);
    expect(bar(tester).moreSelected, isFalse);
    expect(bar(tester).selected, ShellTab.files);
  });

  testWidgets('the quick note from More opens the note, and its Back brings '
      'the sheet back', (tester) async {
    await boot(tester);
    await controller.createNote(parentPath: '', name: 'Note');
    await controller.setQuickNotePath(path: 'Note.md');
    await allUnderMore(tester);
    await openMore(tester);
    await tester.tap(key('more-place-quicknote'));
    await settle(tester);
    expect(key('more-sheet'), findsNothing);
    expect(find.byType(NoteView), findsOneWidget);
    expect(bar(tester).moreSelected, isTrue);
    expect(
      find.text(AppStrings.backToPlace(AppStrings.tabMore)),
      findsOneWidget,
    );

    expect(await tester.binding.handlePopRoute(), isTrue);
    await settle(tester);
    expect(find.byType(NoteView), findsNothing);
    expect(key('more-sheet'), findsOneWidget);
    expect(bar(tester).moreSelected, isTrue);

    // Under it is the place More was opened over.
    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(key('more-sheet'), findsNothing);
    expect(bar(tester).selected, ShellTab.files);
  });

  testWidgets('a place of the bar pressed over that note leaves More', (
    tester,
  ) async {
    await boot(tester);
    await controller.createNote(parentPath: '', name: 'Note');
    await controller.setQuickNotePath(path: 'Note.md');
    await allUnderMore(tester);
    await openMore(tester);
    await tester.tap(key('more-place-quicknote'));
    await settle(tester);
    await tester.tap(key('tab-todo'));
    await settle(tester);
    expect(key('more-sheet'), findsNothing);
    expect(bar(tester).selected, ShellTab.todo);
  });

  testWidgets('Back and a tap outside put it away, leaving the tab it was '
      'opened over', (tester) async {
    await boot(tester);
    await tester.tap(key('tab-todo'));
    await settle(tester);
    await openMore(tester);
    expect(bar(tester).moreSelected, isTrue);

    expect(await tester.binding.handlePopRoute(), isTrue);
    await settle(tester);
    expect(key('more-sheet'), findsNothing);
    expect(bar(tester).selected, ShellTab.todo);

    await openMore(tester);
    await tester.tapAt(const Offset(195, 80));
    await settle(tester);
    expect(key('more-sheet'), findsNothing);
    expect(bar(tester).selected, ShellTab.todo);
  });

  testWidgets('the sheet scrolls on a short screen, reaching the last row', (
    tester,
  ) async {
    await boot(tester, size: const Size(640, 360));
    await openMore(tester);
    expect(tester.takeException(), isNull);
    final scroll = key('more-sheet-scroll');
    await tester.drag(scroll, const Offset(0, -2000));
    await settle(tester);
    expect(key('more-trash').hitTestable(), findsOneWidget);
  });

  testWidgets('Switch library and Import and convert open the library '
      "menu's own rows", (tester) async {
    await boot(tester);
    controller.seedKnownLibrary('/elsewhere/Work');
    await openMore(tester);

    await tester.tap(key('more-library'));
    await settle(tester);
    expect(key('more-sheet'), findsNothing);
    expect(key('library-menu-known-/elsewhere/Work'), findsOneWidget);
    expect(key('library-menu-open'), findsOneWidget);
    expect(key('library-menu-importFolder'), findsNothing);
    await tester.binding.handlePopRoute();
    await settle(tester);

    await openMore(tester);
    await tester.tap(key('more-import'));
    await settle(tester);
    expect(key('library-menu-importFolder'), findsOneWidget);
    expect(key('library-menu-open'), findsNothing);
  });

  testWidgets('the Settings tile opens Settings as a page, closing the '
      'sheet', (tester) async {
    await boot(tester);
    await openMore(tester);
    await tester.tap(key('more-settings'));
    await settle(tester);
    expect(key('more-sheet'), findsNothing);
    expect(key('hidden-tab-back'), findsOneWidget);
    expect(find.text(AppStrings.settingsAreaGeneral), findsOneWidget);
  });

  testWidgets('Trash opens the trash page, closing the sheet', (tester) async {
    await boot(tester);
    await openMore(tester);
    await tester.tap(key('more-trash'));
    await settle(tester);
    expect(key('more-sheet'), findsNothing);
    expect(find.byType(TrashScreen), findsOneWidget);
  });

  group('the sync', () {
    SyncStatus conflicted() => SyncStatus(
      destination: FakeSyncService.destination(lastSyncAtMs: 1),
      lastReport: SyncReport()
        ..conflicts.add(
          const SyncConflict(
            path: 'todo.md',
            localSha256: 'aa',
            remoteSha256: 'bb',
          ),
        ),
    );

    testWidgets('says its state at the right, and opens the panel', (
      tester,
    ) async {
      controller.syncService = sync;
      sync.status = conflicted();
      await boot(tester);
      await openMore(tester);

      final state = find.descendant(
        of: key('more-sync'),
        matching: find.text(AppStrings.moreSyncConflicts(1)),
      );
      expect(state, findsOneWidget);
      final warning = tester.widget<Text>(state).style?.color;
      expect(
        warning,
        isNot(Theme.of(tester.element(state)).colorScheme.onSurfaceVariant),
      );

      await tester.tap(key('more-sync'));
      await settle(tester);
      expect(key('more-sheet'), findsNothing);
      expect(key('sync-panel'), findsOneWidget);
    });

    testWidgets("a dot on More when it needs a look, the rail's rule", (
      tester,
    ) async {
      controller.syncService = sync;
      await boot(tester);
      expect(key('rail-sync-attention'), findsNothing);

      sync.status = conflicted();
      await tester.pump();
      expect(
        find.descendant(
          of: key('tab-more'),
          matching: find.byType(RailSyncBadge),
        ),
        findsOneWidget,
      );
      expect(key('rail-sync-attention'), findsOneWidget);

      sync.status = SyncStatus(
        destination: FakeSyncService.destination(lastSyncAtMs: 1),
      );
      await tester.pump();
      expect(key('rail-sync-attention'), findsNothing);
    });

    testWidgets('a tick of the sync moves nothing of the page', (tester) async {
      controller.syncService = sync;
      sync.status = SyncStatus(
        destination: FakeSyncService.destination(lastSyncAtMs: 1),
      );
      await boot(tester);
      await openMore(tester);
      final before = [
        for (final name in ['more-sync', 'more-library', 'more-import'])
          tester.getRect(key(name)),
      ];
      sync.status = conflicted();
      await tester.pump();
      expect([
        for (final name in ['more-sync', 'more-library', 'more-import'])
          tester.getRect(key(name)),
      ], before);
    });
  });
}

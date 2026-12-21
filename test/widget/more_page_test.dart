// The phone's More page: the places the bar does not hold, the library's own
// rows — sync, another library, import and convert, the trash — and Settings
// at the foot, in view without scrolling. The sync row says its state at the
// right, and the bar's dot says it needs a look, as the rail's corner does.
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
import 'package:niman/src/ui/phone/phone_bar_view.dart';
import 'package:niman/src/ui/rail/rail_sync_badge.dart';
import 'package:niman/src/ui/strings.dart';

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

  Future<void> boot(WidgetTester tester) async {
    setSurfaceSize(tester, const Size(390, 844));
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

  testWidgets('lists the places the bar leaves, then the library, then '
      'Settings', (tester) async {
    await boot(tester);
    await openMore(tester);

    expect(find.text(AppStrings.morePlaces), findsOneWidget);
    for (final name in ['shelf', 'study']) {
      expect(key('more-place-$name'), findsOneWidget, reason: name);
    }
    for (final name in ['home', 'files', 'todo', 'journal']) {
      expect(key('more-place-$name'), findsNothing, reason: name);
    }
    expect(key('more-library'), findsOneWidget);
    expect(key('more-import'), findsOneWidget);
    expect(key('more-trash'), findsOneWidget);
    expect(key('more-sync'), findsNothing, reason: 'no sync set up');

    // Settings is at the foot, in view, above the bar, apart by a line.
    final settings = tester.getRect(key('more-settings'));
    final bar = tester.getRect(key('shell-tabs'));
    expect(settings.bottom, lessThanOrEqualTo(bar.top));
    expect(settings.top, greaterThan(tester.getRect(key('more-trash')).bottom));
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
    expect(key('hidden-tab-back'), findsOneWidget);
    expect(
      tester.widget<PhoneBarView>(find.byType(PhoneBarView)).moreSelected,
      isTrue,
    );
  });

  testWidgets('Switch library and Import and convert open the library '
      "menu's own rows", (tester) async {
    await boot(tester);
    controller.seedKnownLibrary('/elsewhere/Work');
    await openMore(tester);

    await tester.tap(key('more-library'));
    await settle(tester);
    expect(key('library-menu-known-/elsewhere/Work'), findsOneWidget);
    expect(key('library-menu-open'), findsOneWidget);
    expect(key('library-menu-importFolder'), findsNothing);
    await tester.binding.handlePopRoute();
    await settle(tester);

    await tester.tap(key('more-import'));
    await settle(tester);
    expect(key('library-menu-importFolder'), findsOneWidget);
    expect(key('library-menu-open'), findsNothing);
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

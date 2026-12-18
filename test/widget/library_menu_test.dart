// The rail's first item opens the library's menu — its name and
// folder, its sync, what comes in and goes out, the other libraries and the
// ways out of this one — as a popover that is there at once, and the item
// carries the sync's state on its corner without the rail around it
// rebuilding.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/app.dart';
import 'package:niman/src/library/library_state.dart';
import 'package:niman/src/sync/sync_conflict.dart';
import 'package:niman/src/sync/sync_report.dart';
import 'package:niman/src/sync/sync_service.dart';
import 'package:niman/src/todo/todo_source.dart';
import 'package:niman/src/ui/known_library_list.dart';
import 'package:niman/src/ui/rail/shell_rail.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:path/path.dart' as p;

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
    controller = FakeLibrarySession();
    filePicker = useFakeFilePicker();
    sync = FakeSyncService();
    // The same check made in place: the fake clock does not drive an isolate.
    missingFolders = (paths) async => {
      for (final path in paths)
        if (path.endsWith('gone')) path,
    };
  });
  tearDown(() => missingFolders = previousCheck);

  Future<void> pumpWide(WidgetTester tester) async {
    setSurfaceSize(tester, const Size(1200, 900));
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

  final menu = find.byKey(const Key('library-menu'));
  final item = find.byKey(const Key('rail-library'));

  Future<void> open(WidgetTester tester) async {
    await tester.tap(item);
    await settle(tester);
  }

  Finder row(String key) => find.byKey(Key('library-menu-$key'));

  testWidgets('it names the library and its folder, at the rail, with the '
      'other libraries listed', (tester) async {
    controller
      ..seedKnownLibrary('/elsewhere/Work')
      ..seedKnownLibrary('/elsewhere/gone');
    await pumpWide(tester);
    await tester.tap(item);
    // One frame is enough: the list was read before it was asked for.
    await tester.pump();
    expect(menu, findsOne);
    expect(tester.widget<Text>(row('name')).data, p.basename(controller.root!));
    expect(tester.widget<Text>(row('path')).data, controller.root);
    expect(row('known-/elsewhere/Work'), findsOne);
    expect(row('known-/elsewhere/gone'), findsOne);
    await settle(tester);
    expect(
      row('known-${controller.root}'),
      findsNothing,
      reason: 'the open library is the header',
    );
    // At the right of the item, over the panels, never over the rail.
    final rail = tester.getRect(find.byKey(const Key('shell-rail')));
    expect(tester.getTopLeft(menu).dx, greaterThanOrEqualTo(rail.right));
    // The window of libraries is not what opened.
    expect(find.byKey(const Key('library-window')), findsNothing);
  }, variant: desktopDensity);

  testWidgets('a library in it is switched to', (tester) async {
    controller.seedKnownLibrary('/elsewhere/Work');
    await pumpWide(tester);
    await open(tester);
    await tester.tap(row('known-/elsewhere/Work'));
    await settle(tester);
    expect(menu, findsNothing);
    expect(controller.root, '/elsewhere/Work');
    expect(find.byType(ShellRail), findsOne);
  }, variant: desktopDensity);

  testWidgets('Close library goes back to the opening screen', (tester) async {
    await pumpWide(tester);
    await open(tester);
    await tester.tap(row('close'));
    await settle(tester);
    expect(find.byType(ShellRail), findsNothing);
    expect(find.byKey(const Key('create-library')), findsOne);
  }, variant: desktopDensity);

  testWidgets('Switch library opens the library window', (tester) async {
    await pumpWide(tester);
    await open(tester);
    await tester.tap(row('open'));
    await settle(tester);
    expect(menu, findsNothing);
    expect(find.byKey(const Key('library-window')), findsOne);
  }, variant: desktopDensity);

  testWidgets('it offers the folder import and the conversions', (
    tester,
  ) async {
    await pumpWide(tester);
    await open(tester);
    for (final name in [
      'importFolder',
      'convertBook',
      'convertPage',
      'convertLibrary',
    ]) {
      expect(row(name), findsOne, reason: name);
    }
  }, variant: desktopDensity);

  group('the sync', () {
    setUp(() => controller.syncService = sync);

    testWidgets('a library without a destination has no sync rows and no '
        'dot', (tester) async {
      await pumpWide(tester);
      expect(find.byKey(const Key('rail-sync-attention')), findsNothing);
      expect(find.byKey(const Key('rail-sync-running')), findsNothing);
      await open(tester);
      expect(row('sync'), findsNothing);
      expect(row('sync-now'), findsNothing);
    }, variant: desktopDensity);

    testWidgets('Sync now syncs, and a run turns a glyph on the item', (
      tester,
    ) async {
      sync.status = SyncStatus(
        destination: FakeSyncService.destination(lastSyncAtMs: 1),
      );
      await pumpWide(tester);
      expect(find.byKey(const Key('rail-sync-attention')), findsNothing);
      await open(tester);
      expect(row('sync'), findsOne);
      expect(row('sync-details'), findsNothing);
      await tester.tap(row('sync-now'));
      await settle(tester);
      expect(sync.calls, ['sync']);

      sync.status = sync.status.copyWith(running: true);
      await tester.pump();
      expect(find.byKey(const Key('rail-sync-running')), findsOne);
    }, variant: desktopDensity);

    testWidgets('what needs a look puts a dot on the item, and Resolve opens '
        'the panel', (tester) async {
      sync.status = SyncStatus(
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
      await pumpWide(tester);
      expect(find.byKey(const Key('rail-sync-attention')), findsOne);

      await open(tester);
      expect(
        find.descendant(of: row('sync'), matching: find.text('Resolve')),
        findsOne,
      );
      await tester.tap(row('sync-details'));
      await settle(tester);
      expect(menu, findsNothing);
      expect(find.byKey(const Key('sync-panel')), findsOne);
      expect(sync.calls, isEmpty, reason: 'the panel is not a sync');
    }, variant: desktopDensity);

    // A tick of the sync is the corner's business and nothing else's: it
    // marks the badge dirty and not the rail, its items or the shell.
    testWidgets("a tick rebuilds the item's corner and nothing around it", (
      tester,
    ) async {
      sync.status = SyncStatus(
        destination: FakeSyncService.destination(lastSyncAtMs: 1),
      );
      await pumpWide(tester);
      final rail = tester.element(find.byType(ShellRail));
      final files = tester.element(find.byKey(const Key('rail-files')));
      final library = tester.element(item);
      final shell = tester.element(find.byType(Scaffold).first);
      expect(rail.dirty, isFalse);

      sync.status = sync.status.copyWith(running: true);
      expect(rail.dirty, isFalse);
      expect(files.dirty, isFalse);
      expect(library.dirty, isFalse);
      expect(shell.dirty, isFalse);
      var dirtyBadges = 0;
      void count(Element element) {
        if (element.dirty) dirtyBadges++;
        element.visitChildren(count);
      }

      library.visitChildren(count);
      expect(dirtyBadges, 1, reason: 'the corner alone');
      await tester.pump();
    }, variant: desktopDensity);
  });

  testWidgets('its rows keep the text of the language they are in', (
    tester,
  ) async {
    await pumpWide(tester);
    await open(tester);
    expect(find.text(AppStrings.closeLibraryTitle), findsOne);
    expect(find.text(AppStrings.switchLibraryTitle), findsWidgets);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await settle(tester);
    expect(menu, findsNothing);
  }, variant: desktopDensity);
}

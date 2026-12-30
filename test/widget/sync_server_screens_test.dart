// The sync server's screens, against the real server (server/): getting a
// library on it, letting a person in, the devices and the recovery code.
import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/db/app_database.dart';
import 'package:niman/src/sync/server/server_entry.dart';
import 'package:niman/src/sync/server/server_link.dart';
import 'package:niman/src/sync/server/server_sync.dart';
import 'package:niman/src/sync/server/server_url.dart';
import 'package:niman/src/sync/sync_status.dart';
import 'package:niman/src/ui/history/note_history_screen.dart';
import 'package:niman/src/ui/shell_share_moves.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/sync/server/server_dialogs.dart';
import 'package:niman/src/ui/sync/server/server_overview.dart';
import 'package:niman/src/ui/sync/sync_settings_screen.dart';
import 'package:path/path.dart' as p;

import '../fakes/fake_sync_service.dart';
import '../support/sync_server_rig.dart';

void main() {
  // The server is real: so is the way to it.
  setUp(() => HttpOverrides.global = null);
  tearDownAll(SyncServerRig.clean);

  /// Lets the real server answer until [finder] is on screen.
  Future<void> waitFor(WidgetTester tester, Finder finder) async {
    for (var tries = 0; finder.evaluate().isEmpty; tries++) {
      if (tries == 1500) fail('never on screen: $finder');
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump(const Duration(milliseconds: 50));
    }
    await tester.pump(const Duration(milliseconds: 400));
  }

  /// Waits for [work], which goes on partly with the test's clock and partly
  /// with the real one: what the screens began is still in its way.
  Future<void> drive(WidgetTester tester, Future<void> work) async {
    var done = false;
    unawaited(work.whenComplete(() => done = true));
    for (var tries = 0; !done; tries++) {
      if (tries == 1500) fail('never done');
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump(const Duration(milliseconds: 20));
    }
  }

  Future<void> tap(WidgetTester tester, String key) async {
    final found = find.byKey(Key(key));
    await waitFor(tester, found);
    await tester.ensureVisible(found);
    await tester.pump();
    await tester.tap(found);
    await tester.pump();
  }

  testWidgets(
    'a new server: its code, a new library, the recovery code, a guest',
    (tester) async {
      tester.view
        ..physicalSize = const Size(390, 844)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      late SyncServerRig rig;
      late SyncServerDevice device;
      await tester.runAsync(() async {
        rig = await SyncServerRig.start();
        device = await SyncServerDevice.create('ui');
      });
      final fake = FakeSyncService();
      final server = ServerSync(
        root: device.path,
        host: device.engine.servers,
        url: () => fake.status.destination?.url ?? '',
        onPaths: (_) {},
        settle: () async {},
        agreed: (_) async => null,
        automatic: () => true,
        connectTo: (url, user) async {
          fake.status = SyncStatus(
            destination: SyncDestination(
              libraryPath: device.path,
              url: url,
              username: user,
              enabled: true,
              autoSync: true,
              intervalSeconds: 60,
              wifiOnly: false,
              capabilities: '',
            ),
          );
          await device.engine.servers.serve(fake.status.destination!);
        },
      );
      fake.server = server;
      await tester.pumpWidget(
        MaterialApp(
          home: SyncSettingsScreen(sync: fake, libraryName: 'Notes'),
        ),
      );
      await tester.tap(find.text(AppStrings.srvBackend));
      await tester.pump();
      expect(find.byKey(const Key('server-preview')), findsOneWidget);

      await tester.enterText(
        find.byKey(const Key('server-address')),
        '${rig.url}',
      );
      await tester.pump();
      await tap(tester, 'server-continue');
      await waitFor(tester, find.byKey(const Key('server-code')));
      await tester.enterText(find.byKey(const Key('server-code')), 'nope');
      await tester.enterText(find.byKey(const Key('server-name')), 'Ada');
      await tester.pump();
      await tap(tester, 'server-continue');
      await waitFor(tester, find.text(AppStrings.srvErrorWrongCode));
      await tester.enterText(find.byKey(const Key('server-code')), rig.code);
      await tester.pump();
      await tap(tester, 'server-continue');
      await tap(tester, 'server-library-new');
      await tap(tester, 'server-continue');

      await waitFor(tester, find.byKey(const Key('server-recovery-code')));
      final code = tester
          .widget<SelectableText>(find.byKey(const Key('server-recovery-code')))
          .data!;
      expect(readRecoveryCode(code), isNotNull);
      await tap(tester, 'server-recovery-kept');
      await waitFor(tester, find.text('Ada'));
      expect(isServerUrl(fake.status.destination!.url), isTrue);
      expect(fake.calls, contains('sync'));

      // A guest, from the link on the screen.
      await tap(tester, 'server-people');
      await tap(tester, 'server-invite');
      await tap(tester, 'server-role-reader');
      await waitFor(tester, find.byKey(const Key('server-link')));
      final link = ServerLink.parse(
        tester
            .widget<SelectableText>(find.byKey(const Key('server-link')))
            .data!,
      )!;
      await tester.runAsync(() async {
        const entry = ServerEntry(label: 'phone');
        await entry.join(await entry.open(link), name: 'Bob');
      });
      await tester.tap(find.text(AppStrings.tourDone));
      await waitFor(tester, find.text('Bob'));
      expect(find.text(AppStrings.srvRoleReader), findsOneWidget);
      await tester.pageBack();
      await waitFor(tester, find.text('Ada, Bob'));

      await tap(tester, 'server-devices');
      await waitFor(tester, find.text(AppStrings.srvThisDevice));
      await tap(tester, 'server-add-device');
      await waitFor(tester, find.byKey(const Key('server-link')));
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(const SizedBox());
      await tester.runAsync(() async {
        server.dispose();
        await device.close();
        await rig.close();
      });
    },
    skip: SyncServerRig.skip != null,
  );

  testWidgets('the past, a deleted file, and the readable copy', (
    tester,
  ) async {
    late SyncServerRig rig;
    late SyncServerDevice device;
    await tester.runAsync(() async {
      rig = await SyncServerRig.start();
      device = await SyncServerDevice.create('past');
      final account = await const ServerEntry(label: 'test')
          .setup(rig.url, code: rig.code, name: 'Ada');
      device.account = account;
      final space = await device.client.createSpace('Notes');
      await device.connect(account, space);
      device
        ..write('a.md', 'one\n')
        ..write('b.md', 'gone\n');
      await device.sync();
      device
        ..write('a.md', 'two\n')
        ..file('b.md').deleteSync();
      await device.sync();
      final service = await device.start();
      await SyncServerDevice.until(() => service.server.connected);
      // Asked to sync from here on, off the test's clock.
      await device.engine.idle;
      service.scheduler.dispose();
    });
    final server = device.service!.server;

    await tester.pumpWidget(
      MaterialApp(
        home: NoteHistoryScreen(
          ops: device.ops,
          path: 'a.md',
          limit: 10,
          server: server,
        ),
      ),
    );
    await tap(tester, 'history-server');
    // Newest first: the one before is below.
    final rows = find.byIcon(Icons.history);
    await waitFor(tester, rows);
    expect(rows, findsNWidgets(2));
    await tester.tap(find.byIcon(Icons.bookmark_outline).last);
    await waitFor(tester, find.byIcon(Icons.bookmark));
    await tester.tap(rows.last);
    await waitFor(tester, find.byKey(const Key('history-restore')));
    await tap(tester, 'history-restore');
    await tap(tester, 'history-restore-confirm');
    for (var tries = 0; device.read('a.md') != 'one\n'; tries++) {
      expect(tries, lessThan(1500));
      await waitFor(tester, find.byType(MaterialApp));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
    }

    await tester.pumpWidget(
      MaterialApp(
        key: const Key('settings'),
        home: Scaffold(
          body: SingleChildScrollView(
            child: ServerOverview(server: server, onLeft: () {}),
          ),
        ),
      ),
    );
    await waitFor(tester, find.byKey(const Key('server-plain')));
    await tap(tester, 'server-deleted');
    await tap(tester, 'server-restore-b.md');
    await waitFor(tester, find.text(AppStrings.srvNothing));
    await drive(tester, device.sync());
    expect(device.read('b.md'), 'gone\n');
    await tester.pageBack();
    await tester.pump(const Duration(seconds: 5));

    await tap(tester, 'server-plain');
    await tap(tester, 'server-confirm');
    final copy = File(p.join(rig.data.path, 'plain', 'Notes', 'b.md'));
    await drive(tester, SyncServerDevice.until(copy.existsSync));
    expect(copy.readAsStringSync(), 'gone\n');
    await waitFor(tester, find.byKey(const Key('server-plain')));

    await tester.pumpWidget(const SizedBox());
    device.client.close();
    await drive(tester, device.close());
    await tester.runAsync(rig.close);
  }, skip: SyncServerRig.skip != null);

  testWidgets('a move that others will see is asked about', (tester) async {
    late SyncServerRig rig;
    late SyncServerDevice device;
    await tester.runAsync(() async {
      rig = await SyncServerRig.start();
      device = await SyncServerDevice.create('moves');
      final account = await const ServerEntry(label: 'test')
          .setup(rig.url, code: rig.code, name: 'Ada');
      device.account = account;
      final space = await device.client.createSpace('Notes');
      await device.connect(account, space);
      device
        ..write('Plan/a.md', 'one\n')
        ..write('b.md', 'two\n');
      await device.sync();
      final service = await device.start();
      await SyncServerDevice.until(() => service.server.connected);
      await service.server.shareFolder('Plan');
      await device.engine.idle;
      service.scheduler.dispose();
    });
    final server = device.service!.server;
    await tester.pumpWidget(const MaterialApp(home: Scaffold()));
    final context = tester.element(find.byType(Scaffold));
    bool? answer;
    void ask(List<String> paths, String folder) {
      answer = null;
      unawaited(
        confirmSharedMove(
          context,
          server,
          paths,
          folder,
        ).then((yes) => answer = yes),
      );
    }

    ask(['b.md'], 'Plan');
    await waitFor(tester, find.text(AppStrings.srvMoveIn('Plan')));
    expect(answer, isNull);
    await tap(tester, 'server-confirm');
    await drive(tester, SyncServerDevice.until(() => answer != null));
    expect(answer, isTrue);

    ask(['Plan/a.md'], '');
    await waitFor(tester, find.text(AppStrings.srvMoveOut('Plan')));
    await tester.tap(find.text(AppStrings.actionCancel));
    await drive(tester, SyncServerDevice.until(() => answer != null));
    expect(answer, isFalse);

    // Nobody else would notice: nothing is asked.
    ask(['b.md'], 'Free');
    await drive(tester, SyncServerDevice.until(() => answer != null));
    expect(answer, isTrue);

    bool? bring;
    unawaited(
      askOutsideFiles(
        context,
        title: 'Plan',
        files: ['img/sea.png'],
        canMove: true,
      ).then((yes) => bring = yes),
    );
    await waitFor(tester, find.textContaining('sea.png'));
    await tap(tester, 'server-outside-bring');
    await tester.pump(const Duration(seconds: 1));
    expect(bring, isTrue);

    await tester.pumpWidget(const SizedBox());
    device.client.close();
    await drive(tester, device.close());
    await tester.runAsync(rig.close);
  }, skip: SyncServerRig.skip != null);
}

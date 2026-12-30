// The sync server's screens, against the real server (server/): getting a
// library on it, letting a person in, the devices and the recovery code.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/db/app_database.dart';
import 'package:niman/src/sync/server/server_entry.dart';
import 'package:niman/src/sync/server/server_link.dart';
import 'package:niman/src/sync/server/server_sync.dart';
import 'package:niman/src/sync/server/server_url.dart';
import 'package:niman/src/sync/sync_status.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/sync/sync_settings_screen.dart';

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
      await tester.tap(find.text(AppStrings.srvDone));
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
}

// WebDAV sync UI (mockups S1–S11): the settings screen with its test and
// first sync, the status icon and panel, conflicts, and the shell and
// settings entry points.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart'
    show LogicalKeyboardKey, PlatformException;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/app.dart';
import 'package:niman/src/library/library_state.dart';
import 'package:niman/src/sync/reconcile.dart';
import 'package:niman/src/sync/sync_conflict.dart';
import 'package:niman/src/sync/sync_engine.dart';
import 'package:niman/src/sync/sync_failure.dart';
import 'package:niman/src/sync/sync_report.dart';
import 'package:niman/src/sync/sync_service.dart';
import 'package:niman/src/sync/webdav/webdav_probe.dart';
import 'package:niman/src/ui/action_sheet.dart';
import 'package:niman/src/ui/settings.dart';
import 'package:niman/src/ui/settings_keys.dart';
import 'package:niman/src/ui/settings_rows.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/sync/sync_conflict_screen.dart';
import 'package:niman/src/ui/sync/sync_flow.dart';
import 'package:niman/src/ui/sync/sync_labels.dart';
import 'package:niman/src/ui/sync/sync_settings_screen.dart';
import 'package:niman/src/ui/sync/sync_status.dart';

import '../fakes/fake_library_session.dart';
import '../fakes/fake_sync_service.dart';
import '../fakes/shell_harness.dart';

SyncDecision _decision(String path, SyncActionKind kind) =>
    SyncDecision(path: path, kind: kind, why: 'test');

void main() {
  late FakeSyncService sync;

  setUp(() => sync = FakeSyncService());

  /// Types into the field keyed [key], waiting out the previous tap so
  /// two quick taps on different fields are not read as a double tap.
  Future<void> type(WidgetTester tester, String key, String text) async {
    await tester.pump(const Duration(milliseconds: 400));
    await tester.enterText(find.byKey(Key(key)), text);
    await tester.pump();
  }

  Future<void> pumpScreen(WidgetTester tester) async {
    setSurfaceSize(tester, const Size(500, 1400));
    await tester.pumpWidget(
      MaterialApp(
        home: SyncSettingsScreen(sync: sync, libraryName: 'Notes'),
      ),
    );
    await tester.pump();
  }

  group('settings screen', () {
    // The keyboard is up from the address just typed, and takes the lower
    // half of a phone: the outcome, under the buttons, was drawn below the
    // fold, where nobody saw it and the list does not even build it.
    for (final size in const [Size(402, 874), Size(375, 667)]) {
      testWidgets(
        'on a ${size.width.round()} px phone a test puts the keyboard '
        'away and shows its outcome',
        (tester) async {
          setSurfaceSize(tester, size);
          addTearDown(tester.view.resetViewInsets);
          Future<void> keyboard() async {
            tester.view.viewInsets = tester.testTextInput.isVisible
                ? FakeViewPadding(bottom: 336 * tester.view.devicePixelRatio)
                : FakeViewPadding.zero;
            await tester.pumpAndSettle();
          }

          await tester.pumpWidget(
            MaterialApp(
              home: SyncSettingsScreen(sync: sync, libraryName: 'Notes'),
            ),
          );
          await tester.pump();
          await type(tester, 'sync-url', 'http://10.8.0.1:8080/webdav/Niman/');
          await keyboard();
          expect(tester.view.viewInsets.bottom, isPositive);

          final test = find.byKey(const Key('sync-test'), skipOffstage: false);
          if (test.hitTestable().evaluate().isEmpty) {
            await tester.ensureVisible(test);
            await tester.pumpAndSettle();
          }
          await tester.tap(test);
          await tester.pump();
          await keyboard();

          expect(find.byKey(const Key('sync-test-result')), findsOneWidget);
          expect(
            find.text('Connection works').hitTestable(),
            findsOneWidget,
            reason: 'built is not seen',
          );
        },
      );
    }

    testWidgets('a tested folder can be saved and starts its first sync', (
      tester,
    ) async {
      sync.planToConfirm = SyncPlan([
        _decision('a.md', SyncActionKind.upload),
        _decision('b.md', SyncActionKind.upload),
        _decision('c.md', SyncActionKind.download),
        _decision('d.md', SyncActionKind.conflict),
      ], rowCount: 0);
      await pumpScreen(tester);

      final save = find.byKey(const Key('sync-save'));
      expect(tester.widget<FilledButton>(save).onPressed, isNull);

      await type(tester, 'sync-url', 'http://10.8.0.1:8080/webdav/Niman/');
      await type(tester, 'sync-user', 'ale');
      await type(tester, 'sync-password', 'pw');
      await tester.pump();
      expect(
        find.text(
          'Unencrypted connection: fine over a VPN or on your local '
          'network.',
        ),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const Key('sync-test')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('sync-test-result')), findsOneWidget);
      expect(find.text('Connection works'), findsOneWidget);
      expect(find.text('Compatible mode · 412 ms'), findsOneWidget);
      expect(find.text('No renames on the server'), findsOneWidget);

      // Changing a field after the test takes "Save" away again.
      await type(tester, 'sync-user', 'other');
      await tester.pump();
      expect(tester.widget<FilledButton>(save).onPressed, isNull);
      await type(tester, 'sync-user', 'ale');
      await tester.pump();
      expect(tester.widget<FilledButton>(save).onPressed, isNotNull);

      await tester.tap(save);
      await tester.pumpAndSettle();
      expect(sync.calls, [
        'test http://10.8.0.1:8080/webdav/Niman/',
        'save http://10.8.0.1:8080/webdav/Niman/',
        'sync',
      ]);
      expect(sync.savedPassword, 'pw');

      // The first-sync summary, with its counts.
      expect(find.byKey(const Key('sync-first-dialog')), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const Key('sync-first-upload')),
          matching: find.text('2'),
        ),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const Key('sync-first-start')));
      await tester.pumpAndSettle();
      expect(sync.confirmed, isTrue);
      // Now configured: the overview replaces the form.
      expect(find.byKey(const Key('sync-overview-card')), findsOneWidget);
    });

    testWidgets('a folder on this device replaces the server fields (#1493)', (
      tester,
    ) async {
      await pumpScreen(tester);
      // The page is the area's, whichever the destination.
      expect(find.widgetWithText(AppBar, 'Sync'), findsOneWidget);
      expect(find.byKey(const Key('sync-url')), findsOneWidget);

      await tester.tap(find.text('Local folder'));
      await tester.pump();
      expect(find.byKey(const Key('sync-url')), findsNothing);
      expect(find.byKey(const Key('sync-user')), findsNothing);
      expect(find.byKey(const Key('sync-password')), findsNothing);
      expect(find.byKey(const Key('sync-folder')), findsOneWidget);

      // Nothing chosen: the test says so instead of going out.
      await tester.tap(find.byKey(const Key('sync-test')));
      await tester.pump();
      expect(find.text('Choose a folder first'), findsOneWidget);
      expect(sync.calls, isEmpty);

      // Back to a server: its fields are there again, empty.
      await tester.tap(find.text('WebDAV server'));
      await tester.pump();
      expect(find.byKey(const Key('sync-url')), findsOneWidget);
    });

    // #1244: the password is what a save can lose (a keychain that refuses
    // it), and a form that swallowed that left "Save" to be pressed over and
    // over with nothing to show for it.
    testWidgets('a save that fails says so and keeps the form', (tester) async {
      sync.saveFailures.add(PlatformException(code: '-34018'));
      await pumpScreen(tester);
      await type(tester, 'sync-url', 'https://nas.local/dav/');
      await tester.tap(find.byKey(const Key('sync-test')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('sync-save')));
      await tester.pumpAndSettle();

      expect(find.text(AppStrings.syncSaveFailed), findsOneWidget);
      expect(sync.savedPassword, isNull);
      // The form is still there, its test still good: pressing again works.
      expect(
        tester
            .widget<FilledButton>(find.byKey(const Key('sync-save')))
            .onPressed,
        isNotNull,
      );
      expect(find.byKey(const Key('sync-first-dialog')), findsNothing);
    });

    testWidgets('a failed test explains itself and offers no save', (
      tester,
    ) async {
      sync.testResult = const SyncTestResult(
        outcome: SyncTestOutcome.authentication,
      );
      await pumpScreen(tester);
      await type(tester, 'sync-url', 'https://x/');
      await tester.tap(find.byKey(const Key('sync-test')));
      await tester.pumpAndSettle();
      expect(find.text('User or password rejected'), findsOneWidget);
      expect(
        tester
            .widget<FilledButton>(find.byKey(const Key('sync-save')))
            .onPressed,
        isNull,
      );
    });

    // #454: a self-signed destination can be trusted once, by fingerprint.
    // The fingerprint shown is the one the test reported, nothing is trusted
    // until the dialog is confirmed, and the next test uses exactly that.
    testWidgets('a refused certificate shows its fingerprint and is trusted '
        'only on confirmation (#454)', (tester) async {
      const fingerprint =
          'AA:BB:CC:DD:EE:FF:00:11:22:33:44:55:66:77:88:99:'
          'AA:BB:CC:DD:EE:FF:00:11:22:33:44:55:66:77:88:99';
      sync.testResult = const SyncTestResult(
        outcome: SyncTestOutcome.certificate,
        host: 'nas.local',
        fingerprint: fingerprint,
      );
      await pumpScreen(tester);
      await type(tester, 'sync-url', 'https://nas.local/dav/');
      await tester.tap(find.byKey(const Key('sync-test')));
      await tester.pumpAndSettle();

      expect(find.text('The certificate is not trusted'), findsOneWidget);
      expect(find.text(fingerprint), findsOneWidget);
      expect(sync.testedFingerprint, isNull);
      final save = find.byKey(const Key('sync-save'));
      expect(tester.widget<FilledButton>(save).onPressed, isNull);

      // Cancel: the fingerprint has been shown, and nothing is trusted.
      final trust = find.byKey(const Key('sync-trust-certificate'));
      await tester.ensureVisible(trust);
      await tester.tap(trust);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('sync-trust-dialog')), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const Key('sync-trust-dialog')),
          matching: find.textContaining(fingerprint),
        ),
        findsOneWidget,
        reason: 'the confirmation shows what it would trust',
      );
      await tester.tap(find.text(AppStrings.actionCancel));
      await tester.pumpAndSettle();
      expect(
        sync.testedFingerprint,
        isNull,
        reason: 'cancelling trusts nothing and tests nothing again',
      );

      // Confirm: the next test carries exactly the confirmed fingerprint.
      sync.testResult = SyncTestResult(
        outcome: SyncTestOutcome.ok,
        capabilities: WebDavCapabilities(probedAt: DateTime(2026, 9, 15)),
        elapsedMs: 5,
      );
      await tester.tap(trust);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('sync-trust-confirm')));
      await tester.pumpAndSettle();
      expect(sync.testedFingerprint, fingerprint);
      expect(tester.widget<FilledButton>(save).onPressed, isNotNull);
    });

    testWidgets('a failure left over from another address is not offered '
        'for trust (#454)', (tester) async {
      const fingerprint = 'AA:BB:CC';
      sync.testResult = const SyncTestResult(
        outcome: SyncTestOutcome.certificate,
        host: 'old.example',
        fingerprint: fingerprint,
      );
      await pumpScreen(tester);
      await type(tester, 'sync-url', 'https://old.example/dav/');
      await tester.tap(find.byKey(const Key('sync-test')));
      await tester.pumpAndSettle();
      final trust = find.byKey(const Key('sync-trust-certificate'));
      await tester.ensureVisible(trust);
      await tester.tap(trust);
      await tester.pumpAndSettle();
      await tester.tap(find.text(AppStrings.actionCancel));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('sync-trust-certificate')), findsOneWidget);

      // The address in the field is no longer the one the result is about:
      // its fingerprint is not the one a confirmation would store.
      await type(tester, 'sync-url', 'https://nas.local/dav/');
      expect(find.text('The certificate is not trusted'), findsOneWidget);
      expect(find.byKey(const Key('sync-trust-certificate')), findsNothing);
      expect(find.byKey(const Key('sync-test-fingerprint')), findsNothing);
    });

    testWidgets('a trusted certificate is shown and forgotten from the '
        'overview (#454)', (tester) async {
      sync.status = SyncStatus(
        destination: FakeSyncService.destination(
          url: 'https://nas.local/dav/',
          lastSyncAtMs: 1,
          trustedFingerprint: 'AA:BB:CC',
        ),
      );
      await pumpScreen(tester);
      expect(find.text('SHA-256 AA:BB:CC'), findsOneWidget);

      final forget = find.byKey(const Key('sync-forget-certificate'));
      await tester.ensureVisible(forget);
      await tester.tap(forget);
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('sync-forget-certificate-dialog')),
        findsOneWidget,
      );
      await tester.tap(
        find.byKey(const Key('sync-forget-certificate-confirm')),
      );
      await tester.pumpAndSettle();
      expect(sync.calls, contains('forget certificate'));
      expect(
        find.byKey(const Key('sync-forget-certificate')),
        findsNothing,
        reason: 'the next connection must have it confirmed again',
      );
    });

    testWidgets('a sync that starts moves no row of the overview', (
      tester,
    ) async {
      final idle = sync.status = SyncStatus(
        destination: FakeSyncService.destination(
          url: 'https://nas.local/dav/',
          lastSyncAtMs: 1,
          trustedFingerprint: 'AA:BB:CC:DD:' * 8,
        ),
      );
      await pumpScreen(tester);
      final server = find.byKey(SettingsKeys.syncServer);
      final last = find.byKey(SettingsKeys.syncDisconnect);
      double apart() =>
          tester.getBottomLeft(last).dy - tester.getTopLeft(server).dy;
      final before = apart();

      sync.status = idle.copyWith(running: true);
      await tester.pump();
      expect(apart(), before);
      expect(
        tester
            .widget<SettingsRowFrame>(
              find.descendant(
                of: last,
                matching: find.byType(SettingsRowFrame),
              ),
            )
            .waiting,
        isTrue,
      );
    });

    /// A destination trusted by fingerprint, edited, tested and saved again:
    /// the screen has held the trust in memory since the edit began.
    Future<void> saveTrusted(WidgetTester tester) async {
      sync.status = SyncStatus(
        destination: FakeSyncService.destination(
          url: 'https://nas.local/dav/',
          lastSyncAtMs: 1,
          trustedFingerprint: 'AA:BB:CC',
        ),
      );
      await pumpScreen(tester);
      await tester.tap(find.byKey(const Key('sync-edit-server')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('sync-test')));
      await tester.pumpAndSettle();
      expect(sync.testedFingerprint, 'AA:BB:CC');
      await tester.tap(find.byKey(const Key('sync-save')));
      await tester.pumpAndSettle();
      expect(sync.savedFingerprint, 'AA:BB:CC');
    }

    testWidgets('a forgotten certificate is not trusted by the next test '
        '(#454)', (tester) async {
      await saveTrusted(tester);
      final forget = find.byKey(const Key('sync-forget-certificate'));
      await tester.ensureVisible(forget);
      await tester.tap(forget);
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const Key('sync-forget-certificate-confirm')),
      );
      await tester.pumpAndSettle();

      final retest = find.byKey(const Key('sync-retest'));
      await tester.ensureVisible(retest);
      await tester.tap(retest);
      await tester.pumpAndSettle();
      expect(sync.calls.last, 'save https://nas.local/dav/');
      expect(
        sync.testedFingerprint,
        isNull,
        reason: 'the certificate has to be confirmed again',
      );
    });

    testWidgets('a disconnected destination is not trusted by the next '
        'setup (#454)', (tester) async {
      await saveTrusted(tester);
      final disconnect = find.byKey(const Key('sync-disconnect'));
      await tester.ensureVisible(disconnect);
      await tester.tap(disconnect);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('sync-disconnect-confirm')));
      await tester.pumpAndSettle();

      // The form is back with the old address in it: testing and saving
      // it trusts nothing that was not confirmed again.
      await tester.tap(find.byKey(const Key('sync-test')));
      await tester.pumpAndSettle();
      expect(sync.testedFingerprint, isNull);
      await tester.tap(find.byKey(const Key('sync-save')));
      await tester.pumpAndSettle();
      expect(
        sync.calls.where((call) => call.startsWith('save ')),
        hasLength(2),
        reason: 'saved again, after the disconnect',
      );
      expect(sync.savedFingerprint, isNull);
    });

    testWidgets('configured: sync now, edit keeps the password, disconnect', (
      tester,
    ) async {
      sync.status = SyncStatus(
        destination: FakeSyncService.destination(
          lastSyncAtMs: DateTime.now().millisecondsSinceEpoch,
        ),
        capabilities: WebDavCapabilities(probedAt: DateTime.now()),
      );
      await pumpScreen(tester);
      expect(find.byKey(const Key('sync-overview-card')), findsOneWidget);
      expect(find.byKey(const Key('sync-url')), findsNothing);

      await tester.tap(find.byKey(const Key('sync-now')));
      await tester.pumpAndSettle();
      expect(sync.calls, ['sync']);

      await tester.tap(find.byKey(const Key('sync-edit-server')));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<TextField>(find.byKey(const Key('sync-url')))
            .controller!
            .text,
        'http://10.8.0.1:8080/webdav/Niman/',
      );
      expect(
        find.text('Leave empty to keep the saved password.'),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const Key('sync-test')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('sync-save')));
      await tester.pumpAndSettle();
      expect(sync.savedPassword, isNull, reason: 'the stored one is kept');

      await tester.tap(find.byKey(const Key('sync-disconnect')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('sync-disconnect-confirm')));
      await tester.pumpAndSettle();
      expect(sync.calls.last, 'disconnect');
      expect(find.byKey(const Key('sync-url')), findsOneWidget);
    });

    testWidgets('the trigger options change from the overview (T1, T2)', (
      tester,
    ) async {
      sync.status = SyncStatus(
        destination: FakeSyncService.destination(lastSyncAtMs: 1),
        pendingHints: 2,
      );
      await pumpScreen(tester);
      expect(find.text('When to sync'), findsOneWidget);
      expect(find.text('2 changes waiting'), findsOneWidget);
      expect(find.byKey(const Key('sync-wifi-only')), findsOneWidget);

      await tester.tap(find.byKey(const Key('sync-interval')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('sync-interval-dialog')), findsOneWidget);
      await tester.tap(find.text('5 minutes'));
      await tester.pumpAndSettle();
      expect(sync.calls.last, 'triggers every 300');
      expect(find.text('5 minutes'), findsOneWidget, reason: 'the row value');

      await tester.tap(find.byKey(const Key('sync-wifi-only')));
      await tester.pumpAndSettle();
      expect(sync.calls.last, 'triggers wifi true');

      await tester.tap(find.byKey(const Key('sync-auto')));
      await tester.pumpAndSettle();
      expect(sync.calls.last, 'triggers auto false');
      // Both wait on the automatic sync, and say so.
      final needsAuto = AppStrings.settingTurnOnFirst(AppStrings.syncAutoTitle);
      final calls = sync.calls.length;
      for (final row in ['sync-interval', 'sync-wifi-only']) {
        expect(
          find.descendant(
            of: find.byKey(Key(row)),
            matching: find.text(needsAuto),
          ),
          findsOneWidget,
        );
        await tester.tap(find.byKey(Key(row)));
        await tester.pumpAndSettle();
      }
      expect(find.byKey(const Key('sync-interval-dialog')), findsNothing);
      expect(sync.calls, hasLength(calls));
    });

    testWidgets('no Wi-Fi option off phones', (tester) async {
      sync
        ..phone = false
        ..status = SyncStatus(
          destination: FakeSyncService.destination(lastSyncAtMs: 1),
        );
      await pumpScreen(tester);
      expect(find.byKey(const Key('sync-auto')), findsOneWidget);
      expect(find.byKey(const Key('sync-wifi-only')), findsNothing);
    });
  });

  group('status and panel', () {
    Widget harness({bool pointer = false}) => MaterialApp(
      theme: pointer ? ThemeData(visualDensity: VisualDensity.compact) : null,
      home: Builder(
        builder: (context) => Scaffold(
          // The ways in the app has (the rail's library menu, More's row)
          // run these two: a sync, and the panel at the control's place.
          appBar: AppBar(
            actions: [
              IconButton(
                key: const Key('test-sync-now'),
                icon: const Icon(Icons.sync),
                onPressed: () => runSyncFromUi(context, sync),
              ),
              Builder(
                builder: (button) => IconButton(
                  key: const Key('test-sync-panel'),
                  icon: const Icon(Icons.cloud_outlined),
                  onPressed: () => showSyncPanel(
                    button,
                    sync: sync,
                    anchor: menuAnchorOf(button),
                    onSyncNow: () => runSyncFromUi(button, sync),
                    onOpenSettings: () {},
                    onResolve: (path) => Navigator.push(
                      button,
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            SyncConflictScreen(sync: sync, path: path),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          body: SyncProgressStrip(sync: sync),
        ),
      ),
    );

    testWidgets('a running sync shows its progress', (tester) async {
      sync.status = SyncStatus(
        destination: FakeSyncService.destination(),
        running: true,
        stage: SyncStage.applying,
        done: 11,
        total: 38,
      );
      await tester.pumpWidget(harness());
      await tester.pump();
      expect(find.byKey(const Key('sync-progress-strip')), findsOneWidget);
      expect(find.text('Syncing · 12 of 38'), findsOneWidget);

      // An automatic one has no strip.
      sync.status = sync.status.copyWith(background: true);
      await tester.pump();
      expect(find.byKey(const Key('sync-progress-strip')), findsNothing);
    });

    /// Opens the panel. It animates in, and the retry countdown keeps a
    /// timer, so no pumpAndSettle.
    Future<void> openPanel(WidgetTester tester) async {
      await tester.tap(find.byKey(const Key('test-sync-panel')));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.byKey(const Key('sync-panel')), findsOneWidget);
    }

    testWidgets('a server out of reach shows the queue and its retry (T4)', (
      tester,
    ) async {
      sync.status = SyncStatus(
        destination: FakeSyncService.destination(lastSyncAtMs: 1),
        lastReport: SyncReport()
          ..aborted = SyncAbort.offline
          ..abortDetail = 'connection refused',
        pendingHints: 3,
        nextRetryAt: DateTime.now().add(const Duration(seconds: 90)),
      );
      await tester.pumpWidget(harness());
      await openPanel(tester);
      expect(find.text('Server not reachable'), findsWidgets);
      expect(
        find.descendant(
          of: find.byKey(const Key('sync-queue')),
          matching: find.textContaining('3 changes waiting · retrying in'),
        ),
        findsOneWidget,
      );
      expect(find.textContaining('2 min'), findsOneWidget);
      expect(
        find.text(
          'Changes stay here, even if you close the app, and go out by '
          'themselves when the server answers.',
        ),
        findsOneWidget,
      );
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('mobile data with Wi-Fi only waits quietly (T5)', (
      tester,
    ) async {
      sync.status = SyncStatus(
        destination: FakeSyncService.destination(
          lastSyncAtMs: 1,
          wifiOnly: true,
        ),
        pendingHints: 2,
        waitingForNetwork: true,
        network: SyncNetwork.mobile,
      );
      await tester.pumpWidget(harness());
      expect(syncStatusIcon(sync.status), Icons.cloud_queue);
      await openPanel(tester);
      expect(find.text('Waiting for Wi-Fi'), findsOneWidget);
      expect(find.text('2 changes waiting'), findsOneWidget);
      expect(find.text('“Sync now” still uses mobile data.'), findsOneWidget);
    });

    testWidgets('a paused automatic sync says how it resumes (T6)', (
      tester,
    ) async {
      sync.status = SyncStatus(
        destination: FakeSyncService.destination(lastSyncAtMs: 1),
        lastReport: SyncReport()
          ..aborted = SyncAbort.authentication
          ..abortDetail = '401',
        pendingHints: 5,
        autoPaused: SyncPause.authentication,
      );
      await tester.pumpWidget(harness());
      await tester.tap(find.byKey(const Key('test-sync-panel')));
      await tester.pumpAndSettle();
      expect(find.text('Automatic sync paused · 5 changes waiting'), findsOne);
      expect(
        find.text('It resumes when you update the password or sync by hand.'),
        findsOneWidget,
      );
      expect(find.text('Update password'), findsOneWidget);
    });

    testWidgets('conflicts open the panel, and one is resolved from there', (
      tester,
    ) async {
      final report = SyncReport()
        ..conflicts.add(
          const SyncConflict(
            path: 'todo.md',
            localSha256: 'aa',
            remoteSha256: 'bb',
          ),
        )
        ..failures.add((path: 'video.mp4', error: 'PUT video.mp4: 507'));
      sync.status = SyncStatus(
        destination: FakeSyncService.destination(lastSyncAtMs: 1),
        lastReport: report,
      );
      await tester.pumpWidget(harness());
      await tester.tap(find.byKey(const Key('test-sync-panel')));
      await tester.pumpAndSettle();
      expect(sync.calls, isEmpty, reason: 'the panel syncs nothing by itself');
      expect(find.byKey(const Key('sync-panel')), findsOneWidget);
      expect(find.text('Changed here and on the server · 1'), findsOneWidget);
      expect(find.text('Not synced · 1'), findsOneWidget);

      await tester.tap(find.text('Resolve'));
      await tester.pumpAndSettle();
      expect(find.byType(SyncConflictScreen), findsOneWidget);
      expect(find.text('theirs'), findsOneWidget);
      expect(find.text('mine'), findsOneWidget);

      await tester.tap(find.byKey(const Key('sync-keep-local')));
      await tester.pumpAndSettle();
      expect(sync.calls, ['texts todo.md', 'resolve todo.md local']);
      expect(find.byType(SyncConflictScreen), findsNothing);
      expect(sync.status.conflicts, isEmpty);
    });

    testWidgets('a whiteboard with a text kept twice is named (#1613)', (
      tester,
    ) async {
      sync.status = SyncStatus(
        destination: FakeSyncService.destination(lastSyncAtMs: 1),
        lastReport: SyncReport()..keptTwice.add('Work/Plan.canvas'),
      );
      await tester.pumpWidget(harness());
      await tester.tap(find.byKey(const Key('test-sync-panel')));
      await tester.pumpAndSettle();
      expect(find.text('Work/Plan.canvas'), findsOneWidget);
      expect(find.text(AppStrings.whiteboardKeptTwice('Plan')), findsOneWidget);
    });

    testWidgets('a pointer gets the panel at its control, not centred '
        '(#712)', (tester) async {
      sync.status = SyncStatus(
        destination: FakeSyncService.destination(lastSyncAtMs: 1),
      );
      await tester.pumpWidget(harness(pointer: true));
      await tester.tap(find.byKey(const Key('test-sync-panel')));
      await tester.pumpAndSettle();
      expect(sync.calls, isEmpty);
      final panel = find.byKey(const Key('sync-panel'));
      expect(panel, findsOneWidget);
      expect(find.byType(Dialog), findsNothing);
      expect(find.byType(BottomSheet), findsNothing);
      // Grown from the button, at the window's top, not centred in it.
      expect(tester.getTopLeft(panel).dy, lessThan(100));
    });

    testWidgets('a mass deletion asks, and cancelling stops it', (
      tester,
    ) async {
      sync
        ..status = SyncStatus(
          destination: FakeSyncService.destination(lastSyncAtMs: 1),
        )
        ..firstSync = false
        ..planToConfirm = SyncPlan([
          for (var i = 0; i < 12; i++)
            _decision('n$i.md', SyncActionKind.trashLocal),
        ], rowCount: 14);
      await tester.pumpWidget(harness());
      await tester.tap(find.byKey(const Key('test-sync-now')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('sync-mass-dialog')), findsOneWidget);
      expect(find.text('Move 12 files to the trash?'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(sync.confirmed, isFalse);
    });
  });

  group('conflict screen', () {
    String note(List<String> lines) => '${lines.join('\n')}\n';

    Future<void> pumpConflict(WidgetTester tester) async {
      setSurfaceSize(tester, const Size(500, 1400));
      await tester.pumpWidget(
        MaterialApp(
          home: SyncConflictScreen(sync: sync, path: 'note.md'),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('a pointer gets the conflict in a window, closed on resolve '
        '(#712)', (tester) async {
      sync.texts = conflictTextsOf(
        base: note(['a', 'b']),
        local: note(['a', 'mine']),
        remote: note(['a', 'theirs']),
      );
      setSurfaceSize(tester, const Size(1200, 900));
      await tester.pumpWidget(
        MaterialApp(
          // Pointer-dense, as a desktop's theme is.
          theme: ThemeData(visualDensity: VisualDensity.compact),
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () =>
                    openSyncConflict(context, sync: sync, path: 'note.md'),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('sync-conflict-window')), findsOne);
      expect(find.byType(SyncConflictScreen), findsOne);
      // The window carries the title and the close: no app bar.
      expect(find.byType(AppBar), findsNothing);

      // Resolving closes the window itself (there is no page route under
      // it to pop), and the conflict still went through the sync.
      await tester.tap(find.byKey(const Key('sync-keep-remote')));
      await tester.pumpAndSettle();
      expect(sync.calls.last, 'resolve note.md remote');
      expect(find.byKey(const Key('sync-conflict-window')), findsNothing);
      // The confirmation did not go with the window's own messenger (#773).
      expect(find.byKey(const Key('sync-resolved-snack')), findsOne);
    });

    testWidgets('a phone resolves on a page, confirmed once it pops (#773)', (
      tester,
    ) async {
      sync.texts = conflictTextsOf(
        base: note(['a', 'b']),
        local: note(['a', 'mine']),
        remote: note(['a', 'theirs']),
      );
      setSurfaceSize(tester, const Size(500, 1400));
      await tester.pumpWidget(
        MaterialApp(
          // Touch-sized, as a phone's theme is.
          theme: ThemeData(visualDensity: VisualDensity.standard),
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () =>
                    openSyncConflict(context, sync: sync, path: 'note.md'),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('sync-conflict-window')), findsNothing);
      expect(find.byType(SyncConflictScreen), findsOne);

      await tester.tap(find.byKey(const Key('sync-keep-remote')));
      await tester.pumpAndSettle();
      expect(sync.calls.last, 'resolve note.md remote');
      expect(find.byType(SyncConflictScreen), findsNothing);
      expect(find.byKey(const Key('sync-resolved-snack')), findsOne);
    });

    testWidgets('with a base, the overlaps are the only question (W7)', (
      tester,
    ) async {
      sync.texts = conflictTextsOf(
        base: note(['# Title', 'one', 'two', 'three']),
        local: note(['# Title', 'one', 'mine', 'three', 'four']),
        remote: note(['# Notes', 'one', 'theirs', 'three']),
      );
      await pumpConflict(tester);
      expect(find.byKey(const Key('sync-conflict-merge')), findsOneWidget);
      expect(
        find.text(
          'Edits that do not overlap are already merged; choose what to '
          'keep where they do.',
        ),
        findsOneWidget,
      );
      expect(find.text('Overlap 1 of 1'), findsOneWidget);
      expect(find.text('# Notes'), findsOneWidget, reason: 'already merged');
      expect(find.text('four'), findsOneWidget, reason: 'already merged');

      // The local side is kept until another is picked.
      await tester.tap(find.text('Theirs'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('sync-save-merge')));
      await tester.pumpAndSettle();
      expect(sync.calls, ['texts note.md', 'merge note.md']);
      expect(
        sync.mergedText,
        note(['# Notes', 'one', 'theirs', 'three', 'four']),
      );
    });

    testWidgets('both whole copies stay one tap away', (tester) async {
      sync.texts = conflictTextsOf(
        base: note(['a', 'b']),
        local: note(['a', 'mine']),
        remote: note(['a', 'theirs']),
      );
      await pumpConflict(tester);
      await tester.tap(find.byKey(const Key('sync-keep-remote')));
      await tester.pumpAndSettle();
      expect(sync.calls.last, 'resolve note.md remote');
    });

    testWidgets('a side that moved is read again, not written over', (
      tester,
    ) async {
      sync.texts = conflictTextsOf(
        base: note(['a', 'b']),
        local: note(['a', 'mine']),
        remote: note(['a', 'theirs']),
      );
      sync.resolveFailures.add(SyncFailure.stale('changed'));
      await pumpConflict(tester);
      await tester.tap(find.byKey(const Key('sync-save-merge')));
      await tester.pumpAndSettle();
      expect(sync.resolvedShown, same(sync.texts));
      expect(sync.mergedText, isNull, reason: 'nothing was written');
      expect(
        find.byKey(const Key('sync-conflict-moved-snack')),
        findsOneWidget,
      );
      expect(sync.calls, ['texts note.md', 'merge note.md', 'texts note.md']);
      // Still on the screen, ready for another choice.
      expect(find.byKey(const Key('sync-save-merge')), findsOneWidget);
      await tester.tap(find.byKey(const Key('sync-save-merge')));
      await tester.pumpAndSettle();
      expect(sync.mergedText, note(['a', 'mine']));
    });

    testWidgets('a re-read that fails leaves nothing to save', (tester) async {
      sync.texts = conflictTextsOf(
        base: note(['a', 'b']),
        local: note(['a', 'mine']),
        remote: note(['a', 'theirs']),
      );
      sync.resolveFailures.add(SyncFailure.stale('changed'));
      await pumpConflict(tester);
      // The first read worked; the re-read after the moved resolution fails.
      sync.textsFailures.add(SyncFailure.stale('changed'));
      await tester.tap(find.byKey(const Key('sync-save-merge')));
      await tester.pumpAndSettle();

      // The re-read said why, and there is no merge to save over it.
      expect(sync.mergedText, isNull, reason: 'nothing was written');
      expect(find.text(AppStrings.syncConflictLoadFailed), findsOneWidget);
      expect(find.byKey(const Key('sync-save-merge')), findsNothing);
      expect(sync.calls, ['texts note.md', 'merge note.md', 'texts note.md']);
    });

    testWidgets('without a base every difference is a choice', (tester) async {
      sync.texts = conflictTextsOf(
        local: note(['# Title', 'mine', 'shared']),
        remote: note(['# Title', 'theirs', 'shared', 'extra']),
      );
      await pumpConflict(tester);
      expect(find.byKey(const Key('sync-conflict-merge')), findsOneWidget);
      expect(
        find.text(
          'No shared version to merge on: every place the two copies differ '
          'is yours to choose.',
        ),
        findsOneWidget,
      );
      expect(find.text('Overlap 1 of 2'), findsOneWidget);
      expect(find.text('Not in this copy'), findsOneWidget);
      await tester.tap(find.text('Both').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Theirs').last);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('sync-save-merge')));
      await tester.pumpAndSettle();
      expect(
        sync.mergedText,
        note(['# Title', 'mine', 'theirs', 'shared', 'extra']),
      );
    });
  });

  group('entry points', () {
    late FakeLibrarySession controller;

    setUp(() => controller = FakeLibrarySession()..syncService = sync);

    tearDown(() async {
      await controller.close();
      await controller.dispose();
    });

    testWidgets('settings list the sync row and open the screen', (
      tester,
    ) async {
      setSurfaceSize(tester, const Size(900, 3000));
      await controller.open('/fake/library', create: true);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: SettingsBody(controller: controller)),
        ),
      );
      await tester.pumpAndSettle();
      // The sync status rides on the home row (issue #104); the screen
      // it opens carries the configuration.
      final row = find.byKey(const Key('settings-area-sync'));
      expect(
        find.descendant(
          of: row,
          matching: find.text('Not set up for this library'),
        ),
        findsOneWidget,
      );
      await tester.tap(row);
      await tester.pumpAndSettle();
      expect(find.byType(SyncSettingsScreen), findsOneWidget);
      expect(find.text('Library library'), findsOneWidget);
    });

    testWidgets('a pointer gets the settings in a floating window (#712)', (
      tester,
    ) async {
      setSurfaceSize(tester, const Size(1200, 900));
      await tester.pumpWidget(
        MaterialApp(
          // Pointer-dense, as a desktop's theme is.
          theme: ThemeData(visualDensity: VisualDensity.compact),
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () =>
                  openSyncSettings(context, sync: sync, libraryName: 'Notes'),
              child: const Text('open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('sync-settings-window')), findsOne);
      expect(find.byType(SyncSettingsScreen), findsOne);
      // The window carries the title: the screen brings no app bar.
      expect(find.byType(AppBar), findsNothing);
      expect(find.text(AppStrings.syncScreenSubtitle('Notes')), findsOne);
    });

    testWidgets("the rail's library menu has the sync once a destination "
        'exists', (tester) async {
      final picker = useFakeFilePicker();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [librarySessionProvider.overrideWithValue(controller)],
          child: const NimanApp(),
        ),
      );
      await tester.pump();
      await openLibrary(tester, picker);
      await tester.tap(find.byKey(const Key('rail-library')));
      await settle(tester);
      expect(find.byKey(const Key('library-menu')), findsOneWidget);
      expect(find.byKey(const Key('library-menu-sync')), findsNothing);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await settle(tester);

      sync.status = SyncStatus(
        destination: FakeSyncService.destination(lastSyncAtMs: 1),
      );
      await settle(tester);
      await tester.tap(find.byKey(const Key('rail-library')));
      await settle(tester);
      expect(find.byKey(const Key('library-menu-sync')), findsOneWidget);
      await tester.tap(find.byKey(const Key('library-menu-sync-now')));
      await settle(tester);
      expect(sync.calls, ['sync']);

      // The app leaving and coming back reaches the sync.
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await settle(tester);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await settle(tester);
      expect(sync.calls, ['sync', 'backgrounded', 'resumed']);
    });
  });
}

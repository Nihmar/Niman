// The update banner and the Updates screen on a phone: the banner clears
// the status bar instead of sitting under it, and "Check for updates" only
// checks — an update found enables the Download row, and nothing is fetched
// until that row is pressed. A computer is not told of new versions: its
// Updates area is the releases page (#1270).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/ui/settings_keys.dart';
import 'package:niman/src/ui/settings_updates.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/update_actions.dart';
import 'package:niman/src/ui/update_banner.dart';
import 'package:niman/src/update/app_version.dart';
import 'package:niman/src/update/release_asset.dart';
import 'package:niman/src/update/update_check.dart';

import '../fakes/fake_library_session.dart';

final UpdateAvailable _update = UpdateAvailable(
  version: AppVersion.tryParse('9.9.9')!,
  asset: const ReleaseAsset(
    name: 'niman.apk',
    downloadUrl: 'https://example.invalid/niman.apk',
  ),
);

Finder _download() => find.byKey(const Key('settings-update-download'));

bool _enabled(WidgetTester tester) =>
    tester.widget<FilledButton>(_download()).onPressed != null;

void main() {
  testWidgets('the banner clears the status bar', (tester) async {
    final session = FakeLibrarySession()..pendingUpdate = _update;
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          // A phone's status bar: 24 logical pixels over the app.
          data: const MediaQueryData(padding: EdgeInsets.only(top: 24)),
          child: Scaffold(
            body: Column(children: [UpdateAvailableBanner(session: session)]),
          ),
        ),
      ),
    );
    final banner = find.byType(MaterialBanner);
    expect(
      tester.getTopLeft(banner).dy,
      greaterThanOrEqualTo(24),
      reason: 'under the status bar its first line was cut off',
    );
    expect(
      find.descendant(
        of: banner,
        matching: find.text(AppStrings.actionDownload),
      ),
      findsOne,
    );
  });

  testWidgets('checking only checks; Download fetches', (tester) async {
    final session = FakeLibrarySession();
    var downloads = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: SettingsUpdatesSection(
              controller: session,
              checkUpdate: () async => _update,
              downloadUpdate: (_, _) async {
                downloads++;
                return false;
              },
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(_download(), findsOne, reason: 'there before any check');
    expect(_enabled(tester), isFalse, reason: 'nothing found yet');
    expect(find.text(AppStrings.updateNoneFound), findsOne);
    await tester.tap(_download());
    await tester.pumpAndSettle();
    expect(downloads, 0, reason: 'off, it fetches nothing');

    await tester.tap(find.text(AppStrings.checkForUpdatesTitle));
    await tester.pumpAndSettle();
    expect(downloads, 0, reason: 'a check is not a download');
    expect(find.text(AppStrings.updateAvailableMessage('9.9.9')), findsOne);
    expect(_enabled(tester), isTrue);

    await tester.tap(_download());
    await tester.pumpAndSettle();
    expect(downloads, 1);
  });

  testWidgets('up to date leaves Download off', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: SettingsUpdatesSection(
              controller: FakeLibrarySession(),
              checkUpdate: () async => null,
              downloadUpdate: (_, _) async => false,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.checkForUpdatesTitle));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.updateUpToDate), findsOne);
    expect(_enabled(tester), isFalse);
  });

  testWidgets('an update the scheduled check found is ready to download', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: SettingsUpdatesSection(
              controller: FakeLibrarySession()..pendingUpdate = _update,
              checkUpdate: () async => null,
              downloadUpdate: (_, _) async => false,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.updateAvailableMessage('9.9.9')), findsOne);
    expect(_enabled(tester), isTrue);
  });

  testWidgets('a download in Settings shows its bar and its Cancel, and '
      'moves neither button', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: SettingsUpdatesSection(
              controller: FakeLibrarySession()..pendingUpdate = _update,
              checkUpdate: () async => null,
              downloadUpdate: (_, _) async => false,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final place = tester.getRect(_download());
    final bar = find.byKey(const Key('update-card-progress'));
    expect(bar, findsNothing);

    expect(updateDownload.start(), isTrue);
    addTearDown(updateDownload.finish);
    updateDownload.report(42, 100);
    await tester.pump();
    expect(tester.widget<LinearProgressIndicator>(bar).value, 0.42);
    expect(find.text(AppStrings.updateDownloading(42)), findsOne);
    expect(tester.getRect(_download()), place);
    expect(_enabled(tester), isFalse, reason: 'one at a time');

    await tester.tap(find.byKey(const Key('settings-update-cancel')));
    await tester.pump();
    expect(updateDownload.cancelled, isTrue);
  });

  testWidgets('a download in the banner shows how far it got, and its '
      'Cancel stops it (#900)', (tester) async {
    final session = FakeLibrarySession()..pendingUpdate = _update;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Column(children: [UpdateAvailableBanner(session: session)]),
        ),
      ),
    );
    expect(updateDownload.start(), isTrue);
    addTearDown(updateDownload.finish);
    expect(updateDownload.start(), isFalse, reason: 'one at a time');
    updateDownload.report(42, 100);
    await tester.pump();
    expect(find.text(AppStrings.updateDownloading(42)), findsOne);
    expect(find.byKey(const Key('update-available-download')), findsNothing);
    await tester.tap(find.byKey(const Key('update-download-cancel')));
    await tester.pump();
    expect(updateDownload.cancelled, isTrue);
  });

  testWidgets(
    'a computer has the releases page, and nothing to check (#1270)',
    (tester) async {
      var checks = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: SettingsUpdatesSection(
                controller: FakeLibrarySession(),
                checkUpdate: () async {
                  checks++;
                  return _update;
                },
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(SettingsKeys.releasePage), findsOne);
      expect(find.text(AppStrings.updateReleasePage), findsOne);
      expect(find.text(AppStrings.updateFromReleasePage), findsOne);
      expect(find.byKey(SettingsKeys.autoUpdate), findsNothing);
      expect(find.byKey(SettingsKeys.checkUpdates), findsNothing);
      expect(_download(), findsNothing);
      expect(checks, 0);
    },
    variant: TargetPlatformVariant.desktop(),
  );

  testWidgets('a phone still checks, and has no releases page row', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: SettingsUpdatesSection(controller: FakeLibrarySession()),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(SettingsKeys.checkUpdates), findsOne);
    expect(find.byKey(SettingsKeys.releasePage), findsNothing);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));
}

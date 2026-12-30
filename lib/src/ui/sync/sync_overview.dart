import 'package:flutter/material.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/sync/sync_service.dart';
import 'package:niman/src/ui/history/history_labels.dart';
import 'package:niman/src/ui/settings_area.dart';
import 'package:niman/src/ui/settings_keys.dart';
import 'package:niman/src/ui/settings_rows.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/sync/server/server_overview.dart';
import 'package:niman/src/ui/sync/sync_labels.dart';
import 'package:niman/src/ui/sync/sync_overview_card.dart';

const _log = AppLogger(name: 'sync');

/// The sync settings of a library with a destination (mockup S5): the
/// status card, when it syncs, and the server with its test, certificate
/// and disconnect.
final class SyncOverview extends StatelessWidget {
  /// The overview of [sync], which has a destination.
  const new({
    required this.sync,
    required this.testing,
    required this.onSyncNow,
    required this.onEditServer,
    required this.onRetest,
    required this.onForgetCertificate,
    required this.onDisconnect,
    super.key,
  });

  /// The library's sync.
  final SyncService sync;

  /// Whether the stored destination is being tested again.
  final bool testing;

  /// Starts a sync.
  final VoidCallback onSyncNow;

  /// Opens the server form over the stored destination.
  final VoidCallback onEditServer;

  /// Tests the stored destination again.
  final VoidCallback onRetest;

  /// Forgets the certificate trusted for the destination.
  final VoidCallback onForgetCertificate;

  /// Disconnects the library from its destination.
  final VoidCallback onDisconnect;

  Future<void> _setTriggers({
    bool? autoSync,
    int? intervalSeconds,
    bool? wifiOnly,
  }) async {
    try {
      await sync.setTriggers(
        autoSync: autoSync,
        intervalSeconds: intervalSeconds,
        wifiOnly: wifiOnly,
      );
    } on Object catch (e) {
      _log.error('settings: trigger options not saved: $e');
    }
  }

  Future<void> _chooseInterval(BuildContext context) async {
    final destination = sync.status.destination;
    if (destination == null) return;
    final seconds = await showSettingsChoice<int>(
      context,
      dialogKey: const Key('sync-interval-dialog'),
      title: AppStrings.syncIntervalTitle,
      subtitle: AppStrings.syncIntervalDialogBody,
      current: destination.intervalSeconds,
      options: [
        for (final choice in syncIntervalChoices)
          SettingsOption(choice, syncIntervalLabel(choice)),
      ],
    );
    if (seconds != null) await _setTriggers(intervalSeconds: seconds);
  }

  @override
  Widget build(BuildContext context) {
    final status = sync.status;
    final destination = status.destination!;
    final now = DateTime.now();
    final caps = status.capabilities;
    final autoOff = destination.autoSync
        ? null
        : AppStrings.settingTurnOnFirst(AppStrings.syncAutoTitle);
    // The server's own rows wait for the sync that is using it, which the card
    // above shows.
    final busy = status.running;
    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        SyncOverviewCard(status: status, now: now, onSyncNow: onSyncNow),
        SettingsSection(AppStrings.syncSectionWhen),
        HighlightRow(
          key: SettingsKeys.syncAuto,
          child: SettingsSwitchRow(
            title: AppStrings.syncAutoTitle,
            description: AppStrings.syncAutoSubtitle,
            value: destination.autoSync,
            onChanged: (on) => _setTriggers(autoSync: on),
          ),
        ),
        HighlightRow(
          key: SettingsKeys.syncInterval,
          child: SettingsValueRow(
            title: AppStrings.syncIntervalTitle,
            subtitle: AppStrings.syncIntervalSubtitle,
            value: syncIntervalLabel(destination.intervalSeconds),
            disabledNote: autoOff,
            onTap: () => _chooseInterval(context),
          ),
        ),
        if (sync.offersWifiOnly)
          HighlightRow(
            key: SettingsKeys.syncWifiOnly,
            child: SettingsSwitchRow(
              title: AppStrings.syncWifiOnlyTitle,
              description: AppStrings.syncWifiOnlySubtitle,
              value: destination.wifiOnly,
              disabledNote: autoOff,
              onChanged: (on) => _setTriggers(wifiOnly: on),
            ),
          ),
        SettingsSection(AppStrings.syncSectionServer),
        if (sync.server case final server? when server.active)
          ServerOverview(server: server, onLeft: onDisconnect)
        else ...[
          HighlightRow(
            key: SettingsKeys.syncServer,
            child: SettingsValueRow(
              title: AppStrings.syncServerRow,
              subtitle: [
                if (destination.username.isNotEmpty) destination.username,
                if (caps != null && syncIsCompatibleMode(caps))
                  AppStrings.syncModeCompatible
                else if (caps != null)
                  AppStrings.syncModeFull,
              ].join(' · '),
              waiting: busy,
              onTap: onEditServer,
            ),
          ),
          HighlightRow(
            key: SettingsKeys.syncRetest,
            child: SettingsActionRow(
              waiting: busy,
              busy: testing,
              title: AppStrings.syncRetestTitle,
              description: caps == null
                  ? null
                  : AppStrings.syncProbedAgo(historyWhen(caps.probedAt, now)),
              onTap: onRetest,
            ),
          ),
        ],
        // The one certificate this destination may present, and the way
        // back out of trusting it (#454).
        if (destination.trustedCertFingerprint case final fingerprint?)
          HighlightRow(
            key: SettingsKeys.syncForgetCertificate,
            child: SettingsActionRow(
              waiting: busy,
              title: AppStrings.syncCertTrustedTitle,
              description: AppStrings.syncCertTrustedSubtitle(fingerprint),
              onTap: onForgetCertificate,
            ),
          ),
        const Divider(height: 24),
        HighlightRow(
          key: SettingsKeys.syncDisconnect,
          child: SettingsActionRow(
            waiting: busy,
            destructive: true,
            title: AppStrings.syncDisconnectTitle,
            description: AppStrings.syncDisconnectSubtitle,
            onTap: onDisconnect,
          ),
        ),
      ],
    );
  }
}

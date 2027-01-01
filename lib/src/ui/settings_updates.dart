import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/core/app_channel.dart';
import 'package:niman/src/core/changelog.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/ui/settings_area.dart';
import 'package:niman/src/ui/settings_keys.dart';
import 'package:niman/src/ui/settings_rows.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/update_actions.dart';
import 'package:niman/src/ui/update_card.dart';
import 'package:niman/src/update/update_check.dart';
import 'package:niman/src/update/update_service.dart';

/// The updates in General (issue #104): the version there is and, as the
/// build and the platform have it, the check and the download, the releases
/// page, or why there is nothing to check (#900, #1270).
final class SettingsUpdatesSection extends StatefulWidget {
  /// Creates the section for [controller]'s library session.
  const new({
    required this.controller,
    this.checkUpdate = checkThisDevice,
    this.downloadUpdate = downloadAndApplyUpdate,
    super.key,
  });

  /// The session holding the settings.
  final LibrarySession controller;

  /// Asks the release channel for an update to this device; a test hands in
  /// its own answer instead of the network's.
  final Future<UpdateAvailable?> Function() checkUpdate;

  /// Fetches [UpdateAvailable] and hands it to the platform; a test counts
  /// the calls instead. True once the platform took it.
  final Future<bool> Function(BuildContext context, UpdateAvailable update)
  downloadUpdate;

  @override
  State<SettingsUpdatesSection> createState() => _SettingsUpdatesSectionState();
}

final class _SettingsUpdatesSectionState extends State<SettingsUpdatesSection> {
  bool? _autoUpdate;
  String? _version;
  bool _checkingUpdates = false;
  UpdateCheckOutcome _outcome = UpdateCheckOutcome.none;

  /// The update the last check found, or the one the scheduled check left
  /// on the session: what the card's Download fetches. Null keeps it disabled.
  UpdateAvailable? _update;

  @override
  void initState() {
    super.initState();
    _update = widget.controller.pendingUpdate;
    if (_update != null) _outcome = UpdateCheckOutcome.available;
    unawaited(_load());
    unawaited(_loadVersion());
  }

  Future<void> _load() async {
    final autoUpdate = await widget.controller.appSettings.autoUpdateEnabled;
    if (!mounted) return;
    setState(() => _autoUpdate = autoUpdate);
  }

  Future<void> _loadVersion() async {
    try {
      final version = await appVersion();
      if (mounted) setState(() => _version = version);
    } on Exception catch (_) {
      // Display-only: no answer just leaves the line out.
    }
  }

  Future<void> _toggleAutoUpdate(bool value) async {
    final controller = widget.controller;
    await controller.appSettings.setAutoUpdateEnabled(enabled: value);
    if (mounted) {
      setState(() => _autoUpdate = value);
    }
  }

  /// Runs a manual update check (issue #81), and only checks.
  ///
  /// Works regardless of the automatic toggle. The outcome — available, up
  /// to date, or failed — lands in the card, never in a dialog; an update
  /// found enables its Download, and nothing is fetched
  /// until that is pressed: a check is not a download of 60-100 MB.
  Future<void> _checkUpdatesManually() async {
    if (_checkingUpdates) return;
    setState(() {
      _checkingUpdates = true;
    });
    try {
      final update = await widget.checkUpdate();
      if (!mounted) return;
      if (update == null) {
        const AppLogger(name: 'update').debug('manual check: up to date');
        setState(() {
          _update = null;
          _outcome = UpdateCheckOutcome.upToDate;
        });
        return;
      }
      const AppLogger(name: 'update')
          .debug('manual check: available ${update.version}');
      setState(() {
        _update = update;
        _outcome = UpdateCheckOutcome.available;
      });
    } on Object catch (error) {
      // The row stays generic; the reason goes to the debug log so an
      // exported log shows what the check tripped on (issue #81).
      const AppLogger(name: 'update').warning('manual check failed: $error');
      if (!mounted) return;
      setState(() => _outcome = UpdateCheckOutcome.failed);
    } finally {
      if (mounted) {
        setState(() => _checkingUpdates = false);
      }
    }
  }

  /// Downloads the update the check found and hands it to the platform.
  Future<void> _download() async {
    final update = _update;
    if (update == null) return;
    if (await widget.downloadUpdate(context, update)) {
      widget.controller.clearPendingUpdate();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SettingsSection(AppStrings.settingsSectionUpdates),
        if (appUpdatesItself) ...[
          HighlightRow(
            key: SettingsKeys.checkUpdates,
            child: UpdateCard(
              version: _version,
              available: _update?.version.toString(),
              outcome: _outcome,
              checking: _checkingUpdates,
              onCheck: () => unawaited(_checkUpdatesManually()),
              onDownload: () => unawaited(_download()),
            ),
          ),
          HighlightRow(
            key: SettingsKeys.autoUpdate,
            child: SettingsSwitchRow(
              title: AppStrings.autoUpdateTitle,
              description: AppStrings.autoUpdateSubtitle,
              value: _autoUpdate ?? false,
              onChanged: _toggleAutoUpdate,
            ),
          ),
        ] else ...[
          // There before the platform has answered, so that no row moves.
          SettingsIntro('${AppStrings.versionTitle} ${_version ?? ''}'),
          if (updatesFromReleasePage)
            HighlightRow(
              key: SettingsKeys.releasePage,
              child: SettingsActionRow(
                title: AppStrings.updateReleasePage,
                description: AppStrings.updateFromReleasePage,
                onTap: openReleasePage,
              ),
            )
          else
            SettingsIntro(
              key: const Key('settings-update-testing'),
              isTestingBuild
                  ? AppStrings.updateTestingBuild
                  : AppStrings.updateFromAppStore,
            ),
        ],
      ],
    );
  }
}

/// The manual check: the running version against the latest release, with
/// this device's asset.
Future<UpdateAvailable?> checkThisDevice() async {
  final current = await currentAppVersion();
  const AppLogger(name: 'update').debug('manual check from $current');
  return await checkNow(current: current);
}

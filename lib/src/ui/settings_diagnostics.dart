import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/core/app_channel.dart';
import 'package:niman/src/editor/text_input_probe.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/ui/debug_log_export.dart';
import 'package:niman/src/ui/settings_area.dart';
import 'package:niman/src/ui/settings_keys.dart';
import 'package:niman/src/ui/settings_rows.dart';
import 'package:niman/src/ui/strings.dart';

/// The Diagnostics section of Help and info (issue #104): the debug switch
/// and the log export.
final class SettingsDiagnosticsSection extends StatefulWidget {
  /// Creates the section for [controller]'s library session.
  const new({
    required this.controller,
    this.developerTools = offersDeveloperTools,
    super.key,
  });

  /// The session holding the settings.
  final LibrarySession controller;

  /// Whether the developers' tools are listed: not in a release.
  final bool developerTools;

  @override
  State<SettingsDiagnosticsSection> createState() =>
      _SettingsDiagnosticsSectionState();
}

final class _SettingsDiagnosticsSectionState
    extends State<SettingsDiagnosticsSection> {
  bool? _debugLogs;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    final debug = await widget.controller.appSettings.debugLogsEnabled;
    if (mounted) setState(() => _debugLogs = debug);
  }

  Future<void> _toggleDebugLogs(bool value) async {
    await widget.controller.appSettings.setDebugLogsEnabled(enabled: value);
    if (mounted) setState(() => _debugLogs = value);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SettingsSection(AppStrings.settingsSectionDiagnostics),
        HighlightRow(
          key: SettingsKeys.debugLogs,
          child: SettingsSwitchRow(
            title: AppStrings.debugLogsTitle,
            description: AppStrings.debugLogsSubtitle,
            value: _debugLogs ?? true,
            onChanged: _toggleDebugLogs,
          ),
        ),
        HighlightRow(
          key: SettingsKeys.exportLog,
          child: SettingsActionRow(
            title: AppStrings.exportLogTitle,
            description: AppStrings.exportLogSubtitle,
            onTap: () =>
                unawaited(DebugLogExport.run(context, widget.controller)),
          ),
        ),
        // The phase-3 spike (§8.7.1): a bare `TextInputConnection` that
        // writes down what the keyboard sends. Not a setting and not
        // searchable, nor translated — a maintainer's instrument, kept
        // where a device can reach it and out of a release.
        if (widget.developerTools)
          SettingsActionRow(
            key: const Key('text-input-probe'),
            title: 'Text input probe',
            description: 'What the keyboard sends, for the IME gate',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (context) => const TextInputProbeScreen(),
              ),
            ),
          ),
      ],
    );
  }
}

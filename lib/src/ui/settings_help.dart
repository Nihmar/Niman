import 'package:flutter/material.dart';
import 'package:niman/src/core/app_channel.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/ui/app_shortcuts.dart';
import 'package:niman/src/ui/settings_area.dart';
import 'package:niman/src/ui/settings_commands.dart';
import 'package:niman/src/ui/settings_diagnostics.dart';
import 'package:niman/src/ui/settings_help_section.dart';
import 'package:niman/src/ui/strings.dart';

/// The Help and info area of the settings: what explains Niman — the
/// commands, the Markdown it reads, the first run, what changed — and what
/// says how it is doing.
final class SettingsHelpScreen extends StatefulWidget {
  /// Creates the screen for [controller]'s library session.
  const new({
    required this.controller,
    this.highlight,
    this.openShortcuts,
    this.developerTools = offersDeveloperTools,
    super.key,
  });

  /// The session holding the settings.
  final LibrarySession controller;

  /// The row the settings search landed on, flashed once. A row of Commands,
  /// a page of its own opened from here, opens that page.
  final Key? highlight;

  /// Opens Keyboard shortcuts from Commands, at the command's row when given;
  /// null where that page does not open.
  final void Function(AppCommand? command)? openShortcuts;

  /// Whether the developers' tools are listed: not in a release.
  final bool developerTools;

  @override
  State<SettingsHelpScreen> createState() => _SettingsHelpScreenState();
}

final class _SettingsHelpScreenState extends State<SettingsHelpScreen> {
  late final bool _atCommand = AppCommand.values.any(
    (command) => commandRowKey(command) == widget.highlight,
  );

  @override
  void initState() {
    super.initState();
    if (!_atCommand) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _openCommands(widget.highlight);
    });
  }

  void _openCommands([Key? row]) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (context) => SettingsCommandsScreen(
        features: widget.controller.librarySettings.features,
        highlight: row,
        openShortcuts: widget.openShortcuts,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return SettingsAreaShell(
      title: AppStrings.settingsAreaHelp,
      controller: widget.controller,
      highlight: _atCommand ? null : widget.highlight,
      body: ListView(
        padding: const EdgeInsets.only(bottom: 16),
        children: [
          SettingsHelpSection(onCommands: _openCommands),
          SettingsDiagnosticsSection(
            controller: widget.controller,
            developerTools: widget.developerTools,
          ),
        ],
      ),
    );
  }
}

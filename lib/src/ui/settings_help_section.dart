import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:niman/src/core/changelog.dart';
import 'package:niman/src/ui/changelog.dart';
import 'package:niman/src/ui/cheatsheet/cheatsheet_screen.dart';
import 'package:niman/src/ui/settings_area.dart';
import 'package:niman/src/ui/settings_keys.dart';
import 'package:niman/src/ui/settings_rows.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/tour/tour_host.dart';
import 'package:niman/src/ui/welcome/welcome_gate.dart';

/// The Help section of Help and info: the references, the first run again,
/// and what this version is.
final class SettingsHelpSection extends StatefulWidget {
  /// Creates the section; [onCommands] opens the Commands page.
  const new({required this.onCommands, super.key});

  /// Opens the Commands page.
  final VoidCallback onCommands;

  @override
  State<SettingsHelpSection> createState() => _SettingsHelpSectionState();
}

final class _SettingsHelpSectionState extends State<SettingsHelpSection> {
  String? _version;

  @override
  void initState() {
    super.initState();
    unawaited(_loadVersion());
  }

  /// Loads the app's own version for its row (issue #80).
  Future<void> _loadVersion() async {
    try {
      final version = await appVersion();
      if (mounted) setState(() => _version = version);
    } on Exception catch (_) {
      // Display-only: no answer just leaves the row bare.
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SettingsSection(AppStrings.appMenuHelp),
        // Without a keyboard too: the phone reaches the palette's commands
        // as well, and they show there on the same conditions.
        HighlightRow(
          key: SettingsKeys.commands,
          child: SettingsValueRow(
            title: AppStrings.commandsTitle,
            subtitle: AppStrings.commandsSubtitle,
            onTap: widget.onCommands,
          ),
        ),
        // From here there is no note to insert an example in, so it copies
        // (#265).
        HighlightRow(
          key: SettingsKeys.cheatsheet,
          child: SettingsValueRow(
            title: AppStrings.cheatsheetTitle,
            onTap: () => showMarkdownCheatsheet(context),
          ),
        ),
        // The welcome again (#266), read-only, and the tour from where it was
        // left: the deck is once, but nothing of it is lost.
        HighlightRow(
          key: SettingsKeys.welcomeDeck,
          child: SettingsValueRow(
            title: AppStrings.welcomeDeckCommand,
            onTap: () => showWelcomeDeck(context),
          ),
        ),
        Consumer(
          builder: (context, ref, _) => HighlightRow(
            key: SettingsKeys.welcomeTour,
            child: SettingsValueRow(
              title: AppStrings.welcomeTourCommand,
              onTap: () => unawaited(resumeTour(context, ref)),
            ),
          ),
        ),
        HighlightRow(
          key: SettingsKeys.changelog,
          child: SettingsValueRow(
            title: AppStrings.changelogTitle,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (context) => const ChangelogScreen(),
              ),
            ),
          ),
        ),
        // A fact, nothing to change (issue #80); there before the platform
        // has answered, so that no row moves.
        HighlightRow(
          key: SettingsKeys.appVersion,
          child: SettingsRowFrame(
            title: AppStrings.versionTitle,
            description: _version ?? '',
          ),
        ),
      ],
    );
  }
}

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/core/language.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/ui/close_to_tray.dart';
import 'package:niman/src/ui/keep_open.dart';
import 'package:niman/src/ui/settings_area.dart';
import 'package:niman/src/ui/settings_keys.dart';
import 'package:niman/src/ui/settings_rows.dart';
import 'package:niman/src/ui/settings_updates.dart';
import 'package:niman/src/ui/strings.dart';

/// The General area of the settings: what the app is for every library — the
/// language it speaks, on the desktops what the window's × does, and its
/// updates.
final class SettingsGeneralScreen extends StatefulWidget {
  /// Creates the screen for [controller]'s library session.
  const new({required this.controller, this.highlight, super.key});

  /// The session holding the settings.
  final LibrarySession controller;

  /// The row the settings search landed on, flashed once.
  final Key? highlight;

  @override
  State<SettingsGeneralScreen> createState() => _SettingsGeneralScreenState();
}

final class _SettingsGeneralScreenState extends State<SettingsGeneralScreen> {
  AppLanguage _language = AppLanguage.system;
  bool _closeToTray = true;
  bool _keepOpen = false;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    final settings = widget.controller.appSettings;
    final language = await settings.language;
    final closeToTray = await settings.closeToTray;
    final keepOpen = await settings.keepOpen;
    if (!mounted) return;
    setState(() {
      _language = language;
      _closeToTray = closeToTray;
      _keepOpen = keepOpen;
    });
  }

  /// Asks which language the app speaks in, and applies it immediately
  /// (T-L10N-04): the app root listens to [AppLanguages] and rebuilds every
  /// screen.
  Future<void> _chooseLanguage() async {
    final language = await showSettingsChoice<AppLanguage>(
      context,
      dialogKey: const Key('language-dialog'),
      title: AppStrings.languageTitle,
      subtitle: AppStrings.languageSubtitle,
      current: _language,
      options: [
        SettingsOption(
          AppLanguage.system,
          AppStrings.languageName(AppLanguage.system),
        ),
        for (final language in AppLanguages.supported)
          SettingsOption(language, AppStrings.languageName(language)),
      ],
    );
    if (language == null) return;
    await widget.controller.appSettings.setLanguage(language);
    AppLanguages.choice = language;
    // The notification speaks it too.
    if (_keepOpen) unawaited(KeepOpen.apply(enabled: true));
    if (mounted) setState(() => _language = language);
  }

  Future<void> _setCloseToTray({required bool enabled}) async {
    await widget.controller.appSettings.setCloseToTray(enabled: enabled);
    CloseToTray.enabled.value = enabled;
    if (mounted) setState(() => _closeToTray = enabled);
  }

  Future<void> _setKeepOpen({required bool enabled}) async {
    await widget.controller.appSettings.setKeepOpen(enabled: enabled);
    unawaited(KeepOpen.apply(enabled: enabled, ask: enabled));
    if (mounted) setState(() => _keepOpen = enabled);
  }

  @override
  Widget build(BuildContext context) {
    return SettingsAreaShell(
      title: AppStrings.settingsAreaGeneral,
      controller: widget.controller,
      highlight: widget.highlight,
      body: ListView(
        padding: const EdgeInsets.only(bottom: 16),
        children: [
          HighlightRow(
            key: SettingsKeys.language,
            child: SettingsValueRow(
              title: AppStrings.languageTitle,
              subtitle: AppStrings.languageSubtitle,
              value: AppStrings.languageName(_language),
              choice: true,
              onTap: () => unawaited(_chooseLanguage()),
            ),
          ),
          // The window's × (#209).
          if (CloseToTray.offered)
            HighlightRow(
              key: SettingsKeys.closeToTray,
              child: SettingsSwitchRow(
                title: AppStrings.closeToTrayTitle,
                description: AppStrings.closeToTraySubtitle,
                value: _closeToTray,
                onChanged: (value) =>
                    unawaited(_setCloseToTray(enabled: value)),
              ),
            ),
          if (KeepOpen.offered)
            HighlightRow(
              key: SettingsKeys.keepOpen,
              child: SettingsSwitchRow(
                title: AppStrings.keepOpenTitle,
                description: AppStrings.keepOpenSubtitle,
                value: _keepOpen,
                onChanged: (value) => unawaited(_setKeepOpen(enabled: value)),
              ),
            ),
          SettingsUpdatesSection(controller: widget.controller),
        ],
      ),
    );
  }
}

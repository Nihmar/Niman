import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:niman/src/ui/settings_area.dart';
import 'package:niman/src/ui/settings_keys.dart';
import 'package:niman/src/ui/settings_rows.dart';
import 'package:niman/src/ui/strings.dart';

/// Whether this device has the on-screen keyboard the "keyboard on open" row
/// is about: phones and tablets only, since on a desktop it would toggle a
/// no-op (user, 2026-09-09).
bool get offersKeyboardOnOpen => switch (defaultTargetPlatform) {
  TargetPlatform.android || TargetPlatform.iOS => true,
  _ => false,
};

/// The Editor area's writing switches: typewriter mode (#70), the
/// cascading checklist (#326), link previews (#846), the properties panel
/// (#157), HTML converted on paste (#1397) and, on a phone or a tablet, the
/// keyboard on opening a note.
final class SettingsEditorWriting extends StatelessWidget {
  /// Creates the switches for their current values.
  const new({
    required this.typewriter,
    required this.cascadeChecklist,
    required this.linkPreview,
    required this.frontmatterPanel,
    required this.convertHtmlOnPaste,
    required this.smartTypography,
    required this.autofocusEditor,
    required this.onTypewriter,
    required this.onCascadeChecklist,
    required this.onLinkPreview,
    required this.onFrontmatterPanel,
    required this.onConvertHtmlOnPaste,
    required this.onSmartTypography,
    required this.onAutofocusEditor,
    super.key,
  });

  /// Whether the line being written stays in the middle of the editor.
  final bool typewriter;

  /// Whether ticking a checklist item ticks the ones nested under it.
  final bool cascadeChecklist;

  /// Whether a link shows what it points at.
  final bool linkPreview;

  /// Whether a note's properties show in a panel above it.
  final bool frontmatterPanel;

  /// Whether a plain paste of a web page's HTML goes in as Markdown.
  final bool convertHtmlOnPaste;

  /// Whether typing sets quotes, dashes and ellipses typographically.
  final bool smartTypography;

  /// Whether opening a note brings up the keyboard; null until read.
  final bool? autofocusEditor;

  /// Persists typewriter mode.
  final ValueChanged<bool> onTypewriter;

  /// Persists the cascading checklist.
  final ValueChanged<bool> onCascadeChecklist;

  /// Persists link previews.
  final ValueChanged<bool> onLinkPreview;

  /// Persists the properties panel.
  final ValueChanged<bool> onFrontmatterPanel;

  /// Persists converting HTML on paste.
  final ValueChanged<bool> onConvertHtmlOnPaste;

  /// Persists smart typography.
  final ValueChanged<bool> onSmartTypography;

  /// Persists the keyboard on opening a note.
  final ValueChanged<bool> onAutofocusEditor;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HighlightRow(
          key: SettingsKeys.typewriter,
          child: SettingsSwitchRow(
            title: AppStrings.typewriterTitle,
            description: AppStrings.typewriterSubtitle,
            value: typewriter,
            onChanged: onTypewriter,
          ),
        ),
        HighlightRow(
          key: SettingsKeys.cascadeChecklist,
          child: SettingsSwitchRow(
            title: AppStrings.cascadeChecklistTitle,
            description: AppStrings.cascadeChecklistSubtitle,
            value: cascadeChecklist,
            onChanged: onCascadeChecklist,
          ),
        ),
        HighlightRow(
          key: SettingsKeys.linkPreview,
          child: SettingsSwitchRow(
            title: AppStrings.linkPreviewTitle,
            description: AppStrings.linkPreviewSubtitle,
            value: linkPreview,
            onChanged: onLinkPreview,
          ),
        ),
        HighlightRow(
          key: SettingsKeys.frontmatterPanel,
          child: SettingsSwitchRow(
            title: AppStrings.frontmatterPanelTitle,
            description: AppStrings.frontmatterPanelSubtitle,
            value: frontmatterPanel,
            onChanged: onFrontmatterPanel,
          ),
        ),
        HighlightRow(
          key: SettingsKeys.convertHtmlOnPaste,
          child: SettingsSwitchRow(
            title: AppStrings.convertHtmlOnPasteTitle,
            description: AppStrings.convertHtmlOnPasteSubtitle,
            value: convertHtmlOnPaste,
            onChanged: onConvertHtmlOnPaste,
          ),
        ),
        HighlightRow(
          key: SettingsKeys.smartTypography,
          child: SettingsSwitchRow(
            title: AppStrings.smartTypographyTitle,
            description: AppStrings.smartTypographySubtitle,
            value: smartTypography,
            onChanged: onSmartTypography,
          ),
        ),
        if (offersKeyboardOnOpen)
          HighlightRow(
            key: SettingsKeys.keyboardOnOpen,
            child: SettingsSwitchRow(
              title: AppStrings.keyboardOnOpenTitle,
              description: AppStrings.keyboardOnOpenSubtitle,
              value: autofocusEditor ?? false,
              onChanged: onAutofocusEditor,
            ),
          ),
      ],
    );
  }
}

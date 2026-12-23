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

/// The Editor area's switches of the surface notes are written on: line
/// numbers, typewriter mode (#70), HTML converted on paste (#1397) and, on a
/// phone or a tablet, the keyboard on opening a note.
final class SettingsEditorSurface extends StatelessWidget {
  /// Creates the switches for their current values.
  const new({
    required this.lineNumbers,
    required this.typewriter,
    required this.convertHtmlOnPaste,
    required this.autofocusEditor,
    required this.onLineNumbers,
    required this.onTypewriter,
    required this.onConvertHtmlOnPaste,
    required this.onAutofocusEditor,
    super.key,
  });

  /// Whether the editor numbers its lines.
  final bool lineNumbers;

  /// Whether the line being written stays in the middle of the editor.
  final bool typewriter;

  /// Whether a plain paste of a web page's HTML goes in as Markdown.
  final bool convertHtmlOnPaste;

  /// Whether opening a note brings up the keyboard.
  final bool autofocusEditor;

  /// Persists the line numbers.
  final ValueChanged<bool> onLineNumbers;

  /// Persists typewriter mode.
  final ValueChanged<bool> onTypewriter;

  /// Persists converting HTML on paste.
  final ValueChanged<bool> onConvertHtmlOnPaste;

  /// Persists the keyboard on opening a note.
  final ValueChanged<bool> onAutofocusEditor;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HighlightRow(
          key: SettingsKeys.lineNumbers,
          child: SettingsSwitchRow(
            title: AppStrings.lineNumbersTitle,
            description: AppStrings.lineNumbersSubtitle,
            value: lineNumbers,
            onChanged: onLineNumbers,
          ),
        ),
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
          key: SettingsKeys.convertHtmlOnPaste,
          child: SettingsSwitchRow(
            title: AppStrings.convertHtmlOnPasteTitle,
            description: AppStrings.convertHtmlOnPasteSubtitle,
            value: convertHtmlOnPaste,
            onChanged: onConvertHtmlOnPaste,
          ),
        ),
        if (offersKeyboardOnOpen)
          HighlightRow(
            key: SettingsKeys.keyboardOnOpen,
            child: SettingsSwitchRow(
              title: AppStrings.keyboardOnOpenTitle,
              description: AppStrings.keyboardOnOpenSubtitle,
              value: autofocusEditor,
              onChanged: onAutofocusEditor,
            ),
          ),
      ],
    );
  }
}

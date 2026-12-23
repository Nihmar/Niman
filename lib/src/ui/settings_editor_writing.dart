import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/ui/settings_area.dart';
import 'package:niman/src/ui/settings_keys.dart';
import 'package:niman/src/ui/settings_rows.dart';
import 'package:niman/src/ui/strings.dart';

/// The Editor area's Writing section, what the library writes the same way
/// on every device: the spaces per indent level, smart typography (#1469),
/// the cascading checklist (#326) and the properties panel (#157).
final class SettingsEditorWriting extends StatelessWidget {
  /// Creates the section for the current values.
  const new({
    required this.indentWidth,
    required this.smartTypography,
    required this.cascadeChecklist,
    required this.frontmatterPanel,
    required this.onIndentWidth,
    required this.onSmartTypography,
    required this.onCascadeChecklist,
    required this.onFrontmatterPanel,
    super.key,
  });

  /// The spaces added per indent level.
  final int indentWidth;

  /// Whether typing sets quotes, dashes and ellipses typographically.
  final bool smartTypography;

  /// Whether ticking a checklist item ticks the ones nested under it.
  final bool cascadeChecklist;

  /// Whether a note's properties show in a panel above it.
  final bool frontmatterPanel;

  /// Persists the indent width chosen.
  final ValueChanged<int> onIndentWidth;

  /// Persists smart typography.
  final ValueChanged<bool> onSmartTypography;

  /// Persists the cascading checklist.
  final ValueChanged<bool> onCascadeChecklist;

  /// Persists the properties panel.
  final ValueChanged<bool> onFrontmatterPanel;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SettingsSection(
          AppStrings.featurePresetWriting,
          scope: SettingsScope.library,
        ),
        HighlightRow(
          key: SettingsKeys.indentWidth,
          child: SettingsValueRow(
            title: AppStrings.indentWidthTitle,
            subtitle: AppStrings.indentWidthSubtitle,
            value: AppStrings.indentWidthValue(indentWidth),
            onTap: () => unawaited(_chooseIndentWidth(context)),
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
          key: SettingsKeys.frontmatterPanel,
          child: SettingsSwitchRow(
            title: AppStrings.frontmatterPanelTitle,
            description: AppStrings.frontmatterPanelSubtitle,
            value: frontmatterPanel,
            onChanged: onFrontmatterPanel,
          ),
        ),
      ],
    );
  }

  /// Asks for the spaces added per indent level.
  Future<void> _chooseIndentWidth(BuildContext context) async {
    final width = await showSettingsChoice<int>(
      context,
      dialogKey: const Key('indent-width-dialog'),
      title: AppStrings.indentWidthTitle,
      subtitle: AppStrings.indentWidthSubtitle,
      current: indentWidth,
      options: [
        for (final spaces in const [2, 4, 6, 8])
          SettingsOption(spaces, AppStrings.indentWidthValue(spaces)),
      ],
    );
    if (width != null) onIndentWidth(width);
  }
}

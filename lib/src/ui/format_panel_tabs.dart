import 'package:flutter/material.dart';
import 'package:niman/src/ui/format_panel_tab.dart';

/// The three tabs the toolbar row turns into while the format panel is open
/// (#1413). The current one is a filled pill.
final class FormatPanelTabs extends StatelessWidget {
  /// The tabs, [current] on show, [onSelected] told which one was pressed.
  const new({required this.current, required this.onSelected, super.key});

  /// The tab on show.
  final FormatPanelTab current;

  /// Told the tab that was pressed.
  final ValueChanged<FormatPanelTab> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final tab in FormatPanelTab.values)
          Semantics(
            button: true,
            selected: tab == current,
            label: tab.label,
            onTap: () => onSelected(tab),
            excludeSemantics: true,
            child: InkWell(
              key: Key('format-panel-tab-${tab.name}'),
              // A tap never takes the focus from the editor.
              canRequestFocus: false,
              borderRadius: BorderRadius.circular(16),
              onTap: () => onSelected(tab),
              child: Container(
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: tab == current
                    ? BoxDecoration(
                        color: theme.colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(16),
                      )
                    : null,
                child: Text(
                  tab.label,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: tab == current
                        ? theme.colorScheme.onPrimaryContainer
                        : theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

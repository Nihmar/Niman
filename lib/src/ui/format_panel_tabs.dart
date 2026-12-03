import 'package:flutter/material.dart';
import 'package:niman/src/ui/format_panel_tab.dart';

/// The three tabs of the format panel (#1413). The current one is a filled
/// pill.
///
/// On a phone they are what the toolbar row turns into while the panel is
/// open: they share the room they are given in equal parts, as wide as the
/// row allows, and a label that does not fit its share — a long language on a
/// narrow phone — is scaled down, never covered and never scrolled away. In
/// the desktop's popover ([dense]) they are a small segmented control.
final class FormatPanelTabs extends StatelessWidget {
  /// The tabs, [current] on show, [onSelected] told which one was pressed.
  const new({
    required this.current,
    required this.onSelected,
    this.dense = false,
    super.key,
  });

  /// The tab on show.
  final FormatPanelTab current;

  /// Told the tab that was pressed.
  final ValueChanged<FormatPanelTab> onSelected;

  /// The popover's segmented control, for a pointer, not the phone's row.
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final row = Row(
      children: [
        for (final tab in FormatPanelTab.values)
          Expanded(child: _tab(theme, tab)),
      ],
    );
    if (!dense) return row;
    return Container(
      height: 32,
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: row,
    );
  }

  Widget _tab(ThemeData theme, FormatPanelTab tab) {
    final on = tab == current;
    final pill = Container(
      height: dense ? 28 : 36,
      margin: const EdgeInsets.symmetric(horizontal: 1),
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      decoration: on
          ? BoxDecoration(
              color: theme.colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(dense ? 14 : 18),
            )
          : null,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          tab.label,
          maxLines: 1,
          softWrap: false,
          style:
              (dense ? theme.textTheme.labelMedium : theme.textTheme.labelLarge)
                  ?.copyWith(
                    color: on
                        ? theme.colorScheme.onPrimaryContainer
                        : theme.colorScheme.onSurfaceVariant,
                  ),
        ),
      ),
    );
    return Semantics(
      button: true,
      selected: on,
      label: tab.label,
      onTap: () => onSelected(tab),
      excludeSemantics: true,
      child: InkWell(
        key: Key('format-panel-tab-${tab.name}'),
        // A tap never takes the focus from the editor.
        canRequestFocus: false,
        borderRadius: dense ? BorderRadius.circular(14) : null,
        onTap: () => onSelected(tab),
        child: Center(child: pill),
      ),
    );
  }
}

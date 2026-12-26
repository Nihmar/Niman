import 'package:flutter/material.dart';
import 'package:niman/src/editor/toolbar_item.dart';
import 'package:niman/src/ui/format_panel_dot.dart';
import 'package:niman/src/ui/format_panel_tab.dart';

/// The three tabs of the desktop's format popover (#1413): a small segmented
/// control for a pointer, the current one a filled pill. A label that does not
/// fit its share is scaled down, never covered and never scrolled away. The
/// phone's are `FormatPanelTabRow`.
final class FormatPanelTabs extends StatelessWidget {
  /// The tabs, [current] on show, [onSelected] told which one was pressed.
  const new({
    required this.current,
    required this.active,
    required this.onSelected,
    super.key,
  });

  /// The tab on show.
  final FormatPanelTab current;

  /// The formats on at the caret: a tab with one of them has a dot.
  final Set<ToolbarItem> active;

  /// Told the tab that was pressed.
  final ValueChanged<FormatPanelTab> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      height: 32,
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Row(
        children: [
          for (final tab in FormatPanelTab.values)
            Expanded(child: _tab(theme, tab)),
        ],
      ),
    );
  }

  Widget _tab(ThemeData theme, FormatPanelTab tab) {
    final scheme = theme.colorScheme;
    final on = tab == current;
    final pill = Container(
      height: 28,
      margin: const EdgeInsets.symmetric(horizontal: 1),
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: on
          ? BoxDecoration(
              color: scheme.onSurface,
              borderRadius: BorderRadius.circular(14),
            )
          : null,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: FormatPanelDot(
          lit: !on && tab.litBy(active),
          child: Text(
            tab.label,
            maxLines: 1,
            softWrap: false,
            style: theme.textTheme.labelMedium?.copyWith(
              color: on ? scheme.surface : scheme.onSurface,
            ),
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
        borderRadius: BorderRadius.circular(14),
        onTap: () => onSelected(tab),
        child: Center(child: pill),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:niman/src/editor/toolbar_item.dart';
import 'package:niman/src/ui/action_sheet.dart';
import 'package:niman/src/ui/format_panel_tab.dart';
import 'package:niman/src/ui/format_panel_tile.dart';

/// The controls of one tab of the format panel, in a grid of tiles that
/// scrolls when the text is large enough that they do not all fit (#1413).
final class FormatPanelGrid extends StatelessWidget {
  /// The tiles of [tab], pressing through [actions] and [menus] and lit by
  /// [active].
  const new({
    required this.tab,
    required this.actions,
    required this.menus,
    required this.active,
    super.key,
  });

  /// The tab on show.
  final FormatPanelTab tab;

  /// What each control does.
  final Map<ToolbarItem, VoidCallback> actions;

  /// The controls that open a menu, handed the tile's place.
  final Map<ToolbarItem, ValueChanged<Rect?>> menus;

  /// The formats on at the caret.
  final Set<ToolbarItem> active;

  /// The controls that are not on or off: they run, and leave nothing lit.
  static const Set<ToolbarItem> _plain = {
    ToolbarItem.heading,
    ToolbarItem.outdent,
    ToolbarItem.indent,
    ToolbarItem.image,
    ToolbarItem.table,
    ToolbarItem.columns,
    ToolbarItem.tools,
  };

  static const double _padding = 12;
  static const double _gap = 8;
  static const double _tileWidth = 88;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final room = constraints.maxWidth - 2 * _padding;
        final columns = ((room + _gap) / (_tileWidth + _gap)).floor().clamp(
          3,
          8,
        );
        final width = (room - _gap * (columns - 1)) / columns;
        return SingleChildScrollView(
          padding: const EdgeInsets.all(_padding),
          child: Wrap(
            spacing: _gap,
            runSpacing: _gap,
            children: [
              for (final item in tab.items)
                SizedBox(
                  width: width,
                  child: FormatPanelTile(
                    key: Key('format-panel-${item.id}'),
                    icon: item.icon,
                    label: item.label,
                    active: active.contains(item),
                    toggle: !_plain.contains(item),
                    onPressed: (tile) => _press(item, tile),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  void _press(ToolbarItem item, BuildContext tile) {
    if (menus[item] case final menu?) return menu(menuAnchorOf(tile));
    actions[item]?.call();
  }
}

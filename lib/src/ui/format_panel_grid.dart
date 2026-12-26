import 'package:flutter/material.dart';
import 'package:niman/src/editor/toolbar_item.dart';
import 'package:niman/src/ui/action_sheet.dart';
import 'package:niman/src/ui/format_panel_headings.dart';
import 'package:niman/src/ui/format_panel_tab.dart';
import 'package:niman/src/ui/format_panel_tile.dart';
import 'package:niman/src/ui/strings.dart';

/// The controls of one tab of the format panel (#1413): the heading strip when
/// the tab has one, then its tiles, [columns] to a row. The desktop's popover
/// shows it as it is; the phone's `FormatPanelPage` works out its measures
/// from the room it has.
///
/// Every control of the tab is there. One the note cannot run — Image, in a
/// file open outside a library — is greyed in its place, so the others are
/// where they always are, and a tap on it says why.
final class FormatPanelGrid extends StatelessWidget {
  /// The controls of [tab], pressing through [actions] and [menus] and lit by
  /// [active].
  const new({
    required this.tab,
    required this.actions,
    required this.menus,
    required this.active,
    this.columns = 2,
    this.tileHeight = 32,
    this.gap = 4,
    this.shape = FormatPanelTileShape.dense,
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

  /// How many tiles a row holds.
  final int columns;

  /// The least height of a tile.
  final double tileHeight;

  /// The space between two tiles.
  final double gap;

  /// How a tile holds its icon and its label.
  final FormatPanelTileShape shape;

  /// The space under the heading strip.
  static const double stripGap = 8;

  @override
  Widget build(BuildContext context) {
    final rows = (tab.items.length / columns).ceil();
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (tab.strip.isNotEmpty) ...[
          FormatPanelHeadings(
            items: tab.strip,
            actions: actions,
            active: active,
            dense: shape == FormatPanelTileShape.dense,
          ),
          const SizedBox(height: stripGap),
        ],
        for (var row = 0; row < rows; row++) ...[
          if (row > 0) SizedBox(height: gap),
          _row(row),
        ],
      ],
    );
  }

  /// The tiles of one row, as tall as the tallest of them.
  Widget _row(int row) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var column = 0; column < columns; column++) ...[
          if (column > 0) SizedBox(width: gap),
          Expanded(
            child: row * columns + column < tab.items.length
                ? _tile(tab.items[row * columns + column])
                : const SizedBox.shrink(),
          ),
        ],
      ],
    ),
  );

  Widget _tile(ToolbarItem item) => FormatPanelTile(
    key: Key('format-panel-${item.id}'),
    icon: item.icon,
    label: item.panelLabel,
    name: item.label,
    active: active.contains(item),
    toggle: item.toggles,
    enabled: actions.containsKey(item),
    minHeight: tileHeight,
    shape: shape,
    onPressed: (tile) => _press(item, tile),
  );

  void _press(ToolbarItem item, BuildContext tile) {
    if (menus[item] case final menu?) return menu(menuAnchorOf(tile));
    if (actions[item] case final action?) return action();
    // The two commands a note may lack.
    final why = item == ToolbarItem.view
        ? AppStrings.formatPanelNoView
        : AppStrings.formatPanelNoImage;
    ScaffoldMessenger.maybeOf(tile)
      ?..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(why)));
  }
}

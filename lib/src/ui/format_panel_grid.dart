import 'package:flutter/material.dart';
import 'package:niman/src/editor/toolbar_item.dart';
import 'package:niman/src/ui/action_sheet.dart';
import 'package:niman/src/ui/format_panel_headings.dart';
import 'package:niman/src/ui/format_panel_tab.dart';
import 'package:niman/src/ui/format_panel_tile.dart';

/// The controls of one tab of the format panel: the heading strip when the
/// tab has one, then a grid of tiles. The tiles share the height the panel
/// has, and the page scrolls only when the text is large enough that they do
/// not all fit (#1413).
final class FormatPanelGrid extends StatelessWidget {
  /// The tiles of [tab], pressing through [actions] and [menus] and lit by
  /// [active].
  const new({
    required this.tab,
    required this.actions,
    required this.menus,
    required this.active,
    this.dense = false,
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

  /// Whether the grid is the desktop's popover: two columns of 32 px items,
  /// the heading strip as short, and no scrolling.
  final bool dense;

  /// The controls that are not on or off: they run, and leave nothing lit.
  static const Set<ToolbarItem> _plain = {
    ToolbarItem.outdent,
    ToolbarItem.indent,
    ToolbarItem.image,
    ToolbarItem.embedNote,
    ToolbarItem.table,
    ToolbarItem.columns,
    ToolbarItem.eisenhower,
    ToolbarItem.mathBlock,
    ToolbarItem.footnote,
    ToolbarItem.rule,
  };

  static const double _padding = 12;
  static const double _gap = 8;
  static const double _maxWidth = 560;
  static const double _tallest = 96;
  static const double _denseGap = 4;
  static const double _denseItem = 32;
  static const int _denseColumns = 2;

  /// What the note can run of the tab's tiles and strip.
  List<ToolbarItem> get _items => tab.itemsIn(actions);
  List<ToolbarItem> get _strip => tab.stripIn(actions);

  int get _columns => dense ? _denseColumns : tab.columns;
  double get _spacing => dense ? _denseGap : _gap;

  @override
  Widget build(BuildContext context) {
    if (dense) return _popover();
    return LayoutBuilder(
      builder: (context, constraints) {
        final rows = (_items.length / tab.columns).ceil();
        final stripped = _strip.isNotEmpty;
        // What the rows share: the panel's height less its padding, the
        // strip and the gaps. Never less than a thumb's target, and past
        // that the page scrolls.
        final room =
            constraints.maxHeight -
            2 * _padding -
            (stripped ? FormatPanelHeadings.height + _padding : 0) -
            _gap * (rows - 1);
        final height = (room / rows).clamp(
          FormatPanelTile.defaultHeight,
          _tallest,
        );
        return SingleChildScrollView(
          padding: const EdgeInsets.all(_padding),
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: _maxWidth),
              child: Column(
                children: [
                  if (stripped) ...[
                    FormatPanelHeadings(
                      items: _strip,
                      actions: actions,
                      active: active,
                    ),
                    const SizedBox(height: _padding),
                  ],
                  for (var row = 0; row < rows; row++) ...[
                    if (row > 0) const SizedBox(height: _gap),
                    _row(row, height),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  /// The popover's page: the strip, then the items two to a row.
  Widget _popover() {
    final rows = (_items.length / _columns).ceil();
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (_strip.isNotEmpty) ...[
          FormatPanelHeadings(
            items: _strip,
            actions: actions,
            active: active,
            dense: true,
          ),
          const SizedBox(height: _gap),
        ],
        for (var row = 0; row < rows; row++) ...[
          if (row > 0) const SizedBox(height: _denseGap),
          _row(row, _denseItem),
        ],
      ],
    );
  }

  /// The tiles of one row, as tall as the tallest of them.
  Widget _row(int row, double height) {
    final columns = _columns;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var column = 0; column < columns; column++) ...[
            if (column > 0) SizedBox(width: _spacing),
            Expanded(
              child: row * columns + column < _items.length
                  ? _tile(_items[row * columns + column], height)
                  : const SizedBox.shrink(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _tile(ToolbarItem item, double height) {
    return FormatPanelTile(
      key: Key('format-panel-${item.id}'),
      icon: item.icon,
      label: item.label,
      active: active.contains(item),
      toggle: !_plain.contains(item),
      minHeight: height,
      dense: dense,
      onPressed: (tile) => _press(item, tile),
    );
  }

  void _press(ToolbarItem item, BuildContext tile) {
    if (menus[item] case final menu?) return menu(menuAnchorOf(tile));
    actions[item]?.call();
  }
}

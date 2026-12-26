import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:niman/src/editor/toolbar_item.dart';
import 'package:niman/src/ui/format_panel_grid.dart';
import 'package:niman/src/ui/format_panel_headings.dart';
import 'package:niman/src/ui/format_panel_layout.dart';
import 'package:niman/src/ui/format_panel_tab.dart';
import 'package:niman/src/ui/format_panel_tile.dart';

/// One section of the format panel under a thumb (#1413): its controls sized
/// to the room there is, so that at the usual text size nothing scrolls.
///
/// The tiles are as many to a row as their labels allow, whole words, two
/// lines at most; at a large text size the label goes beside the icon, on
/// fewer and wider tiles. What is then taller than the panel scrolls up and
/// down, and fades at the foot while there is more below.
final class FormatPanelPage extends StatefulWidget {
  /// The page of [tab], pressing through [actions] and [menus] and lit by
  /// [active].
  const new({
    required this.tab,
    required this.actions,
    required this.menus,
    required this.active,
    this.side = false,
    super.key,
  });

  /// The section.
  final FormatPanelTab tab;

  /// What each control does.
  final Map<ToolbarItem, VoidCallback> actions;

  /// The controls that open a menu, handed the tile's place.
  final Map<ToolbarItem, ValueChanged<Rect?>> menus;

  /// The formats on at the caret.
  final Set<ToolbarItem> active;

  /// Whether the page is one of three side by side.
  final bool side;

  @override
  State<FormatPanelPage> createState() => _FormatPanelPageState();
}

final class _FormatPanelPageState extends State<FormatPanelPage> {
  bool _more = false;

  static const double _gap = 8;

  /// A tile's height: never less than a thumb's target, never so tall that
  /// its label floats.
  static const double _shortest = 48;
  static const double _tallest = 112;

  /// A panel lower than this and wider than that is a phone on its side.
  static const double _short = 240;
  static const double _wide = 560;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final tab = widget.tab;
      final width = constraints.maxWidth;
      final (:columns, :shape) = _tiles(context, width, constraints.maxHeight);
      final rows = (tab.items.length / columns).ceil();
      final strip = tab.strip.isEmpty
          ? 0.0
          : FormatPanelHeadings.heightFor(
                  context,
                  items: tab.strip,
                  width: width,
                ) +
                FormatPanelGrid.stripGap;
      final room = constraints.maxHeight - strip - _gap * (rows - 1);
      return NotificationListener<ScrollMetricsNotification>(
        onNotification: (notification) => _measured(notification.metrics),
        child: NotificationListener<ScrollUpdateNotification>(
          onNotification: (notification) => _measured(notification.metrics),
          child: _faded(
            SingleChildScrollView(
              child: FormatPanelGrid(
                tab: tab,
                actions: widget.actions,
                menus: widget.menus,
                active: widget.active,
                columns: columns,
                tileHeight: (room / rows).clamp(_shortest, _tallest),
                gap: _gap,
                shape: shape,
              ),
            ),
          ),
        ),
      );
    },
  );

  /// Whether there is more under the foot of the page.
  bool _measured(ScrollMetrics metrics) {
    final more = metrics.extentAfter > 4;
    if (more != _more) setState(() => _more = more);
    return false;
  }

  /// [child], fading out at its foot while there is more to scroll to. The
  /// mask is always there, whole when there is nothing: putting one in and
  /// taking it out would build the page anew.
  Widget _faded(Widget child) => ShaderMask(
    blendMode: BlendMode.dstIn,
    shaderCallback: (bounds) => LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      stops: [math.max(0, 1 - 32 / math.max(bounds.height, 1)), 1],
      colors: [
        const Color(0xFF000000),
        if (_more) const Color(0x20000000) else const Color(0xFF000000),
      ],
    ).createShader(bounds),
    child: child,
  );

  /// How the tiles stand in a page [width] by [height]: the most to a row
  /// that leave every label whole.
  ({int columns, FormatPanelTileShape shape}) _tiles(
    BuildContext context,
    double width,
    double height,
  ) {
    final columns = widget.tab.columns;
    if (!formatPanelLargeText(context)) {
      final most = widget.side
          ? columns.side
          : height < _short && width >= _wide
          ? columns.short
          : columns.page;
      for (var n = most; n > 1; n--) {
        const shape = FormatPanelTileShape.over;
        if (_fits(context, shape, width, n)) return (columns: n, shape: shape);
      }
    }
    const shape = FormatPanelTileShape.beside;
    for (var n = width >= _wide ? 3 : 2; n > 1; n--) {
      if (_fits(context, shape, width, n)) return (columns: n, shape: shape);
    }
    return (columns: 1, shape: shape);
  }

  /// Whether every label is whole on a tile of [shape], [columns] to a row.
  bool _fits(
    BuildContext context,
    FormatPanelTileShape shape,
    double width,
    int columns,
  ) {
    final room =
        (width - _gap * (columns - 1)) / columns -
        2 * FormatPanelTile.sideRoom(shape) -
        FormatPanelTile.iconRoom(shape);
    if (room <= 0) return false;
    for (final item in widget.tab.items) {
      final painter = TextPainter(
        text: TextSpan(
          text: item.panelLabel,
          // As bold as a format that is on writes it: lit, it breaks no
          // differently.
          style: FormatPanelTile.labelStyle(
            context,
            shape,
          )?.copyWith(fontWeight: FontWeight.w700),
        ),
        textScaler: MediaQuery.textScalerOf(context),
        textDirection: Directionality.of(context),
        maxLines: FormatPanelTile.lines(shape),
      )..layout(maxWidth: room);
      // The narrowest a text can be is its longest word.
      final whole =
          painter.minIntrinsicWidth <= room && !painter.didExceedMaxLines;
      painter.dispose();
      if (!whole) return false;
    }
    return true;
  }
}

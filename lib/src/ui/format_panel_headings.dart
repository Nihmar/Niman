import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:niman/src/editor/toolbar_item.dart';

/// The heading strip of the format panel's Paragraph tab (#1413): body text
/// and the six heading levels in one row, the caret's level filled.
///
/// Body is a little wider than the levels, which are named `H1` to `H6`;
/// the full name of each is what a screen reader hears. Where the labels do
/// not fit one row, at a large text scale or in a narrow window, Body takes a
/// row of its own and the levels wrap into rows of three: the strip grows
/// instead of clipping a label (#1413).
final class FormatPanelHeadings extends StatelessWidget {
  /// The strip of [items] (body first, then the levels), pressing through
  /// [actions] and lit by [active].
  const new({
    required this.items,
    required this.actions,
    required this.active,
    this.dense = false,
    super.key,
  });

  /// The controls, in order.
  final List<ToolbarItem> items;

  /// What each control does.
  final Map<ToolbarItem, VoidCallback> actions;

  /// The formats on at the caret.
  final Set<ToolbarItem> active;

  /// Whether the strip is the popover's: 32 px tall, for a pointer.
  final bool dense;

  /// The strip's height: a thumb's target.
  static const double height = 52;

  /// The strip's height in the desktop's popover.
  static const double denseHeight = 32;

  static const double _gap = 4;

  /// How many levels a row holds once the strip wraps.
  static const int _perRow = 3;

  /// The room a label keeps beside its text: the cell's padding and a
  /// margin for the rounding of the text's width.
  static const double _labelRoom = 12;

  static const int _bodyFlex = 3;
  static const int _levelFlex = 2;

  static int _flex(ToolbarItem item) =>
      item.headingLevel == null ? _bodyFlex : _levelFlex;

  static String _text(ToolbarItem item) {
    final level = item.headingLevel;
    return level == null ? item.label : 'H$level';
  }

  static TextStyle? _style(ThemeData theme, ToolbarItem item) =>
      theme.textTheme.labelLarge?.copyWith(
        fontWeight: item.headingLevel == null
            ? FontWeight.w600
            : FontWeight.w700,
      );

  /// Whether the labels of [items] fit one row [width] wide, at the text
  /// scale [context] has.
  static bool _fitsOneRow(
    BuildContext context,
    List<ToolbarItem> items,
    double width,
  ) {
    final theme = Theme.of(context);
    final scaler = MediaQuery.textScalerOf(context);
    final direction = Directionality.of(context);
    final flexes = items.fold(0, (sum, item) => sum + _flex(item));
    final room = width - _gap * (items.length - 1);
    for (final item in items) {
      final painter = TextPainter(
        text: TextSpan(text: _text(item), style: _style(theme, item)),
        textScaler: scaler,
        textDirection: direction,
      )..layout();
      final cell = room * _flex(item) / flexes;
      if (painter.width + _labelRoom > cell) return false;
    }
    return true;
  }

  /// The rows of [items] once the strip wraps: what is not a level first,
  /// each on a row of its own, then the levels [_perRow] to a row.
  static List<List<ToolbarItem>> _wrapped(List<ToolbarItem> items) => [
    for (final item in items)
      if (item.headingLevel == null) [item],
    for (final levels in _chunks([
      for (final item in items)
        if (item.headingLevel != null) item,
    ]))
      levels,
  ];

  static Iterable<List<ToolbarItem>> _chunks(List<ToolbarItem> levels) sync* {
    for (var i = 0; i < levels.length; i += _perRow) {
      yield levels.sublist(i, math.min(i + _perRow, levels.length));
    }
  }

  /// How tall the strip of [items] is when laid out [width] wide in
  /// [context]: one row, or the rows it wraps into.
  static double heightFor(
    BuildContext context, {
    required List<ToolbarItem> items,
    required double width,
    bool dense = false,
  }) {
    final row = dense ? denseHeight : height;
    if (_fitsOneRow(context, items, width)) return row;
    final rows = _wrapped(items).length;
    return rows * row + (rows - 1) * _gap;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final rows = _fitsOneRow(context, items, constraints.maxWidth)
            ? [items]
            : _wrapped(items);
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (index, row) in rows.indexed) ...[
              if (index > 0) const SizedBox(height: _gap),
              _row(context, row, wrapped: rows.length > 1),
            ],
          ],
        );
      },
    );
  }

  /// One row: its cells share the width in proportion to their flex, a
  /// wrapped row's as many as the levels it holds, so the rows line up.
  Widget _row(
    BuildContext context,
    List<ToolbarItem> row, {
    required bool wrapped,
  }) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (index, item) in row.indexed) ...[
            if (index > 0) const SizedBox(width: _gap),
            Expanded(
              flex: wrapped ? 1 : _flex(item),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: dense ? denseHeight : height,
                ),
                child: _cell(context, item),
              ),
            ),
          ],
          // The last row of levels may hold fewer than the others: its
          // cells keep their width.
          if (wrapped && row.length < _perRow && row.first.headingLevel != null)
            for (var i = row.length; i < _perRow; i++) ...[
              const SizedBox(width: _gap),
              const Expanded(child: SizedBox.shrink()),
            ],
        ],
      ),
    );
  }

  Widget _cell(BuildContext context, ToolbarItem item) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final on = active.contains(item);
    final color = on ? scheme.onPrimaryContainer : scheme.onSurface;
    return Semantics(
      key: Key('format-panel-${item.id}'),
      button: true,
      toggled: on,
      label: item.label,
      onTap: () => actions[item]?.call(),
      excludeSemantics: true,
      child: Material(
        color: on ? scheme.primaryContainer : scheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(dense ? 9 : 12),
          side: BorderSide(
            color: on ? scheme.primaryContainer : scheme.outlineVariant,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          // A tap never takes the focus from the editor.
          canRequestFocus: false,
          onTap: () => actions[item]?.call(),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: Text(
                _text(item),
                maxLines: 2,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                style: _style(theme, item)?.copyWith(color: color),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

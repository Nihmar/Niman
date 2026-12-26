import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:niman/src/editor/format_on.dart';
import 'package:niman/src/editor/toolbar_item.dart';
import 'package:niman/src/ui/format_panel_layout.dart';

/// The heading strip of the format panel's Paragraph tab (#1413): body text
/// and the six heading levels, joined into one control since a line is always
/// at exactly one of them. The caret's level is lit.
///
/// The levels are named `H1` to `H6`, and Body by the panel's short word for
/// it, so the seven stand in one row on a phone; the full name of each is what
/// a screen reader hears. Where they do not fit — a column of a tablet, a
/// large text size — the strip wraps, four and three, or Body on a row of its
/// own over two rows of three: it grows instead of clipping a label.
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

  static const double _touchHeight = 48;
  static const double _largeHeight = 56;
  static const double _denseHeight = 32;

  /// The least width of a cell: a thumb's target, or a pointer's.
  static const double _touchWidth = 44;
  static const double _denseWidth = 28;

  /// The room a label keeps in its cell, both sides together.
  static const double _labelRoom = 12;

  /// How far Body's label may be scaled down for the strip to stay one row.
  static const double _leastScale = 0.8;

  static TextStyle? _style(BuildContext context) =>
      Theme.of(context).textTheme.labelLarge
          ?.copyWith(fontWeight: FontWeight.w700);

  static Size _measure(BuildContext context, ToolbarItem item) {
    final painter = TextPainter(
      text: TextSpan(text: item.panelLabel, style: _style(context)),
      textScaler: MediaQuery.textScalerOf(context),
      textDirection: Directionality.of(context),
      maxLines: 1,
    )..layout();
    final size = painter.size;
    painter.dispose();
    return size;
  }

  /// How [items] are laid out [width] wide: the rows, each cell with its
  /// width, and how tall a row is.
  static ({List<List<(ToolbarItem, double)>> rows, double height}) _layout(
    BuildContext context,
    List<ToolbarItem> items,
    double width, {
    required bool dense,
  }) {
    final least = dense ? _denseWidth : _touchWidth;
    var tallest = 0.0;
    var level = least;
    var body = least;
    for (final item in items) {
      final size = _measure(context, item);
      tallest = math.max(tallest, size.height);
      if (item.headingLevel == null) {
        body = math.max(body, size.width + _labelRoom);
      } else {
        level = math.max(level, size.width + _labelRoom);
      }
    }
    final height = math.max(
      dense
          ? _denseHeight
          : formatPanelLargeText(context)
          ? _largeHeight
          : _touchHeight,
      tallest + _labelRoom,
    );
    final others = items.length - 1;
    List<(ToolbarItem, double)> even(Iterable<ToolbarItem> row) => [
      for (final item in row) (item, width / row.length),
    ];
    final left = width - level * others;
    if (left >= body * _leastScale) {
      final first = math.min(body + _labelRoom, left);
      return (
        rows: [
          [
            (items.first, first),
            for (final item in items.skip(1)) (item, (width - first) / others),
          ],
        ],
        height: height,
      );
    }
    final half = (items.length / 2).ceil();
    if (width / half >= math.max(body, level)) {
      return (
        rows: [even(items.take(half)), even(items.skip(half))],
        height: height,
      );
    }
    final third = (others / 2).ceil();
    return (
      rows: [
        even(items.take(1)),
        even(items.skip(1).take(third)),
        even(items.skip(1 + third)),
      ],
      height: height,
    );
  }

  /// How tall the strip of [items] is when laid out [width] wide in
  /// [context].
  static double heightFor(
    BuildContext context, {
    required List<ToolbarItem> items,
    required double width,
    bool dense = false,
  }) {
    final layout = _layout(context, items, width, dense: dense);
    return layout.rows.length * layout.height;
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final radius = BorderRadius.circular(dense ? 9 : 12);
    final line = BorderSide(color: scheme.outlineVariant);
    return LayoutBuilder(
      builder: (context, constraints) {
        final layout = _layout(
          context,
          items,
          constraints.maxWidth,
          dense: dense,
        );
        return Material(
          color: scheme.surface,
          shape: RoundedRectangleBorder(borderRadius: radius),
          clipBehavior: Clip.antiAlias,
          child: DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(
              borderRadius: radius,
              border: Border.fromBorderSide(line),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final (y, row) in layout.rows.indexed)
                  SizedBox(
                    height: layout.height,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final (x, (item, width)) in row.indexed)
                          SizedBox(
                            width: width,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                border: Border(
                                  left: x > 0 ? line : BorderSide.none,
                                  top: y > 0 ? line : BorderSide.none,
                                ),
                              ),
                              child: _cell(context, item, radius),
                            ),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _cell(BuildContext context, ToolbarItem item, BorderRadius radius) {
    final scheme = Theme.of(context).colorScheme;
    final on = active.contains(item);
    return Semantics(
      key: Key('format-panel-${item.id}'),
      button: true,
      toggled: on,
      label: item.label,
      onTap: () => actions[item]?.call(),
      excludeSemantics: true,
      child: Material(
        color: on ? formatOnFill(scheme) : Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: on ? formatOnSide(scheme) : BorderSide.none,
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          // A tap never takes the focus from the editor.
          canRequestFocus: false,
          onTap: () => actions[item]?.call(),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  item.panelLabel,
                  maxLines: 1,
                  softWrap: false,
                  style: _style(context)?.copyWith(color: scheme.onSurface),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

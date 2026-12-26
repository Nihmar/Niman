import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:niman/src/editor/toolbar_item.dart';
import 'package:niman/src/ui/format_panel_dot.dart';
import 'package:niman/src/ui/format_panel_tab.dart';

/// The format panel's tabs on a phone (#1413): what the toolbar row turns
/// into while the panel is open.
///
/// They share the row in equal parts, and one pill stands on the section on
/// show. It is where the pages are, not where they are going: under a finger
/// it moves by the same fraction the page does. Inside the pill the labels
/// are the page's colours turned over, cut at its edge, so a label it is half
/// way over is readable all the way.
final class FormatPanelTabRow extends StatelessWidget {
  /// The tabs, [current] on show, the pill at [position].
  const new({
    required this.current,
    required this.position,
    required this.active,
    required this.onSelected,
    super.key,
  });

  /// The tab on show, or the one the pages are on their way to.
  final FormatPanelTab current;

  /// Where the pages are, in tabs: 0 the first, 0.5 half way to the second.
  final ValueListenable<double> position;

  /// The formats on at the caret: a tab with one of them has a dot.
  final Set<ToolbarItem> active;

  /// Told the tab that was pressed.
  final ValueChanged<FormatPanelTab> onSelected;

  /// The room a label keeps at its sides, inside its tab.
  static const double _pad = 6;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth / FormatPanelTab.values.length;
        final style = _fitted(context, theme.textTheme.labelLarge, width);
        return Stack(
          fit: StackFit.expand,
          children: [
            Row(
              children: [
                for (final tab in FormatPanelTab.values)
                  Expanded(child: _tab(tab, style, scheme.onSurface)),
              ],
            ),
            IgnorePointer(
              child: ExcludeSemantics(
                child: ClipRRect(
                  key: const Key('format-panel-tab-pill'),
                  clipper: _Pill(position),
                  child: ColoredBox(
                    color: scheme.onSurface,
                    child: Row(
                      children: [
                        for (final tab in FormatPanelTab.values)
                          Expanded(
                            child: Center(
                              child: _label(tab, style, scheme.surface),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _tab(FormatPanelTab tab, TextStyle style, Color color) => Semantics(
    button: true,
    selected: tab == current,
    label: tab.label,
    onTap: () => onSelected(tab),
    excludeSemantics: true,
    child: InkWell(
      key: Key('format-panel-tab-${tab.name}'),
      // A tap never takes the focus from the editor.
      canRequestFocus: false,
      onTap: () => onSelected(tab),
      child: Center(
        child: FormatPanelDot(
          lit: tab.litBy(active),
          child: _label(tab, style, color),
        ),
      ),
    ),
  );

  Widget _label(FormatPanelTab tab, TextStyle style, Color color) => Text(
    tab.label,
    maxLines: 1,
    softWrap: false,
    style: style.copyWith(color: color),
  );

  /// [style] at the size that puts the longest label in a tab [width] wide:
  /// its own size, or one smaller for all three — a long language, a large
  /// text size.
  static TextStyle _fitted(
    BuildContext context,
    TextStyle? style,
    double width,
  ) {
    final base = style ?? const TextStyle(fontSize: 14);
    var widest = 0.0;
    for (final tab in FormatPanelTab.values) {
      final painter = TextPainter(
        text: TextSpan(text: tab.label, style: base),
        textScaler: MediaQuery.textScalerOf(context),
        textDirection: Directionality.of(context),
        maxLines: 1,
      )..layout();
      widest = math.max(widest, painter.width);
      painter.dispose();
    }
    final scale = math.min<double>(1, (width - 2 * _pad) / widest);
    return base.copyWith(
      fontSize: (base.fontSize ?? 14) * scale,
      letterSpacing: (base.letterSpacing ?? 0) * scale,
    );
  }
}

/// The pill's outline, at a position in tabs.
final class _Pill extends CustomClipper<RRect> {
  new(this.position) : super(reclip: position);

  final ValueListenable<double> position;

  static const double _height = 36;

  @override
  RRect getClip(Size size) {
    final width = size.width / FormatPanelTab.values.length;
    return RRect.fromRectAndRadius(
      Rect.fromLTWH(
        position.value * width,
        (size.height - _height) / 2,
        width,
        _height,
      ),
      const Radius.circular(_height / 2),
    );
  }

  @override
  bool shouldReclip(_Pill oldClipper) => oldClipper.position != position;
}

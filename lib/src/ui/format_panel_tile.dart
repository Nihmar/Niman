import 'package:flutter/material.dart';
import 'package:niman/src/editor/format_on.dart';

/// How a tile holds its icon and its label.
enum FormatPanelTileShape {
  /// The icon over the label: a thumb's tile.
  over,

  /// The icon beside the label, still a thumb's: a large text size.
  beside,

  /// The icon beside the label in a 32 px row: the popover's, for a pointer.
  dense,
}

/// One control of the format panel (#1413): an outline icon and its label on a
/// tile of its own, tinted and outlined while its format is on at the caret.
/// One the note cannot run keeps its place, greyed.
final class FormatPanelTile extends StatelessWidget {
  /// A tile that runs [onPressed], handed the tile's own context for a menu
  /// to grow from.
  const new({
    required this.icon,
    required this.label,
    required this.name,
    required this.active,
    required this.toggle,
    required this.onPressed,
    this.enabled = true,
    this.minHeight = 0,
    this.shape = FormatPanelTileShape.over,
    super.key,
  });

  /// The control's outline icon.
  final IconData icon;

  /// What is written on the tile.
  final String label;

  /// What the control is called: the toolbar's tooltip for it, which a screen
  /// reader hears.
  final String name;

  /// Whether the format is on at the caret.
  final bool active;

  /// Whether the control is an on/off one, and says so to a screen reader. A
  /// heading or an indent has no state of its own to report.
  final bool toggle;

  /// Whether the note can run the control. One it cannot is drawn greyed and
  /// still takes the tap, to say why.
  final bool enabled;

  /// What a tap does.
  final ValueChanged<BuildContext> onPressed;

  /// The least height of this tile: what its row leaves it.
  final double minHeight;

  /// How the icon and the label stand.
  final FormatPanelTileShape shape;

  /// The room at each side of a tile's label, by [shape].
  static double sideRoom(FormatPanelTileShape shape) => switch (shape) {
    FormatPanelTileShape.over => 4,
    FormatPanelTileShape.beside || FormatPanelTileShape.dense => 10,
  };

  /// The width of the icon and its gap where the label stands beside it.
  static double iconRoom(FormatPanelTileShape shape) => switch (shape) {
    FormatPanelTileShape.over => 0,
    FormatPanelTileShape.beside => 22 + 10,
    FormatPanelTileShape.dense => 18 + 8,
  };

  /// The most lines a label runs to, by [shape].
  static int lines(FormatPanelTileShape shape) => switch (shape) {
    FormatPanelTileShape.over => 2,
    FormatPanelTileShape.beside => 3,
    FormatPanelTileShape.dense => 1,
  };

  /// The label's style, by [shape].
  static TextStyle? labelStyle(
    BuildContext context,
    FormatPanelTileShape shape,
  ) {
    final text = Theme.of(context).textTheme;
    return shape == FormatPanelTileShape.dense
        ? text.bodyMedium
        : text.labelMedium?.copyWith(letterSpacing: 0.1, height: 1.2);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final dense = shape == FormatPanelTileShape.dense;
    final color = enabled ? scheme.onSurface : scheme.onSurfaceVariant;
    return Semantics(
      button: true,
      enabled: enabled,
      toggled: toggle ? active : null,
      label: name,
      onTap: () => onPressed(context),
      excludeSemantics: true,
      child: Material(
        color: active
            ? formatOnFill(scheme)
            : enabled
            ? scheme.surface
            : Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(dense ? 9 : 12),
          side: active
              ? formatOnSide(scheme)
              : BorderSide(
                  color: enabled ? scheme.outlineVariant : scheme.outline,
                ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          // A tap never takes the focus from the editor.
          canRequestFocus: false,
          onTap: () => onPressed(context),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: minHeight),
            child: shape == FormatPanelTileShape.over
                ? _column(context, color)
                : _row(context, color),
          ),
        ),
      ),
    );
  }

  Text _label(BuildContext context, Color color) => Text(
    label,
    maxLines: lines(shape),
    textAlign: shape == FormatPanelTileShape.over ? TextAlign.center : null,
    overflow: TextOverflow.ellipsis,
    style: labelStyle(
      context,
      shape,
    )?.copyWith(color: color, fontWeight: active ? FontWeight.w700 : null),
  );

  /// The icon over its label.
  Widget _column(BuildContext context, Color color) => Padding(
    padding: EdgeInsets.symmetric(horizontal: sideRoom(shape), vertical: 4),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, size: 22, color: color),
        const SizedBox(height: 3),
        _label(context, color),
      ],
    ),
  );

  /// The icon, then its label.
  Widget _row(BuildContext context, Color color) {
    final dense = shape == FormatPanelTileShape.dense;
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: sideRoom(shape),
        vertical: dense ? 0 : 6,
      ),
      child: Row(
        children: [
          Icon(icon, size: dense ? 18 : 22, color: color),
          SizedBox(width: dense ? 8 : 10),
          Expanded(child: _label(context, color)),
        ],
      ),
    );
  }
}

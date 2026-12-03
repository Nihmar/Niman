import 'package:flutter/material.dart';

/// One control of the format panel (#1413): an outline icon over its label,
/// at least 48 dp tall, filled while its format is on at the caret.
final class FormatPanelTile extends StatelessWidget {
  /// A tile that runs [onPressed], handed the tile's own context for a menu
  /// to grow from.
  const new({
    required this.icon,
    required this.label,
    required this.active,
    required this.toggle,
    required this.onPressed,
    this.minHeight = defaultHeight,
    this.dense = false,
    super.key,
  });

  /// The control's outline icon.
  final IconData icon;

  /// What the control is called: the toolbar's tooltip for it.
  final String label;

  /// Whether the format is on at the caret.
  final bool active;

  /// Whether the control is an on/off one, and says so to a screen reader. A
  /// heading or an indent has no state of its own to report.
  final bool toggle;

  /// What a tap does.
  final ValueChanged<BuildContext> onPressed;

  /// The least height a tile may have: a thumb's target.
  static const double defaultHeight = 56;

  /// The least height of this tile: what its row leaves it, when the panel
  /// has room to spare.
  final double minHeight;

  /// Whether the tile is the popover's: the icon beside its label in a
  /// 32 px row, for a pointer, not above it for a thumb.
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final color = active ? scheme.onPrimaryContainer : scheme.onSurface;
    return Semantics(
      button: true,
      toggled: toggle ? active : null,
      label: label,
      onTap: () => onPressed(context),
      excludeSemantics: true,
      child: Material(
        color: active
            ? scheme.primaryContainer
            : dense
            ? scheme.surface
            : Colors.transparent,
        shape: dense
            ? RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(9),
                side: BorderSide(
                  color: active
                      ? scheme.primaryContainer
                      : scheme.outlineVariant,
                ),
              )
            : RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          // A tap never takes the focus from the editor.
          canRequestFocus: false,
          onTap: () => onPressed(context),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: minHeight),
            child: dense ? _row(theme, color) : _column(theme, color),
          ),
        ),
      ),
    );
  }

  /// The thumb's tile: the icon over its label.
  Widget _column(ThemeData theme, Color color) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, size: 22, color: color),
        const SizedBox(height: 2),
        Text(
          label,
          maxLines: 2,
          textAlign: TextAlign.center,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.labelSmall?.copyWith(color: color),
        ),
      ],
    ),
  );

  /// The popover's item: the icon, then its label, on one line.
  Widget _row(ThemeData theme, Color color) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 10),
    child: Row(
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodyMedium?.copyWith(color: color),
          ),
        ),
      ],
    ),
  );
}

/// One item of the wide shell's rail: a place, **New**, the library, the
/// trash. A pointer's item is an icon with its name under it, or the icon
/// alone where the rail is too short for the names; a thumb's is TouchRail's
/// pill with the name under it.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/ui/rail/rail_metrics.dart';

/// The tint of the active item: the accent over the rail.
Color railTint(ColorScheme scheme) => Color.alphaBlend(
  scheme.primary.withValues(alpha: 0.16),
  scheme.surfaceContainer,
);

/// What an item draws with.
enum RailItemTone {
  /// A place or a command: tinted when it is the active one.
  plain,

  /// The accent's own: **New**.
  accent,
}

/// An item of the rail: [icon] and [label], a tooltip, a tap.
final class RailItem extends StatelessWidget {
  /// An item drawn for [metrics], keyed [buttonKey] where it takes the tap.
  const new({
    required this.metrics,
    required this.buttonKey,
    required this.icon,
    required this.label,
    required this.tooltip,
    required this.onPressed,
    this.selectedIcon,
    this.selected = false,
    this.tone = RailItemTone.plain,
    this.badge,
    this.semanticLabel,
    this.onMenu,
    super.key,
  });

  /// The rail's size and whether the names show.
  final RailMetrics metrics;

  /// The key of the part that takes the tap.
  final Key buttonKey;

  /// The outline icon.
  final IconData icon;

  /// The filled icon of the active item; [icon] when null.
  final IconData? selectedIcon;

  /// The name under the icon.
  final String label;

  /// The tooltip: the name, with its key where there is one.
  final String tooltip;

  /// What a tap does; it gets the item's own context, which a popover grows
  /// from.
  final void Function(BuildContext context) onPressed;

  /// Whether this is the active place.
  final bool selected;

  /// How it is filled.
  final RailItemTone tone;

  /// What sits on the icon's corner (the library's sync dot); it rebuilds
  /// by itself, never the item.
  final Widget? badge;

  /// What a screen reader says; [label] when null.
  final String? semanticLabel;

  /// Opens the item's menu, from its own context: a right click, a long
  /// press. Null for an item with none.
  final void Function(BuildContext context)? onMenu;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final accent = tone == RailItemTone.accent;
    final fill = accent
        ? scheme.primary
        : selected
        ? railTint(scheme)
        : null;
    final ink = accent
        ? scheme.onPrimary
        : selected
        ? scheme.primary
        : scheme.onSurfaceVariant;
    final glyph = _glyph(ink);
    final named = metrics.labelled;
    return Tooltip(
      message: tooltip,
      // The name is on screen or in the semantics below; the tooltip only
      // adds the key.
      excludeFromSemantics: true,
      child: Semantics(
        button: true,
        selected: selected,
        label: semanticLabel ?? label,
        excludeSemantics: true,
        // Excluding the item's own semantics takes its tap with them.
        onTap: () => onPressed(context),
        onLongPress: onMenu == null ? null : () => onMenu!(context),
        child: metrics.touch
            ? _thumb(theme, fill: fill, ink: ink, glyph: glyph, named: named)
            : _pointer(theme, fill: fill, ink: ink, glyph: glyph, named: named),
      ),
    );
  }

  /// The icon, with its badge where it has one.
  Widget _glyph(Color ink) {
    final icon = Icon(
      selected ? selectedIcon ?? this.icon : this.icon,
      size: metrics.touch ? 22 : 20,
      color: ink,
    );
    final badge = this.badge;
    if (badge == null) return icon;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        icon,
        Positioned(right: -3, top: -3, child: badge),
      ],
    );
  }

  /// The pointer's item: [RailMetrics.itemWidth] by at least
  /// [RailMetrics.itemHeight] with the name, a square without.
  Widget _pointer(
    ThemeData theme, {
    required Color? fill,
    required Color ink,
    required Widget glyph,
    required bool named,
  }) {
    final radius = BorderRadius.circular(RailMetrics.itemRadius);
    return Material(
      color: fill ?? Colors.transparent,
      borderRadius: radius,
      child: Builder(
        builder: (context) => InkWell(
          key: buttonKey,
          borderRadius: radius,
          onTap: () => onPressed(context),
          onSecondaryTap: onMenu == null ? null : () => onMenu!(context),
          onLongPress: onMenu == null ? null : () => onMenu!(context),
          child: named
              ? ConstrainedBox(
                  // At least its height, taller under a large text scale: the
                  // rail scrolls rather than clip a name.
                  constraints: const BoxConstraints(
                    minWidth: RailMetrics.itemWidth,
                    maxWidth: RailMetrics.itemWidth,
                    minHeight: RailMetrics.itemHeight,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [glyph, _name(theme, ink)],
                  ),
                )
              : SizedBox.square(
                  dimension: RailMetrics.compactSide,
                  child: Center(child: glyph),
                ),
        ),
      ),
    );
  }

  /// The thumb's item: the pill and the name under it (TouchRail's).
  Widget _thumb(
    ThemeData theme, {
    required Color? fill,
    required Color ink,
    required Widget glyph,
    required bool named,
  }) {
    return Builder(
      builder: (context) => InkWell(
        key: buttonKey,
        onTap: () => onPressed(context),
        onSecondaryTap: onMenu == null ? null : () => onMenu!(context),
        onLongPress: onMenu == null ? null : () => onMenu!(context),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: RailMetrics.touchWidth,
            maxWidth: RailMetrics.touchWidth,
            minHeight: named ? RailMetrics.touchItemHeight : 48,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 56,
                height: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: fill,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: glyph,
              ),
              if (named) ...[const SizedBox(height: 4), _name(theme, ink)],
            ],
          ),
        ),
      ),
    );
  }

  /// The name: one line, cut with an ellipsis only when it must be.
  Widget _name(ThemeData theme, Color ink) => Text(
    label,
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
    textAlign: TextAlign.center,
    style: theme.textTheme.labelMedium?.copyWith(
      fontSize: metrics.touch ? null : 11,
      height: metrics.touch ? null : 14 / 11,
      color: ink,
      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
    ),
  );
}

/// The phone's bar as it is drawn: the places, then More, one of them
/// selected. It holds no state and asks for nothing; what makes it live is
/// `PhoneBar`, and the settings draw it as a preview.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/ui/shell_navigation.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/tour/tour_steps.dart';
import 'package:niman/src/ui/tour/tour_targets.dart';

/// The bar: a place is an icon over its name, and in landscape the two side
/// by side in a lower bar.
final class PhoneBarView extends StatelessWidget {
  /// The bar over [places] and More. [selected] is the place marked, or More
  /// when [moreSelected] is true; [moreBadge] sits on More's icon.
  const new({
    required this.places,
    required this.selected,
    required this.moreSelected,
    required this.onSelected,
    required this.onMore,
    this.moreBadge,
    this.compact = false,
    super.key,
  });

  /// The height of the bar in portrait.
  static const double height = 72;

  /// The height of the bar in landscape.
  static const double compactHeight = 48;

  /// The height the bar has in [context]: the low one in landscape.
  static double heightOf(BuildContext context) =>
      MediaQuery.orientationOf(context) == Orientation.landscape
      ? compactHeight
      : height;

  /// The height of the app bars above it in landscape: lower, as the bar is,
  /// or null for the usual one.
  static double? appBarHeightOf(BuildContext context) =>
      MediaQuery.orientationOf(context) == Orientation.landscape
      ? compactHeight
      : null;

  /// The places, in order.
  final List<ShellDestination> places;

  /// The place marked, or null for none.
  final ShellTab? selected;

  /// Whether More is the one marked.
  final bool moreSelected;

  /// A place was pressed.
  final ValueChanged<ShellTab> onSelected;

  /// More was pressed.
  final VoidCallback onMore;

  /// What sits on More's icon, or null.
  final Widget? moreBadge;

  /// Whether the bar is the low one, the name beside the icon.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      key: const Key('shell-tabs'),
      color: scheme.surfaceContainer,
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: compact ? compactHeight : height,
          child: Row(
            children: [
              for (final place in places)
                Expanded(
                  child: _Item(
                    key: Key('tab-${place.name}'),
                    icon: place.icon,
                    selectedIcon: place.selectedIcon,
                    label: place.label,
                    selected: !moreSelected && place.tab == selected,
                    compact: compact,
                    onPressed: () => onSelected(place.tab),
                  ),
                ),
              Expanded(
                child: TourTarget(
                  id: TourTargets.more,
                  child: _Item(
                    key: const Key('tab-more'),
                    icon: Icons.more_horiz,
                    selectedIcon: Icons.more_horiz,
                    label: AppStrings.tabMore,
                    selected: moreSelected,
                    compact: compact,
                    badge: moreBadge,
                    onPressed: onMore,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One place of the bar.
final class _Item extends StatelessWidget {
  const new({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.selected,
    required this.compact,
    required this.onPressed,
    this.badge,
    super.key,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final bool selected;
  final bool compact;
  final VoidCallback onPressed;
  final Widget? badge;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final color = selected
        ? scheme.onSecondaryContainer
        : scheme.onSurfaceVariant;
    final glyph = Stack(
      clipBehavior: Clip.none,
      children: [
        Icon(selected ? selectedIcon : icon, size: 24, color: color),
        if (badge != null) Positioned(top: -2, right: -3, child: badge!),
      ],
    );
    final text = Text(
      label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: theme.textTheme.labelMedium?.copyWith(
        color: selected ? scheme.onSurface : scheme.onSurfaceVariant,
        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
      ),
    );
    final pill = _Pill(
      selected: selected,
      color: scheme.secondaryContainer,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 12 : 20,
          vertical: compact ? 6 : 4,
        ),
        child: compact
            ? Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  glyph,
                  const SizedBox(width: 6),
                  Flexible(child: text),
                ],
              )
            : glyph,
      ),
    );
    return Semantics(
      container: true,
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      onTap: onPressed,
      child: InkWell(
        onTap: onPressed,
        customBorder: const StadiumBorder(),
        child: Center(
          child: compact
              ? pill
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    pill,
                    const SizedBox(height: 4),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: text,
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

/// The mark under the place the user is on: it widens from the icon's centre
/// as the place is chosen, and goes the same way.
final class _Pill extends StatelessWidget {
  const new({required this.selected, required this.color, required this.child});

  final bool selected;
  final Color color;
  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(end: selected ? 1 : 0),
    duration: MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : Durations.short4,
    curve: Curves.easeOutCubic,
    builder: (context, shown, child) => Stack(
      alignment: Alignment.center,
      children: [
        Positioned.fill(
          child: FractionallySizedBox(
            widthFactor: shown,
            child: DecoratedBox(
              decoration: ShapeDecoration(
                color: color.withValues(alpha: color.a * shown),
                shape: const StadiumBorder(),
              ),
            ),
          ),
        ),
        child!,
      ],
    ),
    child: child,
  );
}

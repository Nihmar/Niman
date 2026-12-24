/// A command of a whiteboard's selection bar (#1611): its icon alone on a
/// desktop, its name under it for a thumb.
library;

import 'dart:async';

import 'package:flutter/material.dart';

/// A command of the bar, by its icon alone or with its name under it.
final class WhiteboardBarButton extends StatelessWidget {
  /// The command called [label].
  const new({
    required this.icon,
    required this.label,
    required this.named,
    required this.onPressed,
    this.selected,
    super.key,
  });

  /// What it is drawn with.
  final IconData icon;

  /// What it is called.
  final String label;

  /// Whether the name is written under the icon.
  final bool named;

  /// Whether what it switches is on; null for a command that switches nothing.
  final bool? selected;

  /// What it does; null when it does nothing now.
  final FutureOr<void> Function()? onPressed;

  @override
  Widget build(BuildContext context) {
    final onPressed = this.onPressed;
    if (!named) {
      return IconButton(
        tooltip: label,
        isSelected: selected,
        style: (selected ?? false) ? _on(context) : null,
        icon: Icon(icon),
        onPressed: onPressed,
      );
    }
    return Semantics(
      button: true,
      enabled: onPressed != null,
      toggled: selected,
      child: InkWell(
        onTap: onPressed,
        child: _Named(
          icon: icon,
          label: label,
          enabled: onPressed != null,
          selected: selected ?? false,
        ),
      ),
    );
  }

  static ButtonStyle _on(BuildContext context) => IconButton.styleFrom(
    backgroundColor: Theme.of(context).colorScheme.secondaryContainer,
  );
}

/// A command of the bar that opens a menu.
final class WhiteboardBarMenu<T> extends StatelessWidget {
  /// The menu called [label].
  const new({
    required this.icon,
    required this.label,
    required this.named,
    required this.onSelected,
    required this.items,
    this.menuKey,
    super.key,
  });

  /// What it is drawn with.
  final IconData icon;

  /// What it is called.
  final String label;

  /// Whether the name is written under the icon.
  final bool named;

  /// Does what was chosen.
  final ValueChanged<T> onSelected;

  /// What it offers.
  final PopupMenuItemBuilder<T> items;

  /// Opens it from outside.
  final GlobalKey<PopupMenuButtonState<T>>? menuKey;

  @override
  Widget build(BuildContext context) => PopupMenuButton<T>(
    key: menuKey,
    tooltip: label,
    icon: named ? null : Icon(icon),
    onSelected: onSelected,
    itemBuilder: items,
    child: named ? _Named(icon: icon, label: label) : null,
  );
}

/// An icon with its name under it.
final class _Named extends StatelessWidget {
  const new({
    required this.icon,
    required this.label,
    this.enabled = true,
    this.selected = false,
  });

  final IconData icon;
  final String label;
  final bool enabled;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final color = !enabled
        ? scheme.onSurface.withValues(alpha: 0.38)
        : selected
        ? scheme.primary
        : scheme.onSurface;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 60),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 22, color: color),
            const SizedBox(height: 4),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelSmall?.copyWith(color: color),
            ),
          ],
        ),
      ),
    );
  }
}

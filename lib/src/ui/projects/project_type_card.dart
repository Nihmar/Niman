import 'package:flutter/material.dart';

/// One type of the New project form: its name and what it is for.
final class ProjectTypeCard extends StatelessWidget {
  /// Creates the card.
  const new({
    required this.icon,
    required this.name,
    required this.about,
    required this.selected,
    required this.onTap,
    super.key,
  });

  /// Its outline icon.
  final IconData icon;

  /// The type's name.
  final String name;

  /// What it is for.
  final String about;

  /// Whether it is the one picked.
  final bool selected;

  /// Picks it.
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? scheme.secondaryContainer : scheme.surfaceContainer,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(
            color: selected ? scheme.primary : Colors.transparent,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  icon,
                  size: 20,
                  color: selected ? scheme.primary : scheme.onSurfaceVariant,
                ),
                const SizedBox(height: 8),
                Text(name, style: theme.textTheme.titleSmall),
                const SizedBox(height: 2),
                Text(
                  about,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

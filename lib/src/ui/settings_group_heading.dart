import 'package:flutter/material.dart';

/// The heading of a group of the settings list: the app's areas, or the open
/// library's.
final class SettingsGroupHeading extends StatelessWidget {
  /// The heading [title], with what its settings apply to, [hint], after it.
  const new({required this.title, required this.hint, super.key});

  /// The group's name.
  final String title;

  /// What the group's settings apply to.
  final String hint;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 6),
      child: Semantics(
        header: true,
        // One text: the hint keeps the title's baseline, and goes on under a
        // library's long name rather than past the edge.
        child: Text.rich(
          TextSpan(
            text: title,
            style: theme.textTheme.labelLarge?.copyWith(
              color: theme.colorScheme.primary,
            ),
            children: [
              const TextSpan(text: '  '),
              TextSpan(
                text: hint,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

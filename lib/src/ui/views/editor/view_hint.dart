import 'package:flutter/material.dart';

/// The line under a choice of the view editor that says what it does.
final class ViewHint extends StatelessWidget {
  /// The hint [text].
  const new(this.text, {super.key});

  /// What it says.
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: Text(
        text,
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

/// What a form says when it has nothing to list.
final class BuilderEmpty extends StatelessWidget {
  /// A calm line saying [text].
  const new({required this.text, super.key});

  /// The line.
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(24),
    child: Text(
      text,
      textAlign: TextAlign.center,
      style: Theme.of(context).textTheme.bodyMedium
          ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
    ),
  );
}

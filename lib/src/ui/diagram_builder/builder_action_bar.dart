import 'package:flutter/material.dart';

/// The buttons that add to the list above them, wrapping when the text is
/// large.
final class BuilderActionBar extends StatelessWidget {
  /// A bar of [children], usually `AddButton`s.
  const new({required this.children, super.key});

  /// The buttons.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Material(
    color: Theme.of(context).colorScheme.surface,
    elevation: 1,
    child: SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
        child: Wrap(spacing: 8, runSpacing: 8, children: children),
      ),
    ),
  );
}

import 'package:flutter/material.dart';

/// A section's heading.
final class BuilderHeading extends StatelessWidget {
  /// A heading that says [text], with [trailing] at its end.
  const new({required this.text, this.trailing, super.key});

  /// The heading.
  final String text;

  /// What stands at its end, or null.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
    child: Row(
      children: [
        Expanded(
          child: Semantics(
            header: true,
            child: Text(text, style: Theme.of(context).textTheme.titleSmall),
          ),
        ),
        ?trailing,
      ],
    ),
  );
}

import 'package:flutter/material.dart';

/// The line of a search hit that holds its path, and at its right end what
/// goes with it ([trailing], when there is something).
///
/// The path gives way to the trailing part, so the line is one line tall
/// whether it is there or not.
final class SearchHitPath extends StatelessWidget {
  /// Creates the line for [path].
  const new(this.path, {this.trailing, super.key});

  /// The note's library-relative path.
  final String path;

  /// What sits at the right end, or null.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = Text(
      path,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: theme.textTheme.bodySmall?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
    final trailing = this.trailing;
    if (trailing == null) return text;
    return Row(
      children: [
        Expanded(child: text),
        trailing,
      ],
    );
  }
}

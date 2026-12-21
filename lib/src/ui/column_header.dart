/// The line over a place's left column: the place's name, with the column's
/// tools at its right — the notes' view pair and sort control. The library's
/// name is on the rail, and New, the sync and the trash with it, so this is
/// all a column carries. It stands as tall as the panes' tab row beside it,
/// so the two rules under them meet (#1134).
library;

import 'package:flutter/material.dart';

/// The place's [title], and [tools] at its right.
final class ColumnHeader extends StatelessWidget {
  /// The header of the place called [title], [height] tall. [name] says whose
  /// column it heads: its keys are `<name>-header` and `<name>-header-title`.
  const new({
    required this.name,
    required this.title,
    required this.height,
    this.tools = const SizedBox.shrink(),
    super.key,
  });

  /// The column's name, in the keys: `tree` for the notes'.
  final String name;

  /// The place's name: the name its rail item has.
  final String title;

  /// The row's height: the tab row's beside it.
  final double height;

  /// What sits at the right: the notes' list/grid pair and sort control;
  /// nothing for a column without tools.
  final Widget tools;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      key: Key('$name-header'),
      height: height,
      child: Row(
        children: [
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              key: Key('$name-header-title'),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          tools,
          const SizedBox(width: 4),
        ],
      ),
    );
  }
}

/// The line over the notes column: the place's name, with the view
/// pair and the sort control at its right. The library's name is on the
/// rail now, and New, the sync and the trash with it, so this is all the
/// column carries. It stands as tall as the panes' tab row beside it, so the
/// two rules under them meet (#1134).
library;

import 'package:flutter/material.dart';

/// The place's [title], and [tools] at its right.
final class TreeColumnHeader extends StatelessWidget {
  /// The header of the place called [title], [height] tall.
  const new({
    required this.title,
    required this.height,
    required this.tools,
    super.key,
  });

  /// The place's name: the name its rail item has.
  final String title;

  /// The row's height: the tab row's beside it.
  final double height;

  /// What sits at the right: the list/grid pair and the sort control.
  final Widget tools;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      key: const Key('tree-header'),
      height: height,
      child: Row(
        children: [
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              key: const Key('tree-header-title'),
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

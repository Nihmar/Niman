/// A thin upright line between two groups of a row's buttons, with room on
/// either side: how the book's and the comic's rows on a wide pane tell
/// reading, marking and the screen apart.
library;

import 'package:flutter/material.dart';

/// The line between two groups of buttons.
final class RowGroupDivider extends StatelessWidget {
  /// A line between the groups on either side of it.
  const new({super.key});

  /// The room on each side of the line.
  static const double gap = 8;

  /// The line's height, under a button's.
  static const double height = 20;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: gap),
    child: SizedBox(
      width: 1,
      height: height,
      child: ColoredBox(color: Theme.of(context).colorScheme.outlineVariant),
    ),
  );
}

import 'package:flutter/material.dart';

/// The first line of a whiteboard's card: what it is, by its icon, and what
/// it is called.
final class WhiteboardCardHeader extends StatelessWidget {
  /// A header of [icon] and [title].
  const new({
    required this.icon,
    required this.title,
    this.iconColor,
    this.maxLines = 1,
    super.key,
  });

  /// The kind of the card.
  final IconData icon;

  /// What it is called.
  final String title;

  /// The icon's colour, the card's own; null draws it muted.
  final Color? iconColor;

  /// How many lines the title may take.
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final name = Text(
      title,
      maxLines: maxLines,
      overflow: TextOverflow.ellipsis,
      style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
    );
    return LayoutBuilder(
      // In a sliver of a card the name matters more than its icon.
      builder: (context, constraints) => constraints.maxWidth < 40
          ? name
          : Row(
              crossAxisAlignment: maxLines == 1
                  ? CrossAxisAlignment.center
                  : CrossAxisAlignment.start,
              children: [
                Icon(
                  icon,
                  size: 16,
                  color: iconColor ?? theme.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 6),
                Expanded(child: name),
              ],
            ),
    );
  }
}

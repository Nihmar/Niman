/// One section of the journal's day page: its heading, with its action at
/// the right, or right after it where a pointer is, and what it holds under
/// them.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/ui/pointer_density.dart';

/// A heading line as tall with its action as without, so a section whose
/// action comes and goes with the library's features keeps its place.
final class JournalDaySection extends StatelessWidget {
  /// The section called [title], holding [child], with [action] at the
  /// right of its heading when there is one.
  const new({required this.title, required this.child, this.action, super.key});

  /// The heading's least height.
  static const double headingHeight = 40;

  /// The section's name.
  final String title;

  /// What the section holds.
  final Widget child;

  /// The section's own action, at the right of its heading.
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final name = Text(
      title,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 16),
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: headingHeight),
          child: Row(
            children: [
              // A pointer's action is part of the line it belongs to, not at
              // the far end of the page.
              if (pointerDense(theme)) ...[
                Flexible(child: name),
                const SizedBox(width: 8),
              ] else
                Expanded(child: name),
              ?action,
            ],
          ),
        ),
        child,
      ],
    );
  }
}

/// The small button a section's heading carries: an outline icon and a
/// word, in the tonal fill under a thumb and with none for a pointer.
final class JournalSectionButton extends StatelessWidget {
  /// A button with [icon] and [label].
  const new({
    required this.icon,
    required this.label,
    required this.onPressed,
    super.key,
  });

  /// The outline icon.
  final IconData icon;

  /// What the button does, in a word.
  final String label;

  /// Called when it is pressed.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => pointerDense(Theme.of(context))
      ? TextButton.icon(
          onPressed: onPressed,
          icon: Icon(icon, size: 16),
          label: Text(label),
        )
      : FilledButton.tonalIcon(
          onPressed: onPressed,
          icon: Icon(icon, size: 18),
          label: Text(label),
          style: FilledButton.styleFrom(
            visualDensity: VisualDensity.compact,
            shape: const StadiumBorder(),
          ),
        );
}

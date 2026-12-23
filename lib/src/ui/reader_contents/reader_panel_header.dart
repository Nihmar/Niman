/// The head of the reader's panel, over its contents and over its pages: the
/// part's name, how far the reading is, and the button that closes the panel.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/ui/strings.dart';

/// The head: the [title], the [count] at its end, and a close button keyed
/// [closeKey] where there is an [onClose].
final class ReaderPanelHeader extends StatelessWidget {
  /// The head.
  const new({
    required this.title,
    required this.count,
    required this.closeKey,
    this.action,
    this.onClose,
    super.key,
  });

  /// The part's name.
  final String title;

  /// How far the reading is in the part, at the head's end.
  final Widget count;

  /// What can be done to the part, before the close button.
  final Widget? action;

  /// The key of the close button.
  final Key closeKey;

  /// Closes the panel; null for a head with no button (the sheet's).
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: Padding(
        padding: const EdgeInsetsDirectional.only(start: 16, end: 4),
        child: Row(
          children: [
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleSmall,
              ),
            ),
            const SizedBox(width: 8),
            DefaultTextStyle(
              style: theme.textTheme.labelSmall!.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              child: count,
            ),
            ?action,
            if (onClose case final close?)
              IconButton(
                key: closeKey,
                tooltip: AppStrings.closeMenuTooltip,
                icon: const Icon(Icons.close),
                visualDensity: VisualDensity.compact,
                onPressed: close,
              )
            else
              const SizedBox(width: 12),
          ],
        ),
      ),
    );
  }
}

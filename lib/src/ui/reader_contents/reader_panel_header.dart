/// The head of the reader's panel, over its contents and over its pages: the
/// part's name, how far the reading is, and the button that closes the panel.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/ui/strings.dart';

/// The least height a part shows its head in: under it, as on a phone on its
/// side with the keyboard up, the room is the filter's and the list's.
const double readerPanelLeastHeaded = 160;

/// The head: the [title], the [count] at its end, and a close button keyed
/// [closeKey] where there is an [onClose]. A [switcher] between two parts
/// takes the place of both.
final class ReaderPanelHeader extends StatelessWidget {
  /// The head.
  const new({
    required this.title,
    required this.count,
    required this.closeKey,
    this.switcher,
    this.action,
    this.onClose,
    super.key,
  });

  /// The part's name.
  final String title;

  /// How far the reading is in the part, at the head's end.
  final Widget count;

  /// The switch between this part and another; null for a part on its own.
  final Widget? switcher;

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
        padding: EdgeInsetsDirectional.only(
          start: switcher == null ? 16 : 12,
          end: 4,
        ),
        child: Row(
          children: [
            if (switcher case final switcher?) ...[
              Expanded(child: switcher),
              const SizedBox(width: 4),
            ] else ...[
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
            ],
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
              SizedBox(width: switcher == null ? 12 : 4),
          ],
        ),
      ),
    );
  }
}

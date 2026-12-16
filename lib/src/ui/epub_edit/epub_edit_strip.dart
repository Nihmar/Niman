/// What the reader says of changes made to the book and not saved yet
/// (#1535): how many paragraphs, and the way back to them.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/ui/strings.dart';

/// The strip over the book: "3 paragraphs to save", Continue, Discard.
final class EpubEditStrip extends StatelessWidget {
  /// A strip for [count] changed paragraphs.
  const new({
    required this.count,
    required this.merged,
    required this.onContinue,
    required this.onDiscard,
    super.key,
  });

  /// How many paragraphs are changed.
  final int count;

  /// Whether the book changed after the changes were written, and they were
  /// applied again.
  final bool merged;

  /// Goes on editing.
  final VoidCallback onContinue;

  /// Throws the changes away, once the writer has said so.
  final VoidCallback onDiscard;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      key: const Key('epub-edit-strip'),
      color: theme.colorScheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: Row(
          children: [
            Icon(
              Icons.edit_note,
              size: 20,
              color: theme.colorScheme.onSecondaryContainer,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    AppStrings.epubEditStrip(count),
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: theme.colorScheme.onSecondaryContainer,
                    ),
                  ),
                  if (merged)
                    Text(
                      AppStrings.epubEditStripMerged,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSecondaryContainer,
                      ),
                    ),
                ],
              ),
            ),
            TextButton(
              key: const Key('epub-edit-continue'),
              onPressed: onContinue,
              child: Text(AppStrings.epubEditContinue),
            ),
            TextButton(
              key: const Key('epub-edit-discard'),
              onPressed: () async {
                final sure = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: Text(AppStrings.epubEditDiscardTitle),
                    content: Text(AppStrings.epubEditDiscardBody),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(false),
                        child: Text(AppStrings.actionCancel),
                      ),
                      TextButton(
                        key: const Key('epub-edit-discard-confirm'),
                        onPressed: () => Navigator.of(context).pop(true),
                        child: Text(AppStrings.epubEditDiscard),
                      ),
                    ],
                  ),
                );
                if (sure ?? false) onDiscard();
              },
              child: Text(AppStrings.epubEditDiscard),
            ),
          ],
        ),
      ),
    );
  }
}

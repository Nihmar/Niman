/// What the reader says when the book was saved and some notes were not
/// brought up to it (#1535): which, and the way to try again.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/ui/strings.dart';

/// The strip over the book: "The book is saved, but 2 notes could not be
/// updated", Try again.
final class EpubSaveNotesStrip extends StatelessWidget {
  /// A strip for [count] notes not updated.
  const new({required this.count, required this.onTryAgain, super.key});

  /// How many notes are still to follow the book.
  final int count;

  /// Asks the plan again.
  final VoidCallback onTryAgain;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      key: const Key('epub-save-notes-strip'),
      color: theme.colorScheme.errorContainer,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: Row(
          children: [
            Icon(
              Icons.warning_amber_outlined,
              size: 20,
              color: theme.colorScheme.onErrorContainer,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                AppStrings.epubSavedNotesFailed(count),
                style: theme.textTheme.labelLarge?.copyWith(
                  color: theme.colorScheme.onErrorContainer,
                ),
              ),
            ),
            TextButton(
              key: const Key('epub-save-try-again'),
              onPressed: onTryAgain,
              child: Text(AppStrings.epubSaveTryAgain),
            ),
          ],
        ),
      ),
    );
  }
}

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/shelf/shelf_timer.dart';
import 'package:niman/src/ui/shelf/book/local_book_review.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/unsaved_notes.dart';

/// The review of a library book on its page (#1524): its heading, the field,
/// and a line saying where it is kept, with **Open note** when the book has a
/// companion note.
final class LocalBookReviewSection extends StatelessWidget {
  /// The section of a book whose note says [saved], written by [onSave].
  /// [reviewKey] keeps the field when the page changes shape; [onOpenNote] is
  /// null while the book has no companion note.
  const new({
    required this.reviewKey,
    required this.saved,
    required this.ready,
    required this.onSave,
    required this.onOpenNote,
    this.timer = Timer.new,
    this.unsaved,
    this.bookPath,
    super.key,
  });

  /// The field's key.
  final GlobalKey reviewKey;

  /// What the note says of the review.
  final String saved;

  /// Whether the book has been read; the field is disabled before.
  final bool ready;

  /// Writes the review.
  final Future<void> Function(String review) onSave;

  /// Opens the companion note; null when there is none.
  final VoidCallback? onOpenNote;

  /// Waits for the write.
  final ShelfTimer timer;

  /// What owes the disk the text not written yet.
  final UnsavedTracker? unsaved;

  /// The book's absolute path.
  final String? bookPath;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          AppStrings.shelfReview,
          style: theme.textTheme.labelLarge?.copyWith(color: muted),
        ),
        const SizedBox(height: 8),
        LocalBookReview(
          key: reviewKey,
          saved: saved,
          enabled: ready,
          timer: timer,
          unsaved: unsaved,
          bookPath: bookPath,
          onSave: onSave,
        ),
        const SizedBox(height: 4),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              AppStrings.shelfReviewWhere,
              style: theme.textTheme.bodySmall?.copyWith(color: muted),
            ),
            if (onOpenNote != null)
              TextButton(
                key: const Key('local-book-open-note'),
                onPressed: onOpenNote,
                child: Text(AppStrings.annotationOpenNote),
              ),
          ],
        ),
      ],
    );
  }
}

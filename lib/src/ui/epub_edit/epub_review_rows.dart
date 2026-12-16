/// The lines of the review (#1535): a chapter's heading, a block's change
/// before and after with its words marked, a chapter that cannot be written,
/// a paragraph that was not placed.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/core/theme_tokens.dart';
import 'package:niman/src/epub/edit/chapter_changes.dart';
import 'package:niman/src/epub/editing/review_text.dart';
import 'package:niman/src/ui/epub_edit/epub_edit_words.dart';
import 'package:niman/src/ui/epub_edit/epub_review_controller.dart';
import 'package:niman/src/ui/strings.dart';

/// What each kind of change is called.
String epubChangeKindWords(ChapterChangeKind kind) => switch (kind) {
  ChapterChangeKind.changed => AppStrings.epubReviewKindChanged,
  ChapterChangeKind.reformatted => AppStrings.epubReviewKindReformatted,
  ChapterChangeKind.added => AppStrings.epubReviewKindAdded,
  ChapterChangeKind.removed => AppStrings.epubReviewKindRemoved,
  ChapterChangeKind.moved => AppStrings.epubReviewKindMoved,
};

/// One row of the review.
final class EpubReviewRowView extends StatelessWidget {
  /// Draws a row of a review.
  const new({
    required this.row,
    required this.controller,
    required this.titleOf,
    required this.onGoTo,
    super.key,
  });

  /// The row.
  final EpubReviewRow row;

  /// The review it is of.
  final EpubReviewController controller;

  /// A chapter's name.
  final String Function(String file) titleOf;

  /// Goes to a paragraph of a chapter, by its file and the line of its text.
  final void Function(String file, int line) onGoTo;

  @override
  Widget build(BuildContext context) => switch (row) {
    final EpubReviewChapterRow chapter => _heading(context, chapter),
    final EpubReviewChangeRow change => _change(context, change),
    final EpubReviewFailureRow failure => _failure(context, failure),
    final EpubReviewUnplacedRow unplaced => _unplaced(context, unplaced),
  };

  Widget _heading(BuildContext context, EpubReviewChapterRow chapter) =>
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
        child: Text(
          titleOf(chapter.file),
          style: Theme.of(context).textTheme.labelLarge
              ?.copyWith(color: Theme.of(context).colorScheme.primary),
        ),
      );

  List<InlineSpan> _spans(
    BuildContext context,
    List<ReviewSegment> segments, {
    required bool added,
  }) {
    final scheme = Theme.of(context).colorScheme;
    final green = SyntaxColors.of(context).task;
    return [
      for (final s in reviewExcerpt(segments))
        TextSpan(
          text: s.text,
          style: !s.marked
              ? null
              : added
              ? TextStyle(
                  backgroundColor: green.withValues(alpha: 0.18),
                  decoration: TextDecoration.underline,
                  decorationColor: green,
                )
              : TextStyle(
                  color: scheme.error,
                  decoration: TextDecoration.lineThrough,
                  decorationColor: scheme.error,
                ),
        ),
    ];
  }

  Widget _text(BuildContext context, String label, List<InlineSpan> spans) =>
      Semantics(
        label: label,
        child: Text.rich(
          TextSpan(children: spans),
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      );

  Widget _change(BuildContext context, EpubReviewChangeRow row) {
    final change = row.change;
    final before = reviewPlain(change.oldText);
    final after = reviewPlain(change.newText);
    final hint = controller.hintOf(row.file, change);
    final theme = Theme.of(context);
    final small = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final kind = change.kind;
    final shows = <Widget>[
      if (kind == ChapterChangeKind.added)
        _text(
          context,
          AppStrings.epubReviewAfter,
          _spans(context, [(text: after, marked: true)], added: true),
        )
      else if (kind == ChapterChangeKind.removed)
        _text(
          context,
          AppStrings.epubReviewBefore,
          _spans(context, [(text: before, marked: true)], added: false),
        )
      else if (kind == ChapterChangeKind.moved)
        _text(context, AppStrings.epubReviewAfter, [TextSpan(text: after)])
      else ...[
        _text(
          context,
          AppStrings.epubReviewBefore,
          _spans(context, reviewSegments(before, after), added: false),
        ),
        const SizedBox(height: 2),
        _text(
          context,
          AppStrings.epubReviewAfter,
          _spans(context, reviewSegments(after, before), added: true),
        ),
      ],
    ];
    return Padding(
      key: ValueKey<Object>(change),
      padding: const EdgeInsets.fromLTRB(20, 8, 8, 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${titleOf(row.file)} · ${epubChangeKindWords(kind)}',
                  style: small,
                ),
                const SizedBox(height: 2),
                ...shows,
                if (hint.follow > 0)
                  _hint(
                    context,
                    Icons.edit_outlined,
                    AppStrings.epubReviewHintFollow(hint.follow),
                  ),
                if (hint.lost > 0)
                  _hint(
                    context,
                    Icons.edit_outlined,
                    AppStrings.epubReviewHintLost(hint.lost),
                  ),
              ],
            ),
          ),
          IconButton(
            key: ValueKey<String>('review-undo-${change.line}-${row.file}'),
            tooltip: AppStrings.epubReviewUndo,
            icon: const Icon(Icons.undo),
            onPressed: controller.canUndo
                ? () => unawaited(controller.undo(row.file, change))
                : null,
          ),
        ],
      ),
    );
  }

  Widget _hint(BuildContext context, IconData icon, String text) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        children: [
          Icon(icon, size: 14, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              text,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _failure(BuildContext context, EpubReviewFailureRow row) {
    final theme = Theme.of(context);
    final failure = row.chapter.failure!;
    return Padding(
      key: ValueKey<String>('review-failure-${row.chapter.file}'),
      padding: const EdgeInsets.fromLTRB(20, 8, 12, 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.error_outline, color: theme.colorScheme.error, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppStrings.epubReviewCannot,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                ),
                if (failure.excerpt.isNotEmpty)
                  Text(failure.excerpt, style: theme.textTheme.bodyMedium),
                Text(
                  epubFailureWords(failure),
                  style: theme.textTheme.bodySmall,
                ),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: TextButton(
                    key: ValueKey<String>('review-goto-${row.chapter.file}'),
                    onPressed: () => onGoTo(
                      row.chapter.file,
                      failure.line < 0 ? 0 : failure.line,
                    ),
                    child: Text(AppStrings.epubReviewGoTo),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _unplaced(BuildContext context, EpubReviewUnplacedRow row) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${titleOf(row.file)} · ${AppStrings.epubReviewUnplacedNote}',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          Text(reviewPlain(row.text), style: theme.textTheme.bodyMedium),
        ],
      ),
    );
  }
}

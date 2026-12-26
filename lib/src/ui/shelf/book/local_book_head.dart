import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/shelf/covers/cover_request.dart';
import 'package:niman/src/shelf/grid/shelf_read_state.dart';
import 'package:niman/src/shelf/shelf_timer.dart';
import 'package:niman/src/ui/shelf/book/local_book_actions.dart';
import 'package:niman/src/ui/shelf/book/local_book_authors.dart';
import 'package:niman/src/ui/shelf/book/local_book_controller.dart';
import 'package:niman/src/ui/shelf/book/local_book_description.dart';
import 'package:niman/src/ui/shelf/book/local_book_facts.dart';
import 'package:niman/src/ui/shelf/book/local_book_rating.dart';
import 'package:niman/src/ui/shelf/book/local_book_review_section.dart';
import 'package:niman/src/ui/shelf/book/local_book_state_line.dart';
import 'package:niman/src/ui/shelf/book_cover.dart';
import 'package:niman/src/ui/shelf/book_cover_tile.dart';
import 'package:niman/src/ui/shelf/rewrite/book_rewrite_words.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/unsaved_notes.dart';

/// Everything of a library book's page above its highlights (#1524): the
/// cover, the title, the author, the facts, whether it is read, the buttons,
/// the stars, the review and what the book says it is about.
///
/// A wide page puts the cover at the start and all the rest beside it; a
/// narrow one a small cover beside the title, then the stars across the
/// width, the buttons side by side and the review.
final class LocalBookHead extends StatelessWidget {
  /// The head of the book [controller] reads.
  ///
  /// The cover is asked of [covers]; the origin's name of [catalogName].
  /// [reviewKey] keeps the review field when the page changes shape.
  const new({
    required this.controller,
    required this.wide,
    required this.reviewKey,
    required this.catalogName,
    required this.onOpen,
    required this.onReadAgain,
    required this.onOpenNote,
    this.onReadIncognito,
    this.covers,
    this.onAuthor,
    this.onEditDetails,
    this.onSetCover,
    this.onDelete,
    this.timer = Timer.new,
    this.unsaved,
    this.bookPath,
    super.key,
  });

  /// The width of a wide page's cover.
  static const double coverWidth = 200;

  /// The space between a wide page's cover and the rest.
  static const double gap = 24;

  /// The height of a narrow page's cover.
  static const double coverHeight = 150;

  /// The width a narrow page's title is given at least, at normal text size,
  /// to stand beside the cover.
  static const double minTitleWidth = 140;

  /// The book.
  final LocalBookController controller;

  /// Whether the page is wide.
  final bool wide;

  /// The review's key.
  final GlobalKey reviewKey;

  /// Where the cover is asked for.
  final BookCoverSource? covers;

  /// The name of the catalog with the id, or null when it is not known.
  final String? Function(String catalogId) catalogName;

  /// Opens the book in the reader.
  final VoidCallback onOpen;

  /// Opens the book at its start.
  final VoidCallback onReadAgain;

  /// Opens the book in incognito; null where that is not offered.
  final VoidCallback? onReadIncognito;

  /// Asks what the book is to say of itself; null when it cannot be changed.
  final VoidCallback? onEditDetails;

  /// Asks for a cover for the book; null when it cannot be given one.
  final VoidCallback? onSetCover;

  /// Deletes the book; null where nothing can be deleted.
  final VoidCallback? onDelete;

  /// Opens the companion note.
  final ValueChanged<String> onOpenNote;

  /// Shows the books of an author; null leaves the name plain.
  final ValueChanged<String>? onAuthor;

  /// Waits for the review's write.
  final ShelfTimer timer;

  /// What owes the disk the review's text not written yet.
  final UnsavedTracker? unsaved;

  /// The book's absolute path.
  final String? bookPath;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = controller;
    final book = c.book;
    final id = c.catalogId;
    final facts = localBookFacts(
      book,
      withPath: wide,
      origin: id == null ? null : catalogName(id),
    );
    final titles = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(
            book.name,
            key: const Key('local-book-title'),
            style: wide
                ? theme.textTheme.headlineMedium
                : theme.textTheme.headlineSmall,
          ),
        ),
        LocalBookAuthors(authors: book.authors, onAuthor: onAuthor),
        const SizedBox(height: 4),
        Text(
          facts,
          key: const Key('local-book-facts'),
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
    final ready = c.loaded != null;
    final status = c.hasFailed && !ready
        ? _Failure(onRetry: c.retry)
        : LocalBookStateLine(
            state: ready ? c.state : null,
            finished: c.finished,
            progress: c.progress,
          );
    final actions = LocalBookActions(
      wide: wide,
      ready: ready,
      reading: c.state == ShelfReadState.reading,
      read: c.isRead,
      annotates: c.annotates,
      hasPlace: c.hasPlace,
      onOpen: onOpen,
      onReadAgain: onReadAgain,
      onReadIncognito: onReadIncognito,
      onToggleRead: () => unawaited(c.markRead(read: !c.isRead)),
      onEditDetails: onEditDetails,
      onSetCover: onSetCover,
      rewriteBar: switch (c.rewriteBar) {
        final bar? => bookRewriteFailureWords(bar),
        null => null,
      },
      onDelete: onDelete,
    );
    final rating = c.annotates
        ? LocalBookRating(
            stars: c.stars,
            ready: ready,
            wide: wide,
            onChanged: (value) => unawaited(c.rate(value)),
          )
        : null;
    final companion = c.companion;
    final review = c.annotates
        ? LocalBookReviewSection(
            reviewKey: reviewKey,
            saved: c.review,
            ready: ready,
            onSave: c.writeReview,
            onOpenNote: companion == null ? null : () => onOpenNote(companion),
            timer: timer,
            unsaved: unsaved,
            bookPath: bookPath,
          )
        : null;
    final about = switch (c.description) {
      final text? => LocalBookDescription(text: text),
      null => null,
    };
    if (wide) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BookCover(
            book: book,
            height: coverWidth / BookCoverTile.aspect,
            source: covers,
          ),
          const SizedBox(width: gap),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                titles,
                const SizedBox(height: 12),
                status,
                const SizedBox(height: 12),
                actions,
                if (rating != null) ...[const SizedBox(height: 16), rating],
                if (review != null) ...[const SizedBox(height: 16), review],
                if (about != null) ...[const SizedBox(height: 16), about],
              ],
            ),
          ),
        ],
      );
    }
    final cover = BookCover(book: book, height: coverHeight, source: covers);
    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [titles, const SizedBox(height: 8), status],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, box) {
            // Where large text leaves the title a few letters to a line, the
            // cover gives the width up and stands above it.
            final room = box.maxWidth - coverHeight * BookCoverTile.aspect - 16;
            final scale = MediaQuery.textScalerOf(context).scale(1);
            if (room < minTitleWidth * scale) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [cover, const SizedBox(height: 12), text],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                cover,
                const SizedBox(width: 16),
                Expanded(child: text),
              ],
            );
          },
        ),
        if (rating != null) ...[const SizedBox(height: 12), rating],
        const SizedBox(height: 8),
        actions,
        if (review != null) ...[const SizedBox(height: 20), review],
        if (about != null) ...[const SizedBox(height: 20), about],
      ],
    );
  }
}

// The first read failed: what the page has to say instead of the book's state.
final class _Failure extends StatelessWidget {
  const new({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Wrap(
      key: const Key('local-book-failed'),
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 8,
      children: [
        Text(
          AppStrings.shelfLoadFailed,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.error,
          ),
        ),
        TextButton(
          key: const Key('local-book-retry'),
          onPressed: onRetry,
          child: Text(AppStrings.actionRetry),
        ),
      ],
    );
  }
}

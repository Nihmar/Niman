import 'package:flutter/material.dart';
import 'package:niman/src/shelf/book_kind.dart';
import 'package:niman/src/shelf/covers/cover_request.dart';
import 'package:niman/src/shelf/duplicates/book_duplicates.dart';
import 'package:niman/src/shelf/duplicates/book_likeness.dart';
import 'package:niman/src/shelf/grid/shelf_read_state.dart';
import 'package:niman/src/shelf/shelf_book.dart';
import 'package:niman/src/ui/shelf/book_cover.dart';
import 'package:niman/src/ui/shelf/catalog_format_text.dart';
import 'package:niman/src/ui/shelf/filters/shelf_filter_labels.dart';
import 'package:niman/src/ui/shelf/grid/shelf_origin_line.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:path/path.dart' as p;

/// Some books that look like one, in the Shelf's duplicates: why they do, what
/// tells each apart, the one to keep, and what can be done with them.
final class BookDuplicatesCard extends StatelessWidget {
  /// The card of [group], [kept] the book of it to keep. [onPick] picks
  /// another, [onKeep] keeps it and [onNotDuplicates] sets the group aside;
  /// either is null while it cannot be done. [isKeeping] says the others are
  /// being taken away, and [onBook] opens a book's page.
  const new({
    required this.group,
    required this.kept,
    required this.onPick,
    required this.onKeep,
    required this.onNotDuplicates,
    required this.onBook,
    this.isKeeping = false,
    this.covers,
    this.origin,
    super.key,
  });

  /// The books.
  final BookDuplicates group;

  /// The one to keep.
  final BookDuplicate kept;

  /// Picks the book at a path.
  final ValueChanged<String> onPick;

  /// Keeps the one picked.
  final VoidCallback? onKeep;

  /// Says that they are not the same book.
  final VoidCallback? onNotDuplicates;

  /// Opens the page of a book.
  final ValueChanged<ShelfBook> onBook;

  /// Whether the others are being taken away.
  final bool isKeeping;

  /// Where the cover is asked for.
  final BookCoverSource? covers;

  /// What is said of the catalog a book came from.
  final ShelfOriginLabel? origin;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final quiet = theme.textTheme.bodySmall?.copyWith(
      color: scheme.onSurfaceVariant,
    );
    return Material(
      color: scheme.surfaceContainer,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BookCover(book: kept.book, height: 72, source: covers),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        group.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall,
                      ),
                      if (group.books.first.book.authors.isNotEmpty)
                        Text(
                          group.books.first.book.authors.join(', '),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: quiet,
                        ),
                      const SizedBox(height: 6),
                      _Likeness(group.likeness),
                    ],
                  ),
                ),
              ],
            ),
          ),
          RadioGroup<String>(
            groupValue: kept.path,
            onChanged: (path) {
              if (path != null && !isKeeping) onPick(path);
            },
            child: Column(
              children: [
                for (final book in group.books)
                  RadioListTile<String>(
                    key: Key('book-duplicate-${book.path}'),
                    value: book.path,
                    dense: true,
                    title: Text(book.path, style: theme.textTheme.bodyMedium),
                    subtitle: Text(_facts(context, book), style: quiet),
                    secondary: IconButton(
                      key: Key('book-duplicate-page-${book.path}'),
                      tooltip: AppStrings.shelfBookDetails,
                      icon: const Icon(Icons.info_outline),
                      onPressed: () => onBook(book.book),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
            child: Wrap(
              alignment: WrapAlignment.end,
              spacing: 8,
              runSpacing: 4,
              children: [
                TextButton(
                  key: Key('book-duplicates-not-${group.books.first.path}'),
                  onPressed: isKeeping ? null : onNotDuplicates,
                  child: Text(AppStrings.shelfNotDuplicates),
                ),
                OutlinedButton(
                  key: Key('book-duplicates-keep-${group.books.first.path}'),
                  onPressed: onKeep,
                  child: isKeeping
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(AppStrings.attachmentKeepOne),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// What tells [one] apart from the others.
  String _facts(BuildContext context, BookDuplicate one) {
    final item = one.item;
    final book = one.book;
    final languages = {for (final other in group.books) other.book.language};
    return [
      if (book.kind == BookKind.comic)
        p.extension(one.path).replaceFirst('.', '').toUpperCase()
      else
        ShelfLabels.kind(book.kind),
      catalogSizeText(one.file.size),
      MaterialLocalizations.of(context)
          .formatShortDate(one.file.modified.toLocal()),
      if (languages.length > 1) ?book.language,
      if (item.state == ShelfReadState.read)
        ShelfLabels.state(ShelfReadState.read)
      else if (item.progress case final progress?)
        '${(progress * 100).round()}%'
      else if (one.isPlaced)
        ShelfLabels.state(ShelfReadState.reading),
      if (item.rating case final stars?) AppStrings.shelfStars(stars),
      if (one.reviewed) AppStrings.shelfWithReview,
      if (one.annotated) AppStrings.shelfWithHighlights,
      if (one.file.uses > 0) AppStrings.attachmentUsedIn(one.file.uses),
      ?ShelfOriginLine.textOf(item.catalogId, origin),
    ].join(' · ');
  }
}

/// Why the books of a group look like one: filled when it is sure.
final class _Likeness extends StatelessWidget {
  const new(this.likeness);

  final BookLikeness likeness;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final sure = likeness == BookLikeness.identical;
    return DecoratedBox(
      key: Key('book-likeness-${likeness.name}'),
      decoration: BoxDecoration(
        color: sure ? scheme.secondaryContainer : null,
        border: Border.all(
          color: sure ? scheme.secondaryContainer : scheme.outlineVariant,
        ),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        child: Text(
          switch (likeness) {
            BookLikeness.identical => AppStrings.shelfSameFile,
            BookLikeness.identifier => AppStrings.shelfSameIdentifier,
            BookLikeness.title => AppStrings.shelfSameTitle,
          },
          style: theme.textTheme.labelMedium?.copyWith(
            color: sure ? scheme.onSecondaryContainer : scheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

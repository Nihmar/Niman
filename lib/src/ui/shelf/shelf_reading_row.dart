import 'package:flutter/material.dart';
import 'package:niman/src/reading/reading_positions.dart';
import 'package:niman/src/shelf/book_kind.dart';
import 'package:niman/src/shelf/covers/cover_request.dart';
import 'package:niman/src/shelf/shelf_book.dart';
import 'package:niman/src/ui/pointer_density.dart';
import 'package:niman/src/ui/shelf/book_cover.dart';
import 'package:niman/src/ui/shelf/book_cover_frame.dart';
import 'package:niman/src/ui/shelf/book_cover_tile.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:path/path.dart' as p;

/// The Shelf's **Reading** row (#1523): the books, comics and PDFs read
/// last, the latest first, each with how far the reader got. A tap opens
/// the file in its reader.
///
/// Given [books], each card shows the book's cover and title, in a place that
/// is the same size whether the book is known yet or its cover has come;
/// without, the card has its kind's icon and the file's name.
final class ShelfReadingRow extends StatelessWidget {
  /// The row over [entries], opening a file through [onOpen]; [books] are
  /// the index's books by library-relative path, and [covers] asks for their
  /// covers.
  const new({
    required this.entries,
    required this.onOpen,
    this.books,
    this.covers,
    super.key,
  });

  /// The files being read, the latest first.
  final List<ReadingEntry> entries;

  /// Opens the file at its library-relative path.
  final ValueChanged<String> onOpen;

  /// The books of the files being read, by path; null when covers are not
  /// shown. A file the index does not know yet is not in it.
  final Map<String, ShelfBook>? books;

  /// Where the covers are asked for.
  final BookCoverSource? covers;

  /// The width of one card.
  static const double cardWidth = 232;

  /// The height of a cover on a card.
  static const double coverHeight = 64;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Text(
            AppStrings.shelfReading,
            style: theme.textTheme.titleSmall,
          ),
        ),
        if (entries.isEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text(
              AppStrings.homeReadingEmpty,
              key: const Key('shelf-reading-empty'),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          )
        else
          SizedBox(
            // The cards' height follows the text: two lines of title and the
            // bar must fit when the text is large.
            height: MediaQuery.textScalerOf(context).scale(80),
            child: ListView.separated(
              key: const Key('shelf-reading'),
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: entries.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, i) => _ReadingCard(
                entry: entries[i],
                onOpen: onOpen,
                books: books,
                covers: covers,
              ),
            ),
          ),
      ],
    );
  }
}

final class _ReadingCard extends StatelessWidget {
  const new({
    required this.entry,
    required this.onOpen,
    required this.books,
    required this.covers,
  });

  final ReadingEntry entry;
  final ValueChanged<String> onOpen;
  final Map<String, ShelfBook>? books;
  final BookCoverSource? covers;

  /// What the file is, by its name: a comic when it is none of the others.
  static BookKind _kindOf(String path) => BookKind.of(path) ?? BookKind.comic;

  Widget _lead(BuildContext context) {
    final shown = books;
    if (shown == null) {
      return Icon(
        bookKindIcon(_kindOf(entry.path)),
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      );
    }
    final book = shown[entry.path];
    return book == null
        ? ExcludeSemantics(
            child: BookCoverFrame(
              height: ShelfReadingRow.coverHeight,
              child: BookCoverTile(
                kind: _kindOf(entry.path),
                height: ShelfReadingRow.coverHeight,
              ),
            ),
          )
        : BookCover(
            book: book,
            height: ShelfReadingRow.coverHeight,
            source: covers,
          );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final progress = entry.progress;
    return SizedBox(
      width: ShelfReadingRow.cardWidth,
      child: Card.outlined(
        key: Key('shelf-reading-${entry.path}'),
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => onOpen(entry.path),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                _lead(context),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        books?[entry.path]?.name ??
                            p.basenameWithoutExtension(entry.path),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (progress != null) ...[
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Expanded(
                              child: LinearProgressIndicator(
                                value: progress,
                                minHeight: pointerDense(theme) ? 3 : 4,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '${(progress * 100).floor()}%',
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

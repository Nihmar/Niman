import 'package:flutter/material.dart';
import 'package:niman/src/shelf/covers/cover_request.dart';
import 'package:niman/src/shelf/grid/shelf_item.dart';
import 'package:niman/src/shelf/shelf_book.dart';
import 'package:niman/src/ui/pointer_density.dart';
import 'package:niman/src/ui/shelf/actions/shelf_book_actions.dart';
import 'package:niman/src/ui/shelf/actions/shelf_book_ink.dart';
import 'package:niman/src/ui/shelf/actions/shelf_book_mark.dart';
import 'package:niman/src/ui/shelf/actions/shelf_book_semantics.dart';
import 'package:niman/src/ui/shelf/book_cover.dart';
import 'package:niman/src/ui/shelf/grid/shelf_origin_line.dart';
import 'package:niman/src/ui/strings.dart';

/// The Shelf's **Reading** row (#1523): the books begun and not read, the
/// latest first, each with its cover, title, author and how far the reader
/// got. A tap opens the file in its reader, and a button its page.
///
/// A card has the same size whether the cover has come or not, and so does the
/// row, so nothing moves under a thumb.
final class ShelfReadingRow extends StatelessWidget {
  /// The row over [items], opening a file through [onOpen] and a book's page
  /// through [onBook]; [covers] asks for their covers. While [loading] and
  /// without books, the row says nothing yet.
  const new({
    required this.items,
    required this.onOpen,
    required this.onBook,
    this.covers,
    this.origin,
    this.loading = false,
    this.actions,
    super.key,
  });

  /// The books being read, the latest first.
  final List<ShelfItem> items;

  /// Opens the file at its library-relative path.
  final ValueChanged<String> onOpen;

  /// Opens a book's page.
  final ValueChanged<ShelfBook> onBook;

  /// Where the covers are asked for.
  final BookCoverSource? covers;

  /// What a card's line of origin says for its book's catalog.
  final ShelfOriginLabel? origin;

  /// Each book's menu and the selection.
  final ShelfBookActions? actions;

  /// Whether the books are still being read for the first time.
  final bool loading;

  /// The height of a cover on a card, on a pointer and under a thumb.
  static double coverHeight(ThemeData theme) => pointerDense(theme) ? 106 : 84;

  static const double _padding = 12;
  static const double _gap = 12;
  static const double _titleFont = 14;
  static const double _smallFont = 12;
  static const double _originFont = 11;
  static const double _lineHeight = 1.3;

  /// The height of a card: the cover, or the text when it is taller.
  static double cardHeight(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    final text =
        scaler.scale(_titleFont) * _lineHeight * 2 +
        scaler.scale(_smallFont) * _lineHeight * 2 +
        scaler.scale(_originFont) * _lineHeight +
        6;
    final cover = coverHeight(Theme.of(context));
    return (cover > text ? cover : text) + _padding * 2;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 16, 8),
          child: Text(
            AppStrings.shelfReading,
            style: theme.textTheme.titleSmall,
          ),
        ),
        if (items.isEmpty)
          if (!loading)
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 8),
              child: Text(
                AppStrings.homeReadingEmpty,
                key: const Key('shelf-reading-empty'),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            )
          else
            const SizedBox.shrink()
        else
          SizedBox(
            height: cardHeight(context),
            child: ListView.separated(
              key: const Key('shelf-reading'),
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, i) => _ReadingCard(
                key: ValueKey(items[i].book.path),
                item: items[i],
                onOpen: onOpen,
                onBook: onBook,
                covers: covers,
                origin: origin,
                actions: actions,
              ),
            ),
          ),
      ],
    );
  }
}

final class _ReadingCard extends StatelessWidget {
  const new({
    required this.item,
    required this.onOpen,
    required this.onBook,
    required this.covers,
    required this.origin,
    required this.actions,
    super.key,
  });

  final ShelfItem item;
  final ValueChanged<String> onOpen;
  final ValueChanged<ShelfBook> onBook;
  final BookCoverSource? covers;
  final ShelfOriginLabel? origin;
  final ShelfBookActions? actions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final book = item.book;
    final bar = item.bar;
    final from = ShelfOriginLine.textOf(item.catalogId, origin);
    final muted = theme.colorScheme.onSurfaceVariant;
    return SizedBox(
      width: pointerDense(theme) ? 320 : 280,
      child: Card.outlined(
        key: Key('shelf-reading-${book.path}'),
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        child: _press(
          child: Padding(
            padding: const EdgeInsets.all(ShelfReadingRow._padding),
            child: Row(
              children: [
                Stack(
                  children: [
                    BookCover(
                      book: book,
                      height: ShelfReadingRow.coverHeight(theme),
                      source: covers,
                    ),
                    if (actions?.selection case final selection?)
                      Positioned.fill(
                        child: ShelfBookMark(
                          path: book.path,
                          selection: selection,
                        ),
                      ),
                  ],
                ),
                const SizedBox(width: ShelfReadingRow._gap),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        book.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontSize: ShelfReadingRow._titleFont,
                          height: ShelfReadingRow._lineHeight,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (book.authors.isNotEmpty)
                        Text(
                          book.authors.first,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontSize: ShelfReadingRow._smallFont,
                            height: ShelfReadingRow._lineHeight,
                            color: muted,
                          ),
                        ),
                      if (from != null)
                        ShelfOriginLine(
                          text: from,
                          fontSize: ShelfReadingRow._originFont,
                          height: ShelfReadingRow._lineHeight,
                        ),
                      if (bar != null) ...[
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Expanded(
                              child: LinearProgressIndicator(
                                value: bar,
                                minHeight: pointerDense(theme) ? 3 : 4,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '${(bar * 100).floor()}%',
                              style: theme.textTheme.bodySmall?.copyWith(
                                fontSize: ShelfReadingRow._smallFont,
                                height: ShelfReadingRow._lineHeight,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                IconButton(
                  key: Key('shelf-reading-about-${book.path}'),
                  tooltip: AppStrings.shelfBookDetails,
                  icon: const Icon(Icons.info_outline),
                  onPressed: () => onBook(book),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _press({required Widget child}) {
    void open() => onOpen(item.book.path);
    return ShelfBookSemantics(
      item: item,
      onTap: open,
      actions: actions,
      child: ShelfBookInk(
        item: item,
        onTap: open,
        actions: actions,
        child: child,
      ),
    );
  }
}

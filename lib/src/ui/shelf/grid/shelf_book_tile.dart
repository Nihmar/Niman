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
import 'package:niman/src/ui/shelf/book_cover_tile.dart';
import 'package:niman/src/ui/shelf/grid/shelf_origin_line.dart';
import 'package:niman/src/ui/shelf/grid/shelf_stars.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:path/path.dart' as p;

/// A book of the Shelf's grid (#1523): its cover with the format's badge and,
/// right under it, how far it was read; the title, the first author, where it
/// came from when a catalog gave it, and the stars when it has them. A tap
/// opens the book's page.
///
/// The tile is as tall as [extentFor] says at a given width and text scale,
/// with or without origin, stars and bar: their place is kept, so nothing
/// moves when a rating or a position comes.
final class ShelfBookTile extends StatelessWidget {
  /// The tile of [item], opened through [onOpen]; [covers] asks for its cover.
  const new({
    required this.item,
    required this.onOpen,
    this.covers,
    this.origin,
    this.actions,
    super.key,
  });

  /// The book and what its reader made of it.
  final ShelfItem item;

  /// Opens the book's page.
  final ValueChanged<ShelfBook> onOpen;

  /// Where the cover is asked for.
  final BookCoverSource? covers;

  /// What the line of origin says for the book's catalog.
  final ShelfOriginLabel? origin;

  /// The book's menu and the selection; null where there is neither.
  final ShelfBookActions? actions;

  static const double _gap = 6;
  static const double _titleFont = 13;
  static const double _authorFont = 12;
  static const double _originFont = 11;
  static const double _lineHeight = 1.3;
  static const double _starsPlace = 16;
  static const double _barGap = 3;
  static const double _barHeight = 3;

  /// The height of a tile [width] wide, at the text scale of [context].
  static double extentFor(BuildContext context, double width) {
    final scaler = MediaQuery.textScalerOf(context);
    return width / BookCoverTile.aspect +
        _barGap +
        _barHeight +
        _gap +
        // A line of text is whole pixels high.
        (scaler.scale(_titleFont) * _lineHeight).ceilToDouble() +
        (scaler.scale(_authorFont) * _lineHeight).ceilToDouble() +
        scaler.scale(_originFont) * _lineHeight +
        _gap / 2 +
        _starsPlace;
  }

  /// What the badge says: the file's own extension, upper-cased.
  static String format(ShelfItem item) {
    final extension = p.extension(item.book.path);
    return extension.length > 1
        ? extension.substring(1).toUpperCase()
        : item.book.kind.name.toUpperCase();
  }

  /// What the badge of the chapters says: the one the reader is in and how
  /// many they are, or how many alone; null for a book of one, and for one
  /// whose chapters are not known.
  static String? chapters(ShelfItem item) {
    final count = item.chapters;
    if (count == null || count < 2) return null;
    final reached = item.chapterReached;
    return reached == null
        ? AppStrings.shelfChapters(count)
        : '${reached.at} / ${reached.of}';
  }

  String? get _origin => ShelfOriginLine.textOf(item.catalogId, origin);

  String _label() {
    final book = item.book;
    final bar = item.bar;
    return [
      book.name,
      ?book.authors.isEmpty ? null : book.authors.first,
      ?_origin,
      format(item),
      ?item.rating == null ? null : AppStrings.shelfStars(item.rating!),
      if (item.chapterReached case (:final at, :final of)
          when bar != null && of > 1)
        AppStrings.epubProgressBook((bar * 100).floor(), at, of)
      else ...[
        ?bar == null ? null : '${(bar * 100).floor()}%',
        ?chapters(item),
      ],
    ].join(', ');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final book = item.book;
    final bar = item.bar;
    final rating = item.rating;
    final authors = book.authors;
    final origin = _origin;
    const strut = StrutStyle(
      fontSize: _titleFont,
      height: _lineHeight,
      forceStrutHeight: true,
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        return ShelfBookSemantics(
          item: item,
          label: _label(),
          onTap: () => onOpen(book),
          actions: actions,
          child: SizedBox(
            width: width,
            height: extentFor(context, width),
            child: Stack(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Stack(
                      children: [
                        BookCover(
                          book: book,
                          height: width / BookCoverTile.aspect,
                          source: covers,
                        ),
                        PositionedDirectional(
                          start: 5,
                          bottom: 5,
                          end: 5,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            spacing: 4,
                            children: [
                              _Badge(text: format(item)),
                              if (chapters(item) case final text?)
                                Flexible(
                                  child: _Badge(
                                    key: const Key('shelf-tile-chapters'),
                                    text: text,
                                  ),
                                ),
                            ],
                          ),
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
                    const SizedBox(height: _barGap),
                    SizedBox(
                      height: _barHeight,
                      child: bar == null
                          ? null
                          : LinearProgressIndicator(
                              key: const Key('shelf-tile-bar'),
                              value: bar,
                              minHeight: _barHeight,
                            ),
                    ),
                    const SizedBox(height: _gap),
                    Text(
                      book.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      strutStyle: strut,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontSize: _titleFont,
                        height: _lineHeight,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      authors.isEmpty ? '' : authors.first,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      strutStyle: const StrutStyle(
                        fontSize: _authorFont,
                        height: _lineHeight,
                        forceStrutHeight: true,
                      ),
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontSize: _authorFont,
                        height: _lineHeight,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    SizedBox(
                      height:
                          MediaQuery.textScalerOf(context).scale(_originFont) *
                          _lineHeight,
                      child: origin == null
                          ? null
                          : ShelfOriginLine(
                              text: origin,
                              fontSize: _originFont,
                              height: _lineHeight,
                            ),
                    ),
                    const SizedBox(height: _gap / 2),
                    SizedBox(
                      height: _starsPlace,
                      child: rating == null
                          ? null
                          : Align(
                              alignment: AlignmentDirectional.topStart,
                              child: ShelfStars(stars: rating),
                            ),
                    ),
                  ],
                ),
                Positioned.fill(
                  child: Material(
                    type: MaterialType.transparency,
                    child: ShelfBookInk(
                      item: item,
                      actions: actions,
                      inkKey: Key('shelf-book-${book.path}'),
                      borderRadius: BorderRadius.circular(
                        pointerDense(theme) ? 3 : 4,
                      ),
                      onTap: () => onOpen(book),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

final class _Badge extends StatelessWidget {
  const new({required this.text, super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surface.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(3),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
        child: Text(
          text,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 9,
            height: 1.2,
            fontWeight: FontWeight.w700,
            color: scheme.onSurface,
          ),
        ),
      ),
    );
  }
}

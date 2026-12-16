import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:niman/src/shelf/book_kind.dart';

/// The outline icon of a kind of book: a PDF, a comic, an EPUB.
IconData bookKindIcon(BookKind kind) => switch (kind) {
  BookKind.pdf => Icons.picture_as_pdf_outlined,
  BookKind.epub => Icons.menu_book_outlined,
  BookKind.comic => Icons.collections_bookmark_outlined,
};

/// What stands in a cover's place while it comes, and when there is none:
/// the book's title, and its author when there is room, on a tint of the
/// theme taken from the title; or, where a title does not fit, the kind's
/// icon.
final class BookCoverTile extends StatelessWidget {
  /// A tile of a book [kind], [height] tall, titled [title].
  const new({
    required this.kind,
    required this.height,
    this.title,
    this.author,
    super.key,
  });

  /// What the book is.
  final BookKind kind;

  /// The tile's height; its width is [BookCoverTile.aspect] of it.
  final double height;

  /// The title, or null when none is known: the icon is drawn.
  final String? title;

  /// The first author, when the book names one.
  final String? author;

  /// The width of a tile, as a share of its height.
  static const double aspect = 0.7;

  /// Below this height a title does not fit, and the icon is drawn.
  static const double titleFrom = 56;

  /// The tint a title gets on [scheme]: a hue from the title over the
  /// theme's own surface, dark enough or light enough that the theme's text
  /// reads on it.
  static Color tintOf(ColorScheme scheme, String title) {
    final hash = title.codeUnits.fold<int>(7, (h, c) => (h * 31 + c) & 0xFFFFF);
    final hue = HSLColor.fromAHSL(1, (hash % 360).toDouble(), 0.55, 0.5);
    return Color.alphaBlend(
      hue.toColor().withValues(alpha: 0.3),
      scheme.surfaceContainerHighest,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final name = title?.trim() ?? '';
    final base = (height * 0.1).clamp(9, 14).toDouble();
    final style = theme.textTheme.labelSmall?.copyWith(
      fontSize: base,
      height: 1.2,
      fontWeight: FontWeight.w600,
      color: scheme.onSurface,
    );
    final lineHeight =
        MediaQuery.textScalerOf(context).scale(base) * (style?.height ?? 1.2);
    final padding = math.max<double>(4, height * 0.07);
    final lines = ((height - padding * 2) / lineHeight).floor();
    final showsTitle = name.isNotEmpty && height >= titleFrom && lines >= 1;
    final authorFits = showsTitle && author != null && lines >= 5;
    return ColoredBox(
      color: name.isEmpty
          ? scheme.surfaceContainerHighest
          : tintOf(scheme, name),
      child: showsTitle
          ? Padding(
              padding: EdgeInsets.all(padding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Flexible(
                    child: Text(
                      name,
                      maxLines: math.min(6, lines - (authorFits ? 1 : 0)),
                      overflow: TextOverflow.ellipsis,
                      style: style,
                    ),
                  ),
                  if (authorFits)
                    Text(
                      author!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: style?.copyWith(fontWeight: FontWeight.w400),
                    ),
                ],
              ),
            )
          : Center(
              child: Icon(
                bookKindIcon(kind),
                size: math.max(16, height * 0.4),
                color: scheme.onSurfaceVariant,
              ),
            ),
    );
  }
}

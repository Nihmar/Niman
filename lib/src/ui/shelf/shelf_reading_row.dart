import 'package:flutter/material.dart';
import 'package:niman/src/reading/reading_positions.dart';
import 'package:niman/src/ui/pointer_density.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:path/path.dart' as p;

/// The Shelf's **Reading** row (#1523): the books, comics and PDFs read
/// last, the latest first, each with how far the reader got. A tap opens
/// the file in its reader.
final class ShelfReadingRow extends StatelessWidget {
  /// The row over [entries], opening a file through [onOpen].
  const new({required this.entries, required this.onOpen, super.key});

  /// The files being read, the latest first.
  final List<ReadingEntry> entries;

  /// Opens the file at its library-relative path.
  final ValueChanged<String> onOpen;

  /// The width of one card.
  static const double cardWidth = 232;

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
              itemBuilder: (context, i) =>
                  _ReadingCard(entry: entries[i], onOpen: onOpen),
            ),
          ),
      ],
    );
  }
}

final class _ReadingCard extends StatelessWidget {
  const new({required this.entry, required this.onOpen});

  final ReadingEntry entry;
  final ValueChanged<String> onOpen;

  /// The icon of the file's kind: a PDF, a comic, a book.
  static IconData _iconOf(String path) =>
      switch (p.extension(path).toLowerCase()) {
        '.pdf' => Icons.picture_as_pdf_outlined,
        '.epub' => Icons.menu_book_outlined,
        _ => Icons.collections_bookmark_outlined,
      };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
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
                Icon(_iconOf(entry.path), color: scheme.onSurfaceVariant),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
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

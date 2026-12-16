import 'package:flutter/material.dart';
import 'package:niman/src/ui/shelf/book/local_book_stars.dart';
import 'package:niman/src/ui/strings.dart';

/// The reader's stars on a library book's page (#1524). A wide page names
/// them and says what a second tap does; a narrow one spreads them across the
/// width.
final class LocalBookRating extends StatelessWidget {
  /// The stars of a book that has [stars]; [onChanged] takes the new ones.
  /// Until the book is [ready] they keep their place and do nothing.
  const new({
    required this.stars,
    required this.ready,
    required this.wide,
    required this.onChanged,
    super.key,
  });

  /// The stars now, 1 to 5; null for none.
  final int? stars;

  /// Whether the book has been read.
  final bool ready;

  /// Whether the page is wide.
  final bool wide;

  /// Takes the stars chosen.
  final ValueChanged<int?> onChanged;

  @override
  Widget build(BuildContext context) {
    final stars = LocalBookStars(
      stars: this.stars,
      enabled: ready,
      spread: !wide,
      onChanged: onChanged,
    );
    if (!wide) return stars;
    final theme = Theme.of(context);
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 12,
      children: [
        ExcludeSemantics(child: Text(AppStrings.shelfYourRating)),
        stars,
        ExcludeSemantics(
          child: Text(
            AppStrings.shelfRatingHint,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}

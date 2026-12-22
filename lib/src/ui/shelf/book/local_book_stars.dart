import 'package:flutter/material.dart';
import 'package:niman/src/annotations/file_verdict.dart';
import 'package:niman/src/ui/shelf/grid/shelf_stars.dart';
import 'package:niman/src/ui/strings.dart';

/// A library book's stars, five in a row, the reader's to change (#1524).
///
/// A tap on a star gives its number; a tap on the one that is chosen takes
/// the stars away. Each star is a button named by its number, the chosen one
/// marked selected, and takes the keyboard's focus.
final class LocalBookStars extends StatelessWidget {
  /// The [stars] of the book, 1 to 5, null for none; [onChanged] gets the new
  /// ones. Without it, or when not [enabled], the stars keep their place and
  /// do nothing.
  const new({
    required this.stars,
    required this.onChanged,
    this.enabled = true,
    this.spread = false,
    this.size = 28,
    this.place = 48,
    super.key,
  });

  /// The stars now.
  final int? stars;

  /// Takes the stars chosen: 1 to 5, or null when the chosen one was tapped.
  final ValueChanged<int?>? onChanged;

  /// Whether the stars can be tapped.
  final bool enabled;

  /// Whether the stars are spread over the width they are given.
  final bool spread;

  /// The size of a star.
  final double size;

  /// The least a star's place measures on a side: a thumb's 48, but for a
  /// pointer's menu.
  final double place;

  @override
  Widget build(BuildContext context) {
    final color = ShelfStars.colorOf(Theme.of(context));
    final tap = enabled ? onChanged : null;
    final chosen = stars;
    return Semantics(
      container: true,
      label: AppStrings.shelfYourRating,
      hint: AppStrings.shelfRatingHint,
      child: FocusTraversalGroup(
        child: Row(
          mainAxisSize: spread ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: spread
              ? MainAxisAlignment.spaceBetween
              : MainAxisAlignment.start,
          children: [
            for (var n = FileVerdict.minRating; n <= FileVerdict.maxRating; n++)
              MergeSemantics(
                child: Semantics(
                  selected: n == chosen,
                  label: AppStrings.shelfStars(n),
                  child: IconButton(
                    key: Key('local-book-star-$n'),
                    iconSize: size,
                    color: color,
                    disabledColor: color.withValues(alpha: 0.38),
                    constraints: BoxConstraints(
                      minWidth: place,
                      minHeight: place,
                    ),
                    icon: Icon(
                      chosen != null && n <= chosen
                          ? Icons.star
                          : Icons.star_border,
                    ),
                    onPressed: tap == null
                        ? null
                        : () => tap(n == chosen ? null : n),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

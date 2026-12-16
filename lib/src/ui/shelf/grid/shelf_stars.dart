import 'package:flutter/material.dart';
import 'package:niman/src/ui/strings.dart';

/// A book's stars, five in a row: the ones it has are filled, the others
/// outlined (#1523).
final class ShelfStars extends StatelessWidget {
  /// [stars] of five on.
  const new({required this.stars, this.size = 12, super.key});

  /// How many stars are on, 1 to 5.
  final int stars;

  /// The size of one star.
  final double size;

  /// The colour of a star on [theme]: dark enough on the light themes and
  /// light enough on the dark ones to be seen on the page.
  static Color colorOf(ThemeData theme) => theme.brightness == Brightness.dark
      ? Colors.amber.shade400
      : Colors.orange.shade900;

  @override
  Widget build(BuildContext context) {
    final color = colorOf(Theme.of(context));
    return Semantics(
      label: AppStrings.shelfStars(stars),
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 1; i <= 5; i++)
              Icon(
                i <= stars ? Icons.star : Icons.star_border,
                size: size,
                color: color,
              ),
          ],
        ),
      ),
    );
  }
}

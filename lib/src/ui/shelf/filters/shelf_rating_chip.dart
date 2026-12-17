import 'package:flutter/material.dart';
import 'package:niman/src/ui/shelf/filters/shelf_controls.dart';
import 'package:niman/src/ui/shelf/filters/shelf_filter_labels.dart';
import 'package:niman/src/ui/shelf/filters/shelf_menu_chip.dart';
import 'package:niman/src/ui/strings.dart';

/// The rating filter: any, rated, not rated, or so many stars or more
/// (#1523).
final class ShelfRatingChip extends StatelessWidget {
  /// The chip over [controls]; its keys are `shelf-rating` and
  /// `shelf-rating-0` to `shelf-rating-6`.
  const new({required this.controls, super.key});

  /// What the chip shows and changes.
  final ShelfControls controls;

  @override
  Widget build(BuildContext context) {
    final stars = controls.filter.stars;
    void pick(int? value) =>
        controls.onFilter(controls.filter.copyWith(stars: () => value));
    return ShelfMenuChip<int?>(
      name: 'shelf-rating',
      label: stars == null ? AppStrings.shelfRating : ShelfLabels.stars(stars),
      title: AppStrings.shelfRating,
      current: stars,
      choices: [
        (null, AppStrings.shelfRatingAny),
        for (final value in ShelfLabels.ratings)
          (value, ShelfLabels.stars(value)),
      ],
      onPicked: pick,
      onClear: stars == null ? null : () => pick(null),
    );
  }
}

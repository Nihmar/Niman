import 'package:flutter/material.dart';
import 'package:niman/src/ui/shelf/filters/shelf_chip.dart';
import 'package:niman/src/ui/shelf/filters/shelf_controls.dart';
import 'package:niman/src/ui/shelf/filters/shelf_name_chip.dart';
import 'package:niman/src/ui/shelf/filters/shelf_origin_chip.dart';
import 'package:niman/src/ui/shelf/filters/shelf_rating_chip.dart';
import 'package:niman/src/ui/strings.dart';

/// The filters under the state and kind chips: rating, a review, highlights,
/// the catalog, the author and the series (#1523).
final class ShelfExtraChips extends StatelessWidget {
  /// The chips over [controls], with a divider between the groups where
  /// [dividers] is set. Keys: `shelf-reviewed`, `shelf-annotated`,
  /// `shelf-author`, `shelf-series`, and those of the rating and origin.
  const new({required this.controls, this.dividers = true, super.key});

  /// What the chips show and change.
  final ShelfControls controls;

  /// Whether the groups are told apart by a line.
  final bool dividers;

  @override
  Widget build(BuildContext context) {
    final filter = controls.filter;
    final line = dividers
        ? Container(
            width: 1,
            height: 24,
            margin: const EdgeInsets.symmetric(horizontal: 4),
            color: Theme.of(context).colorScheme.outlineVariant,
          )
        : null;
    return Wrap(
      spacing: 8,
      runSpacing: 4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        ShelfRatingChip(controls: controls),
        ShelfChip(
          key: const Key('shelf-reviewed'),
          label: AppStrings.shelfWithReview,
          selected: filter.reviewed,
          onTap: () =>
              controls.onFilter(filter.copyWith(reviewed: !filter.reviewed)),
        ),
        ShelfChip(
          key: const Key('shelf-annotated'),
          label: AppStrings.shelfWithHighlights,
          selected: filter.annotated,
          onTap: () =>
              controls.onFilter(filter.copyWith(annotated: !filter.annotated)),
        ),
        ?line,
        if (controls.showsOrigin) ShelfOriginChip(controls: controls),
        ShelfNameChip(
          name: 'shelf-author',
          title: AppStrings.shelfAuthor,
          anyLabel: AppStrings.shelfAuthorAny,
          value: filter.author,
          load: controls.authors,
          onPicked: (name) =>
              controls.onFilter(filter.copyWith(author: () => name)),
        ),
        ShelfNameChip(
          name: 'shelf-series',
          title: AppStrings.shelfSeries,
          anyLabel: AppStrings.shelfSeriesAny,
          value: filter.series,
          load: controls.series,
          onPicked: (name) =>
              controls.onFilter(filter.copyWith(series: () => name)),
        ),
      ],
    );
  }
}

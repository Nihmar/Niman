import 'package:flutter/material.dart';
import 'package:niman/src/shelf/grid/shelf_origin.dart';
import 'package:niman/src/ui/shelf/filters/shelf_controls.dart';
import 'package:niman/src/ui/shelf/filters/shelf_filter_labels.dart';
import 'package:niman/src/ui/shelf/filters/shelf_menu_chip.dart';
import 'package:niman/src/ui/strings.dart';

/// The origin filter: any, one of the catalogs, or only in the folder (#1523).
final class ShelfOriginChip extends StatelessWidget {
  /// The chip over [controls]; its keys are `shelf-origin` and
  /// `shelf-origin-0` and on.
  const new({required this.controls, super.key});

  /// What the chip shows and changes.
  final ShelfControls controls;

  @override
  Widget build(BuildContext context) {
    final origin = controls.filter.origin;
    void pick(ShelfOrigin? value) =>
        controls.onFilter(controls.filter.copyWith(origin: () => value));
    return ShelfMenuChip<ShelfOrigin?>(
      name: 'shelf-origin',
      label: origin == null
          ? AppStrings.shelfOrigin
          : ShelfLabels.origin(origin, controls.catalogs),
      title: AppStrings.shelfOrigin,
      current: origin,
      choices: [
        (null, AppStrings.shelfOriginAny),
        for (final catalog in controls.catalogs)
          (ShelfOrigin.catalog(catalog.id), catalog.name),
        (const ShelfOrigin.byHand(), AppStrings.shelfInFolderOnly),
      ],
      onPicked: pick,
      onClear: origin == null ? null : () => pick(null),
    );
  }
}

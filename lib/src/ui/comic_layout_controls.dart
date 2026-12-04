/// The five controls of how a comic is laid out, in the comic's look sheet
/// (#1420): the mode, the axis the pages turn along, the direction, the
/// spreads and the cover. The same five set one comic's choice and, over all
/// the comics, the look.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/comic/comic_layout.dart';
import 'package:niman/src/comic/comic_options.dart';
import 'package:niman/src/ui/app_switch_list_tile.dart';
import 'package:niman/src/ui/comic_labels.dart';
import 'package:niman/src/ui/comic_segments.dart';
import 'package:niman/src/ui/strings.dart';

/// The mode, the axis, the direction, the spreads and the cover of [layout].
///
/// A control that does not apply keeps its place, disabled: the axis, the
/// spreads and the cover do nothing in a stream, the direction nothing
/// when the pages turn up and down, the cover nothing when no two pages
/// share a view.
final class ComicLayoutControls extends StatelessWidget {
  /// The controls for [layout], each reporting its pick.
  const new({
    required this.layout,
    required this.onMode,
    required this.onAxis,
    required this.onDirection,
    required this.onSpreads,
    required this.onCoverAlone,
    super.key,
  });

  /// What is shown picked.
  final ComicLayout layout;

  /// The mode was picked.
  final ValueChanged<ComicMode> onMode;

  /// The axis was picked.
  final ValueChanged<ComicAxis> onAxis;

  /// The direction was picked.
  final ValueChanged<ComicDirection> onDirection;

  /// The spreads were picked.
  final ValueChanged<ComicSpreads> onSpreads;

  /// The cover was set alone or not.
  final ValueChanged<bool> onCoverAlone;

  @override
  Widget build(BuildContext context) {
    final pages = layout.mode == ComicMode.pages;
    final turnsSideways = pages && layout.axis == ComicAxis.horizontal;
    final paired = pages && layout.spreads != ComicSpreads.never;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ComicSegments<ComicMode>(
          key: const Key('comic-look-mode'),
          title: AppStrings.comicModeTitle,
          value: layout.mode,
          options: [
            for (final mode in ComicMode.values) (mode, comicModeLabel(mode)),
          ],
          onChanged: onMode,
        ),
        ComicSegments<ComicAxis>(
          key: const Key('comic-look-axis'),
          title: AppStrings.comicAxisTitle,
          value: layout.axis,
          options: [
            for (final axis in ComicAxis.values) (axis, comicAxisLabel(axis)),
          ],
          onChanged: pages ? onAxis : null,
        ),
        ComicSegments<ComicDirection>(
          key: const Key('comic-look-direction'),
          title: AppStrings.comicDirectionTitle,
          value: layout.direction,
          options: [
            for (final direction in ComicDirection.values)
              (direction, comicDirectionLabel(direction)),
          ],
          onChanged: turnsSideways ? onDirection : null,
        ),
        ComicSegments<ComicSpreads>(
          key: const Key('comic-look-spreads'),
          title: AppStrings.comicSpreadsTitle,
          value: layout.spreads,
          options: [
            for (final spreads in ComicSpreads.values)
              (spreads, comicSpreadsLabel(spreads)),
          ],
          onChanged: pages ? onSpreads : null,
        ),
        AppSwitchListTile(
          key: const Key('comic-look-cover'),
          title: Text(AppStrings.comicCoverAloneTitle),
          subtitle: Text(AppStrings.comicCoverAloneHint),
          value: layout.coverAlone,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16),
          onChanged: paired ? onCoverAlone : null,
        ),
      ],
    );
  }
}

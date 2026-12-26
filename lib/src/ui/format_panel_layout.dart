/// How the format panel's three sections share its room (#1413): one at a
/// time on pages that a finger turns, or side by side where all of them fit.
///
/// The panel and the toolbar row over it ask the same question of the same
/// width, so the row holds the tabs exactly when there are pages to turn.
library;

import 'package:flutter/widgets.dart';

/// What the panel shows of its sections.
enum FormatPanelLayout {
  /// One section at a time, the next one's edge in sight.
  pages,

  /// All three, each under its name: a tablet.
  columns;

  /// The least width the three columns need.
  static const double _columnsWidth = 720;

  /// The least height they need: the Insert section is four rows there.
  static const double _columnsHeight = 260;

  /// The layout of a panel [width] by [height] in [context].
  static FormatPanelLayout of(
    BuildContext context, {
    required double width,
    required double height,
  }) =>
      width >= _columnsWidth &&
          height >= _columnsHeight &&
          !formatPanelLargeText(context)
      ? columns
      : pages;
}

/// Whether the text of [context] is large enough that a tile has its label
/// beside the icon instead of under it.
bool formatPanelLargeText(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(10) > 13;

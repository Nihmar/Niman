/// The wide shell's rail, measured once: how wide it is and what its items
/// look like. The rail, the title bar's toggle and title, and where the
/// panels and the tabs start all read the width from here, so they stay
/// aligned in each of its states.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/ui/island.dart';
import 'package:niman/src/ui/pointer_density.dart';

/// The rail's size on this surface, with names under the icons or without.
@immutable
final class RailMetrics {
  /// The rail for a thumb ([touch]) or a pointer, [labelled] when the names
  /// are on screen.
  const new({
    required this.touch,
    required this.labelled,
    this.touchItem = touchItemHeight,
  });

  /// The rail of [theme]'s surface in a window [windowHeight] tall that
  /// shows [destinations] places (Settings among them).
  ///
  /// The window's height alone decides whether a pointer's rail has the room
  /// for the names: the answer must be the same wherever it is asked — the
  /// rail, the title bar, the panels — and the keyboard of a tablet, which
  /// the rail alone sees, is not among the inputs. A touch rail keeps its
  /// width either way; it decides the names on its own height ([touch]
  /// with the `labelled` it is given).
  factory of(
    ThemeData theme, {
    required double windowHeight,
    required int destinations,
  }) {
    final touch = thumbDense(theme);
    return RailMetrics(
      touch: touch,
      labelled: touch || windowHeight >= labelledHeight(destinations),
    );
  }

  /// The height of the window a pointer's rail needs to show the names: the
  /// title bar, the rail's margins and one labelled item for each place, the
  /// library, **New** and the trash.
  static double labelledHeight(int destinations) =>
      _titleBar + 2 * _verticalMargin + (destinations + 3) * (itemHeight + gap);

  /// The title bar's height, which the rail's window loses.
  static const double _titleBar = 38;

  /// The space above the first item and under the last.
  static const double _verticalMargin = 6;

  /// A pointer's labelled item: its width, its height and its corners.
  static const double itemWidth = 76;

  /// The least height of a pointer's labelled item.
  static const double itemHeight = 48;

  /// The corners of a pointer's item.
  static const double itemRadius = 8;

  /// A pointer's item without its name: a square.
  static const double compactSide = 38;

  /// The space between two items of a pointer's rail.
  static const double gap = 4;

  /// The space between the window's edge and the items: the same the islands
  /// keep from the edge beside it (#749).
  static const double margin = 4;

  /// A thumb's rail: a navigation rail's width, the names' room. It stays
  /// when the names go, so the panes beside it never move under a keyboard.
  static const double touchWidth = 88;

  /// The height of a thumb's item with its name, where there is room.
  static const double touchItemHeight = 56;

  /// The least height it can have: the icon and the name, and still a target
  /// for a thumb.
  static const double touchItemLeast = 51;

  /// Whether the rail is a thumb's.
  final bool touch;

  /// Whether the names are on screen.
  final bool labelled;

  /// The height of a thumb's item with its name on this rail.
  final double touchItem;

  /// The rail's width: the note column's first tax on the window.
  double get width {
    if (touch) return touchWidth;
    return margin + (labelled ? itemWidth : compactSide);
  }

  /// Where the panels start, from the window's left edge: past the rail and
  /// the islands' gap. The title bar's name starts here, so it stands over
  /// the panel's edge (#708).
  double get panelStart => width + Island.gap;

  /// The centre of the items' glyphs, from the window's left edge: the title
  /// bar's sidebar toggle is centred on it (#708).
  double get glyphCentre =>
      touch ? touchWidth / 2 : margin + (width - margin) / 2;
}

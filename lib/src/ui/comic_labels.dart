/// How the comic's choices read on screen (#1420): each value of the mode,
/// the axis, the direction and the spreads, in words.
library;

import 'package:niman/src/comic/comic_look.dart';
import 'package:niman/src/comic/comic_options.dart';
import 'package:niman/src/ui/strings.dart';

/// [mode] in words.
String comicModeLabel(ComicMode mode) => switch (mode) {
  ComicMode.pages => AppStrings.comicModePages,
  ComicMode.stream => AppStrings.comicModeStream,
};

/// [axis] in words.
String comicAxisLabel(ComicAxis axis) => switch (axis) {
  ComicAxis.horizontal => AppStrings.comicAxisHorizontal,
  ComicAxis.vertical => AppStrings.comicAxisVertical,
};

/// [direction] in words.
String comicDirectionLabel(ComicDirection direction) => switch (direction) {
  ComicDirection.leftToRight => AppStrings.comicDirectionLtr,
  ComicDirection.rightToLeft => AppStrings.comicDirectionRtl,
};

/// [spreads] in words.
String comicSpreadsLabel(ComicSpreads spreads) => switch (spreads) {
  ComicSpreads.never => AppStrings.comicSpreadsNever,
  ComicSpreads.wide => AppStrings.comicSpreadsWide,
  ComicSpreads.always => AppStrings.comicSpreadsAlways,
};

/// What the comics' [look] reads as on its Settings row: how the pages are
/// read, and the way they are read in.
String comicLookSummary(ComicLook look) => look.mode == ComicMode.stream
    ? comicModeLabel(look.mode)
    : '${comicModeLabel(look.mode)} · ${comicDirectionLabel(look.direction)}';

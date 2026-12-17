/// The comic whose look sheet is open (#1420): what the sheet needs to show
/// the choices made for it and to keep a new one.
library;

import 'package:flutter/painting.dart';
import 'package:niman/src/comic/comic_choice.dart';
import 'package:niman/src/comic/comic_hints.dart';
import 'package:niman/src/comic/comic_recognised.dart';

/// Opens the sheet that sets how the comics look, for the comic [target]; a
/// pointer's menu grows from [anchor], the control that opened it.
typedef ComicLookRequest = void Function(Rect? anchor, ComicLookTarget target);

/// A comic open in a pane, as its look sheet sees it.
final class ComicLookTarget {
  /// The comic called [name], for which [choice] was chosen and which says
  /// [hints] of itself ([recognised] is why); [onChoice] keeps a new choice
  /// and lays the comic out by it at once, [onAdjust] only lays it out while
  /// a slider moves.
  const new({
    required this.name,
    required this.choice,
    required this.hints,
    required this.recognised,
    required this.onChoice,
    required this.onAdjust,
  });

  /// The comic's file name.
  final String name;

  /// What the reader chose for it when the sheet opened.
  final ComicChoice choice;

  /// What it says of itself: its direction and its mode.
  final ComicHints hints;

  /// What it is recognised as, which the sheet names.
  final Set<ComicRecognised> recognised;

  /// Keeps [choice] for the comic.
  final Future<void> Function(ComicChoice choice) onChoice;

  /// Lays the comic out by [choice], which is kept once it rests.
  final void Function(ComicChoice choice) onAdjust;
}

/// Where the choice made for one comic is kept and found again (#1420): the
/// seam the comic's pane reads through, so a comic of a library
/// (`ReadingPositions`, synced with it) and a comic opened from outside any
/// library (`OutsideBooks`, on the device) are served by one thing.
library;

import 'package:niman/src/comic/comic_choice.dart';

/// A keyed store of per-comic choices.
abstract interface class ComicChoiceStore {
  /// What was chosen for the comic under [key]; an empty choice when
  /// nothing was.
  Future<ComicChoice> comicChoice(String key);

  /// Keeps [choice] for the comic under [key]; an empty one takes the
  /// entry's choice away.
  Future<void> setComicChoice(String key, ComicChoice choice);
}

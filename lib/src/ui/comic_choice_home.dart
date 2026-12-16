/// Where the choice made for one comic is kept (#1420): in its library's
/// reading positions, or, for a comic opened from outside any library, with
/// the place it keeps on the device.
library;

import 'package:niman/src/comic/comic_choice.dart';
import 'package:niman/src/comic/comic_choice_store.dart';
import 'package:niman/src/reading/outside_place.dart';
import 'package:niman/src/reading/reading_positions.dart';

/// A comic's entry in a store of choices.
final class ComicChoiceHome {
  /// The entry under [key] of [store].
  const new(this.store, this.key);

  /// The home of the comic at [path]: its entry among the library's
  /// [positions], or, for a comic [outside] any library, the place it was
  /// opened from. Null where nothing keeps a choice.
  static ComicChoiceHome? of({
    String? path,
    ReadingPositions? positions,
    OutsidePlace? outside,
  }) {
    if (outside != null) {
      final Object store = outside.store;
      return store is ComicChoiceStore
          ? ComicChoiceHome(store, outside.key)
          : null;
    }
    final key = path == null ? null : positions?.keyOf(path);
    return positions == null || key == null
        ? null
        : ComicChoiceHome(positions, key);
  }

  /// The store the choice is kept in.
  final ComicChoiceStore store;

  /// The comic's key in [store].
  final String key;

  /// What was chosen for the comic; nothing when it cannot be read.
  Future<ComicChoice> read() => store.comicChoice(key);

  /// Keeps [choice] for the comic.
  Future<void> keep(ComicChoice choice) => store.setComicChoice(key, choice);
}

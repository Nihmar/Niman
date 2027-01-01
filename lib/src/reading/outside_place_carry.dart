/// Carrying a place kept on the device into a library's reading positions
/// (#281, #1526).
library;

import 'package:niman/src/comic/comic_choice_store.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/epub/epub_book_looks.dart';
import 'package:niman/src/reading/outside_place.dart';
import 'package:niman/src/reading/reading_positions.dart';

const AppLogger _log = AppLogger(name: 'outside-book');

/// Writes where the book under [place] was left on this device, and what was
/// chosen for it if it is a comic, as the place and the choice of the file at
/// [path], library-relative, in [positions]: the book has just come into the
/// library, and opens there where it was being read.
///
/// With [keepTheLibrarys], a library that already has a place for the file —
/// another device read it — keeps it, and its choice with it. What cannot be
/// carried costs the place or the choice, not the book: nothing is thrown.
Future<void> carryPlaceToLibrary({
  required OutsidePlace place,
  required ReadingPositions positions,
  required String path,
  bool keepTheLibrarys = false,
}) async {
  try {
    if (keepTheLibrarys && await positions.read(path) != null) return;
    final location = await place.store.read(place.key);
    if (location != null) await positions.write(path, location);
    // A book's own look, which the library has none of yet.
    const looks = EpubBookLooks.device();
    final key = EpubBookLooks.keyOf(positions.root, path);
    final look = await looks.read(place.key);
    if (!look.isEmpty && (await looks.read(key)).isEmpty) {
      await looks.write(key, look);
    }
    // Only a comic has a choice to carry.
    final Object store = place.store;
    if (store is! ComicChoiceStore) return;
    final choice = await store.comicChoice(place.key);
    if (choice.isEmpty) return;
    if (keepTheLibrarys && !(await positions.comicChoice(path)).isEmpty) return;
    await positions.setComicChoice(path, choice);
  } on Object catch (error) {
    _log.warning('the place of $path was not carried: $error');
  }
}

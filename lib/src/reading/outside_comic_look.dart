/// The look of the comics opened from outside any library (#1420), kept on
/// the device in `OutsideBooks`, and put on screen while one is read.
///
/// As `OutsideEpubLook` does for the books: a library publishes its own look
/// into `ComicLooks` when it opens, and a comic outside any library has none,
/// so its screen puts the device's over it while the comic is on screen
/// (`show`) and takes it away when it goes (`hide`).
///
/// The first time, with no look kept yet, the look is the one that showed
/// when the screen opened (the open library's, or the default): it is kept
/// from the first change on.
library;

import 'dart:async';

import 'package:niman/src/comic/comic_look.dart';
import 'package:niman/src/comic/comic_look_source.dart';
import 'package:niman/src/comic/comic_look_theme.dart';
import 'package:niman/src/comic/comic_looks.dart';
import 'package:niman/src/core/custom_theme.dart';
import 'package:niman/src/core/settings/library_config.dart'
    show defaultNoteColumnWidth;
import 'package:niman/src/library/app_preferences.dart';
import 'package:niman/src/reading/device_look.dart';
import 'package:niman/src/reading/outside_books.dart';

/// The comics' look on this device, for the comics outside any library.
final class OutsideComicLook implements ComicLookSource, DeviceLook {
  /// The look kept in [books]; its custom themes are [themes]'s, the
  /// installation's.
  new(this.books, this.themes);

  /// What the device keeps.
  final OutsideBooks books;

  /// Where the custom themes are.
  final AppPreferences themes;

  bool _shown = false;

  /// The last change, which the next one waits for.
  Future<void> _last = Future<void>.value();

  /// Whether the device's look is on screen.
  bool get shown => _shown;

  /// Puts the device's look over the library's. Does nothing while it is on
  /// screen already.
  @override
  Future<void> show() async {
    if (_shown) return;
    _shown = true;
    await _serial(() async {
      // Gone before it was read: nothing to put on screen.
      if (_shown) await _publish(await look);
    });
  }

  /// Takes the device's look away: the library's shows again. Does nothing
  /// when it is not on screen.
  @override
  void hide() {
    if (!_shown) return;
    _shown = false;
    ComicLooks.clearOverride();
  }

  @override
  Future<ComicLook> get look async =>
      await books.storedComicLook() ?? ComicLooks.look;

  /// Keeps [look] on the device and, while it is on screen, shows it.
  @override
  Future<void> setLook(ComicLook look) => _serial(() async {
    await books.writeComicLook(look);
    if (shown) await _publish(look);
  });

  /// A fresh library's column: there is no library to have another.
  @override
  Future<double?> get automaticWidth async => defaultNoteColumnWidth;

  @override
  Future<List<CustomTheme>> customThemes() => themes.customThemes();

  Future<void> _publish(ComicLook look) async {
    final theme = await resolveComicTheme(look, themes.customTheme);
    // Gone while the theme was looked for: it is not shown any more.
    if (shown) ComicLooks.override(look, theme: theme);
  }

  /// Runs [job] after every earlier one: a change reads the look and writes
  /// it, and two at once would lose one.
  Future<void> _serial(Future<void> Function() job) {
    final run = _last.then((_) => job());
    _last = run.then((_) {}, onError: (Object _) {});
    return run;
  }
}

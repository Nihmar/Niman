/// The look of the books opened from outside any library (#280), kept on the
/// device in `OutsideBooks`, and put on screen while one is read.
///
/// A library publishes its own look into `EpubLooks` when it opens, and the
/// book's pane reads it there. A book outside any library has none, so its
/// screen puts the device's over it while the book is on screen (`show`) and
/// takes it away when it goes (`hide`): what a library publishes meanwhile
/// shows when it does.
///
/// The first time, with no look kept yet, the look is the one that showed
/// when the screen opened (the open library's, or the default): it is kept
/// from the first change on.
library;

import 'dart:async';

import 'package:niman/src/core/custom_theme.dart';
import 'package:niman/src/core/settings/library_config.dart';
import 'package:niman/src/epub/epub_look.dart';
import 'package:niman/src/epub/epub_look_source.dart';
import 'package:niman/src/epub/epub_look_theme.dart';
import 'package:niman/src/epub/epub_looks.dart';
import 'package:niman/src/epub/epub_progress.dart';
import 'package:niman/src/library/app_preferences.dart';
import 'package:niman/src/reading/device_look.dart';
import 'package:niman/src/reading/outside_books.dart';

/// The books' look on this device, for the books outside any library.
final class OutsideEpubLook implements EpubLookSource, DeviceLook {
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
    EpubLooks.clearOverride();
  }

  @override
  Future<EpubLook> get look async => await books.storedLook() ?? EpubLooks.look;

  /// Keeps [look] on the device and, while it is on screen, shows it.
  @override
  Future<void> setLook(EpubLook look) => _serial(() async {
    await books.writeLook(look);
    if (shown) await _publish(look);
  });

  /// None: a book outside any library fills its window.
  @override
  Future<double?> get notesColumnWidth async => null;

  @override
  Future<List<CustomTheme>> customThemes() => themes.customThemes();

  /// Keeps [scale] as the books' text size, the rest of the look as it was:
  /// what a pinch or a zoom key reached, for `EpubPane.onTextScale`.
  Future<void> keepTextScale(double scale) => _change(
    (look) => look.copyWith(textScale: normalizeBookTextScale(scale)),
  );

  /// Keeps [view] as what the progress line shows, the rest of the look as
  /// it was: for `EpubPane.onProgressView`.
  Future<void> keepProgressView(EpubProgressView view) =>
      _change((look) => look.copyWith(progress: view));

  Future<void> _change(EpubLook Function(EpubLook look) change) =>
      _serial(() async {
        final look = change(await this.look);
        await books.writeLook(look);
        if (shown) await _publish(look);
      });

  Future<void> _publish(EpubLook look) async {
    final theme = await resolveEpubTheme(look, themes.customTheme);
    // Gone while the theme was looked for: it is not shown any more.
    if (shown) EpubLooks.override(look, theme: theme);
  }

  /// Runs [job] after every earlier one: a change reads the look and writes
  /// it, and two at once would lose one.
  Future<void> _serial(Future<void> Function() job) {
    final run = _last.then((_) => job());
    _last = run.then((_) {}, onError: (Object _) {});
    return run;
  }
}

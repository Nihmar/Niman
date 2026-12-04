/// The look the open library's comics wear (#1420), where the comic's pane
/// reads it.
///
/// A small global for the reason `epub_looks.dart` is one: the value is the
/// library's, published when it opens and put back when it closes, and read
/// far below anything that could carry it.
library;

import 'package:flutter/foundation.dart';
import 'package:niman/src/comic/comic_look.dart';
import 'package:niman/src/core/app_theme.dart';

/// The comics' look, and the theme it names.
///
/// Two layers: the library's, published with [apply] and [reset], and an
/// override a screen of comics outside any library puts over it with
/// [override] and takes away with [clearOverride]. The override wins while it
/// is set; what the library publishes meanwhile is kept under it and shows
/// when it goes.
final class ComicLooks {
  const new _();

  /// Bumped whenever the look that shows changes; an open comic listens to
  /// it, so a pick in the sheet or in Settings reaches it at once.
  static final ValueNotifier<int> revision = ValueNotifier<int>(0);

  static ComicLook _base = const ComicLook();
  static AppTheme? _baseTheme;
  static ComicLook? _over;
  static AppTheme? _overTheme;

  /// How the comics look.
  static ComicLook get look => _over ?? _base;

  /// The theme [look] names, or null for the app's: when it names none,
  /// and when it names a custom theme this device no longer holds.
  static AppTheme? get theme => _over == null ? _baseTheme : _overTheme;

  /// Publishes [look], and [theme], the theme it names, as the library's.
  static void apply(ComicLook look, {AppTheme? theme}) {
    if (_base == look && _baseTheme == theme) return;
    _base = look;
    _baseTheme = theme;
    if (_over == null) revision.value++;
  }

  /// Shows [look] on the comics before it is kept, with the theme that
  /// shows now. It changes the layer that is on screen, the override when
  /// one is set.
  static void preview(ComicLook look) {
    if (_over == null) {
      apply(look, theme: _baseTheme);
    } else {
      override(look, theme: _overTheme);
    }
  }

  /// Puts [look], and [theme], over the library's look until
  /// [clearOverride].
  static void override(ComicLook look, {AppTheme? theme}) {
    if (_over == look && _overTheme == theme) return;
    _over = look;
    _overTheme = theme;
    revision.value++;
  }

  /// Takes the override away: the library's look shows again, the one it
  /// published last. Does nothing when none is set.
  static void clearOverride() {
    if (_over == null) return;
    final changed = _over != _base || _overTheme != _baseTheme;
    _over = null;
    _overTheme = null;
    if (changed) revision.value++;
  }

  /// Puts back a fresh library's look: no library is open. An override is a
  /// screen's own and stays.
  static void reset() {
    if (_base == const ComicLook() && _baseTheme == null) return;
    _base = const ComicLook();
    _baseTheme = null;
    if (_over == null) revision.value++;
  }
}

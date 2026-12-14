/// What a book's controls and the screen do together, as the reader moves
/// through them: the controls shown or hidden, and the pane in its place, over
/// the shell, or over the whole screen.
///
/// Two switches, each with one job. The *controls* are the shell's app bar
/// over the book and the book's row; the *screen* is what the shell holds in
/// `ValueNotifier<BookScreen?>`: the pane in its place (null), covering the
/// shell with the system's bars still there, or covering those too. Four
/// states come of them:
///
/// - **pane**: in place, the controls shown;
/// - **reading**: a tap on the text takes the pane over the shell, the
///   controls hidden; a tap on the text or the hairline gives it back;
/// - **full screen**: the button takes the screen whole, the controls
///   hidden; Back and Esc give it back, the controls shown;
/// - **controls over the text**: a tap on the text or the hairline in full
///   screen shows the row over the book's bottom, where the next tap on the
///   text, or a drag of the page, hides it again.
///
/// A pointer reaches the last one without a tap: the row shows while it is
/// over the screen's bottom band, and hides when it leaves — but not in the
/// middle of a scrub of the progress track (#1437): a drag that drifts off the
/// row goes on, and the row hides when the button is let go, if the pointer is
/// outside it. With no shell to hold the screen, a tap only shows and hides
/// the row, in its place.
library;

import 'package:flutter/foundation.dart';
import 'package:niman/src/ui/full_screen.dart';

/// The controls and the screen of one book's pane, [owner].
final class EpubControls extends ChangeNotifier {
  /// The controls of the pane [owner]; the screen is followed from [follow].
  new(this.owner);

  /// The pane the screen is asked for: its state.
  final Object owner;

  ValueNotifier<BookScreen?>? _screen;
  bool _shown = true;
  bool _scrubbing = false;
  bool _disposed = false;

  // Where the pointer went while a scrub held the row: heard, not acted on.
  bool? _overDuringScrub;

  /// Follows the shell's word on the screen: [screen], or null where there
  /// is no shell to hold it.
  void follow(ValueNotifier<BookScreen?>? screen) {
    if (identical(screen, _screen)) return;
    _screen?.removeListener(_onScreen);
    _screen = screen?..addListener(_onScreen);
    _shown = true;
  }

  /// Whether the pane can take the screen: the shell holds it.
  bool get canTakeScreen => _screen != null;

  /// Whether the pane holds the screen, over the shell.
  bool get holdsScreen =>
      _screen?.value?.owner == owner && !_screen!.value!.inPlace;

  bool get _holdsAny => _screen?.value?.owner == owner;

  /// Told when Back took the screen from a book being edited: the editing
  /// is over.
  VoidCallback? onEditingEnded;

  bool _editing = false;

  /// Whether the book is being edited (#1535).
  bool get editing => _editing;

  /// The book is being edited: over the shell where [cover] is true — a
  /// phone's editor has the whole screen — else in place, holding the screen
  /// so that Back steps out of the editing first.
  void beginEditing({required bool cover}) {
    _editing = true;
    _shown = !cover;
    _screen?.value = BookScreen(owner, immersive: false, inPlace: !cover);
    notifyListeners();
  }

  /// The editing is over: the screen goes back, the controls shown.
  void endEditing() {
    if (!_editing) return;
    _editing = false;
    _shown = true;
    if (_holdsAny) _screen!.value = null;
    notifyListeners();
  }

  /// Whether it holds it with the system's bars gone.
  bool get immersive => holdsScreen && _screen!.value!.immersive;

  /// Whether the controls are shown.
  bool get shown => _shown;

  /// Whether the row floats over the book's bottom, rather than taking a
  /// row of its own: in full screen, where the text keeps its place.
  bool get floating => immersive;

  void _onScreen() {
    // The screen came back to the shell — Back, Esc, another book taking
    // it: the pane is whole again, with its controls.
    if (!holdsScreen) _shown = true;
    if (_editing && !_holdsAny) {
      _editing = false;
      onEditingEnded?.call();
    }
    notifyListeners();
  }

  /// A tap on the text, or on the hairline: the pane takes the shell, or
  /// gives it back, or shows and hides the row over the text.
  void tap() {
    final screen = _screen;
    if (screen == null) {
      _shown = !_shown;
      notifyListeners();
    } else if (!holdsScreen) {
      _shown = false;
      screen.value = BookScreen(owner, immersive: false);
    } else if (!immersive) {
      _shown = true;
      screen.value = null;
    } else {
      _shown = !_shown;
      notifyListeners();
    }
  }

  /// The full-screen button: takes the whole screen, or gives it back.
  void toggleFullScreen() {
    final screen = _screen;
    if (screen == null) return;
    if (immersive) {
      leave();
    } else {
      _shown = false;
      screen.value = BookScreen(owner, immersive: true);
    }
  }

  /// Gives the screen back, the controls shown: Esc, and the button in full
  /// screen.
  void leave() {
    if (!holdsScreen) return;
    _shown = true;
    _screen!.value = null;
  }

  /// The reader dragged the page: the row over the text gives way to it.
  void scrolled() {
    if (!floating || !_shown) return;
    _shown = false;
    notifyListeners();
  }

  /// A pointer came over the bottom band, or left the row.
  void pointer({required bool over}) {
    if (_scrubbing) {
      _overDuringScrub = over;
      return;
    }
    if (!floating || over == _shown) return;
    _shown = over;
    notifyListeners();
  }

  /// A scrub of the progress track began or ended. The row stays through it
  /// whatever the pointer does; when it ends, the pointer's last word counts.
  void scrub({required bool active}) {
    if (_scrubbing == active || _disposed) return;
    _scrubbing = active;
    final over = _overDuringScrub;
    _overDuringScrub = null;
    if (!active && over != null) pointer(over: over);
  }

  /// Gives the screen back as the pane goes, unless it was given already.
  void release() {
    final screen = _screen;
    if (screen != null && holdsScreen) screen.value = null;
  }

  @override
  void dispose() {
    _disposed = true;
    _screen?.removeListener(_onScreen);
    super.dispose();
  }
}

/// Follows the books' look and the pane's controls for one book: what they
/// move of the text, the line being read is kept still through
/// ([EpubLineKeeper]).
library;

import 'package:flutter/widgets.dart';
import 'package:niman/src/epub/epub_hyphens.dart';
import 'package:niman/src/epub/epub_look.dart';
import 'package:niman/src/ui/epub_controls.dart';
import 'package:niman/src/ui/epub_line_keeper.dart';
import 'package:niman/src/ui/epub_own_look.dart';
import 'package:niman/src/ui/epub_status_line.dart';

/// The follower of one book's pane.
final class EpubLookFollower {
  /// Follows [controls] and the look, the line kept by [keeper].
  new({required this.controls, required this.keeper, required this.own});

  /// The pane's controls and screen.
  final EpubControls controls;

  /// What keeps the line being read still.
  final EpubLineKeeper keeper;

  /// The look the book is drawn in.
  final EpubOwnLook own;

  /// Whether the pane is over the whole window, as last followed.
  bool get held => _held;
  bool _held = false;

  /// Whether the clock's line is over the book (#1414): it takes room at
  /// the book's top, so coming or going it moves the text.
  bool _status = false;

  /// The look the text is set in, as last followed.
  late EpubLook _set = own.look;

  /// Starts to follow the look.
  void attach() {
    _status = _withStatus;
    _set = own.look;
    keeper.attach();
    own.addListener(_onLook);
    EpubHyphens.instance.addListener(keeper.relaid);
  }

  /// Stops following it.
  void detach() {
    keeper.detach();
    own.removeListener(_onLook);
    EpubHyphens.instance.removeListener(keeper.relaid);
  }

  /// The controls changed: whether the pane goes over the window or comes
  /// back from it, [held] saying which.
  bool followControls() {
    final held = controls.holdsScreen;
    final moves = held != _held;
    final status = _withStatus;
    if (moves || status != _status) {
      _held = held;
      _status = status;
      keeper.moved(held: held);
    }
    return moves;
  }

  /// The clock and the battery over the book, where full screen shows them.
  Widget? get statusLine {
    final look = own.look;
    return _withStatus
        ? EpubStatusLine(clock: look.showClock, battery: look.showBattery)
        : null;
  }

  /// Whether full screen shows the clock's line, as the look asks.
  bool get _withStatus {
    final look = own.look;
    return controls.immersive && (look.showClock || look.showBattery);
  }

  /// The look changed: a clock switched on or off in full screen moves the
  /// book, another size sets its text anew, and the line read stays where it
  /// is. What is laid around the text is no part of it.
  void _onLook() {
    final look = own.look;
    final around = _set.copyWith(
      progress: look.progress,
      showClock: look.showClock,
      showBattery: look.showBattery,
    );
    if (look != around) keeper.relaid();
    _set = look;
    final status = _withStatus;
    if (status == _status) return;
    _status = status;
    keeper.moved(held: _held);
  }
}

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:niman/src/markdown/render/slash_menu.dart';
import 'package:niman/src/markdown/render/wikilink_suggest.dart';

/// The two panels that open at the caret while something is typed: the
/// wikilink suggester (#475) and the `/` menu (#1465). The editor tells them
/// together what happened; a `/` line holds no link, so one is up at most.
final class CaretPanels {
  /// The panels [links] and [slash].
  new(this.links, this.slash);

  /// The wikilink suggester.
  final WikilinkSuggestController links;

  /// The `/` menu.
  final SlashMenuController slash;

  /// A line break already taken as a panel's `Enter`: the desktop embedders
  /// send the break as text *after* the key, so the copy that follows is
  /// swallowed instead of inserting a newline behind what was completed.
  bool _swallowBreak = false;

  /// The caret moved, or — [typed] — the text changed under it.
  void refresh({bool typed = false}) {
    links.refresh(typed: typed);
    slash.refresh(typed: typed);
  }

  /// Closes whichever is up.
  void close() {
    links.close();
    slash.close();
  }

  /// Drops them from a `didUpdateWidget`, inside the build.
  void dropInUpdate() {
    links.dropInUpdate();
    slash.dropInUpdate();
  }

  /// Whether the line break that just arrived is the one a panel's `Enter`
  /// sent after the key, and so is to be swallowed; asking takes it.
  bool takeSwallowedBreak() {
    final swallow = _swallowBreak;
    _swallowBreak = false;
    return swallow;
  }

  /// Hands [key] to the panel that is up; null when neither takes it. A
  /// chord is [modified].
  KeyEventResult? handleKey(LogicalKeyboardKey key, {required bool modified}) {
    final taken =
        links.handleKey(key, modified: modified) ??
        slash.handleKey(key, modified: modified);
    if (taken != null &&
        (key == LogicalKeyboardKey.enter ||
            key == LogicalKeyboardKey.numpadEnter)) {
      _swallowBreak = true;
      // Forgotten after the frame the key was handled in, so a later `Enter`
      // is never eaten.
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _swallowBreak = false,
      );
    }
    return taken;
  }
}

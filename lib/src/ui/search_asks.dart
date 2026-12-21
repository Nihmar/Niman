import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:niman/src/ui/search_request.dart';

/// What the rest of the app asks of the Search screen (#535, #712): a query
/// typed into its box, the field's focus, a step through the hits. The screen
/// owns the hits and the field, so it acts on each ask.
final class SearchAsks {
  /// Hears [requests] and [commands], answering in [query] and [focus] and
  /// through [step]; [alive] says the screen is still mounted.
  new({
    required this.requests,
    required this.commands,
    required this.query,
    required this.focus,
    required this.step,
    required this.alive,
  });

  /// What another part of the app asks Search to show.
  final ValueListenable<SearchRequest?>? requests;

  /// What the shell asks the screen to do besides showing.
  final SearchCommands? commands;

  /// The query box's text.
  final TextEditingController query;

  /// The query box's focus.
  final FocusNode focus;

  /// Steps through the hits: 1 is the next, -1 the previous.
  final void Function(int direction) step;

  /// Whether the screen is still mounted.
  final bool Function() alive;

  /// Starts to listen, first answering the asks made before the screen
  /// mounted.
  void start() {
    // A request made before the first visit mounted this screen: typed in
    // before the box listens, and searched once the source is ready.
    _requested();
    requests?.addListener(_requested);
    commands?.addListener(_commanded);
    // Asked before this screen mounted (Ctrl+Shift+F as the sidebar built
    // it): take the focus once there is a frame to give it in. The ask is
    // taken, so a later remount does not answer it again (#768); a step
    // asked of no screen has no hits to step and is dropped.
    if (commands case final commands?) {
      commands.takeStep();
      if (commands.takeFocus()) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (alive()) focus.requestFocus();
        });
      }
    }
  }

  /// Stops listening.
  void dispose() {
    requests?.removeListener(_requested);
    commands?.removeListener(_commanded);
  }

  /// Types a requested query into the box; a tag is the Tags screen's.
  void _requested() {
    if (requests?.value case final request? when request.tag == null) {
      request.typeInto(query, focus, alive: alive);
    }
  }

  /// The shell's `F4`/`Shift+F4` and `Ctrl+Shift+F` land here.
  void _commanded() {
    final commands = this.commands;
    if (commands == null) return;
    if (commands.takeFocus()) focus.requestFocus();
    final direction = commands.takeStep();
    if (direction != 0) step(direction);
  }
}

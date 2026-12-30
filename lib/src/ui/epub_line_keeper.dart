/// Keeps the line being read where it is on screen while the book's pane
/// moves: into the root overlay and out of it (#621), where the app bar goes
/// and comes, and as the system's bars come and go after it.
///
/// The pane moves with its state, its scroll offset included, so a viewport
/// whose top is higher now shows the text higher. The offset is moved by the
/// viewport's own move, after the frame that laid it out — and where the
/// width changed too the text is wrapped again and no offset is the same
/// line, so the line at the top is shown again instead.
///
/// The same holds when the text is set anew where it stands, at another size
/// or spacing ([EpubLineKeeper.relaid]).
library;

import 'package:flutter/widgets.dart';
import 'package:niman/src/markdown/render/markdown_read_view.dart';
import 'package:niman/src/markdown/render/scroll_anchor.dart';

/// The line keeper of one book's view.
final class EpubLineKeeper with WidgetsBindingObserver {
  /// Keeps the view [view] gives, scrolled by [scroll].
  new({required this.view, required this.scroll});

  /// The book's read view, once drawn.
  final MarkdownReadViewState? Function() view;

  /// The view's scroll.
  final ScrollController scroll;

  ({double top, double width, ScrollAnchor? anchor})? _noted;

  /// The line held through the last re-layout, and the view's places then.
  ({ScrollAnchor anchor, int places})? _laid;
  bool _watching = false;
  bool _held = false;

  /// Starts to hear the platform's own moves of the view.
  void attach() => WidgetsBinding.instance.addObserver(this);

  /// Stops hearing them.
  void detach() => WidgetsBinding.instance.removeObserver(this);

  /// The pane is about to move into the overlay, or out of it, when [held].
  /// Called before the frame that moves it.
  ///
  /// The system's bars follow a frame or more later, so the keeper goes on
  /// hearing the platform while the pane is out, and once after it is back.
  void moved({required bool held}) {
    _held = held;
    _watching = true;
    keep();
  }

  @override
  void didChangeMetrics() {
    if (!_watching) return;
    if (!_held) _watching = false;
    keep();
  }

  /// The text is about to be set anew, at another size or spacing: the line
  /// at the top is shown again after the frame that sets it.
  ///
  /// The line is held until the page goes elsewhere, not read off each frame:
  /// a slider dragged sets the text twenty times, and the line read back from
  /// each would drift by what each rounds.
  void relaid() {
    final state = view();
    if (state == null || !scroll.hasClients) return;
    final laid = _laid;
    final anchor = laid != null && laid.places == state.places
        ? laid.anchor
        : state.topAnchor;
    if (anchor == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final state = view();
      if (state == null || !state.mounted || !scroll.hasClients) return;
      state.showAnchor(anchor);
      _laid = (anchor: anchor, places: state.places);
    });
  }

  /// Notes where the view is, and puts it back after the frame: the next one
  /// moves it, or changes its width.
  void keep() {
    _noted = _measure();
    WidgetsBinding.instance.addPostFrameCallback((_) => _restore());
  }

  ({double top, double width, ScrollAnchor? anchor})? _measure() {
    final state = view();
    if (state == null || !state.mounted) return null;
    final box = state.context.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return null;
    return (
      top: box.localToGlobal(Offset.zero).dy,
      width: box.size.width,
      anchor: state.topAnchor,
    );
  }

  void _restore() {
    final noted = _noted;
    _noted = null;
    final state = view();
    if (noted == null || state == null || !scroll.hasClients) return;
    final now = _measure();
    if (now == null) return;
    if ((now.width - noted.width).abs() > 0.5) {
      final anchor = noted.anchor;
      if (anchor != null) state.showAnchor(anchor);
      return;
    }
    final by = now.top - noted.top;
    // A page starts where it starts, wherever on the screen that is.
    if (by.abs() < 0.5 || state.turns) return;
    final position = scroll.position;
    position.jumpTo(
      (position.pixels + by).clamp(
        position.minScrollExtent,
        position.maxScrollExtent,
      ),
    );
  }
}

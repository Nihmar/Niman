/// Where the keyboard is on a whiteboard (#1610): the surface, the text being
/// written, or the bars, in the order Tab goes through them.
library;

import 'package:flutter/widgets.dart';

/// The focus nodes of one pane.
final class WhiteboardFocus {
  /// Around everything, for the keys that work from the bars too.
  final FocusNode pane = FocusNode(
    debugLabel: 'whiteboard',
    canRequestFocus: false,
    skipTraversal: true,
  );

  /// The surface, whose keys go from card to card.
  final FocusNode surface = FocusNode(debugLabel: 'whiteboard surface');

  /// Around the text being written.
  final FocusNode editor = FocusNode(
    debugLabel: 'whiteboard text',
    canRequestFocus: false,
    skipTraversal: true,
  );

  /// Around the commands of what is selected.
  final FocusNode bar = FocusNode(
    debugLabel: 'whiteboard bar',
    canRequestFocus: false,
    skipTraversal: true,
  );

  /// Goes to the commands of what is selected, else to the first tool.
  bool toBars() {
    final first = bar.traversalDescendants.firstOrNull;
    if (first == null) return surface.nextFocus();
    first.requestFocus();
    return true;
  }

  /// Lets the nodes go.
  void dispose() {
    pane.dispose();
    surface.dispose();
    editor.dispose();
    bar.dispose();
  }

  /// [child] as the stop number [at] of the pane, whatever its place in it.
  static Widget ordered(double at, Widget child) => FocusTraversalOrder(
    order: NumericFocusOrder(at),
    child: FocusTraversalGroup(child: child),
  );
}

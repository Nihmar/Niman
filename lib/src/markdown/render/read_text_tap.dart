/// A tap on the read view's text that nothing else takes: the one a book
/// answers by hiding and showing its controls, as an e-reader does.
///
/// It sits on each block, inside the view's `SelectionArea` and inside its
/// scroll view. That is the depth the gesture arena asks for: the members
/// join it deepest first and, when the pointer lifts, the first one left
/// wins — so a link, a mark or a picture under the finger (deeper) takes
/// the tap before this does, and the selection's own recognizers (shallower)
/// only see the ones this declines. Inside the scroll view, too: the
/// scrollable ignores pointers on its content while a fling runs, so the tap
/// that stops one never reaches this — wrapped around the whole view, above
/// the scrollable, it would, and a book would toggle its bars as the reader
/// stopped a page.
library;

import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:niman/src/markdown/render/read_selection.dart';

/// Makes a block [child] answer a tap with [onTap].
final class ReadTextTap extends StatelessWidget {
  /// Calls [onTap] for a tap on [child] that nothing else takes: a finger or
  /// a stylus, with nothing selected in [selection].
  const new({
    required this.onTap,
    required this.selection,
    required this.child,
    super.key,
  });

  /// Called with the tap.
  final VoidCallback onTap;

  /// Where the view's selection is held: a tap with one present is the
  /// selection's own, to clear it.
  final ReadSelectionScope selection;

  /// The block.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return RawGestureDetector(
      behavior: HitTestBehavior.translucent,
      gestures: {
        ReadTextTapRecognizer:
            GestureRecognizerFactoryWithHandlers<ReadTextTapRecognizer>(
              ReadTextTapRecognizer.new,
              (recognizer) => recognizer
                ..onTap = onTap
                ..declines = () => selection.selection != null,
            ),
      },
      child: child,
    );
  }
}

/// A tap of a finger or a stylus that does not compete for a pointer it
/// would only get wrong.
final class ReadTextTapRecognizer extends TapGestureRecognizer {
  /// A recognizer for touch and stylus pointers only: on a desktop a click
  /// belongs to the selection.
  new({super.debugOwner})
    : super(
        supportedDevices: const {
          PointerDeviceKind.touch,
          PointerDeviceKind.stylus,
          PointerDeviceKind.invertedStylus,
        },
      );

  /// Whether a pointer going down now is not this recognizer's: it is the
  /// selection's, to clear it.
  bool Function() declines = () => false;

  @override
  bool isPointerAllowed(PointerDownEvent event) =>
      super.isPointerAllowed(event) && !declines();

  @override
  void addAllowedPointer(PointerDownEvent event) {
    // A second finger makes a pinch, or a drag of two: not a tap.
    if (state != GestureRecognizerState.ready) {
      resolve(GestureDisposition.rejected);
      return;
    }
    super.addAllowedPointer(event);
  }
}

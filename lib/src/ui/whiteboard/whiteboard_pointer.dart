/// Hands the pointers over a whiteboard to its machine (#1610), and takes them
/// from the cards under them once they move something: a pointer that moved is
/// no tap.
library;

import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_gestures.dart';

/// The recognizer of one surface's drags, pans and pinches.
final class WhiteboardPointerRecognizer extends OneSequenceGestureRecognizer {
  /// Feeds [gestures].
  new(this.gestures)
    : super(allowedButtonsFilter: (buttons) => buttons == kPrimaryButton);

  /// Ends when a finger that has not moved is held.
  Timer? _hold;

  /// The machine.
  WhiteboardGestures gestures;

  @override
  String get debugDescription => 'whiteboard';

  @override
  void addAllowedPointer(PointerDownEvent event) {
    final taken = gestures.down(event.pointer, event.localPosition, event.kind);
    // Over the text being written the pointer is the editor's.
    if (gestures.phase == WhiteboardPhase.idle) return;
    super.addAllowedPointer(event);
    _hold?.cancel();
    if (taken) return resolve(GestureDisposition.accepted);
    _hold = Timer(kLongPressTimeout, () {
      if (gestures.hold()) resolve(GestureDisposition.accepted);
    });
  }

  @override
  void addAllowedPointerPanZoom(PointerPanZoomStartEvent event) {
    super.addAllowedPointerPanZoom(event);
    startTrackingPointer(event.pointer, event.transform);
    gestures.panZoomStart(event.localPosition);
    resolve(GestureDisposition.accepted);
  }

  @override
  void handleEvent(PointerEvent event) {
    switch (event) {
      case PointerMoveEvent():
        if (gestures.move(event.pointer, event.localPosition)) {
          resolve(GestureDisposition.accepted);
        }
      case PointerUpEvent():
        gestures.up(event.pointer);
      case PointerCancelEvent():
        gestures.cancel();
      case PointerPanZoomUpdateEvent():
        gestures.panZoomUpdate(
          event.localPosition,
          event.localPan,
          event.scale,
        );
      case PointerPanZoomEndEvent():
        gestures.panZoomEnd();
      default:
    }
    stopTrackingIfPointerNoLongerDown(event);
  }

  @override
  void rejectGesture(int pointer) {
    super.rejectGesture(pointer);
    _hold?.cancel();
    // Something under the pointer took it first.
    if (gestures.phase == WhiteboardPhase.pressed) gestures.cancel();
    stopTrackingPointer(pointer);
  }

  @override
  void dispose() {
    _hold?.cancel();
    super.dispose();
  }

  @override
  void didStopTrackingLastPointer(int pointer) {
    _hold?.cancel();
    // Let go without moving: it was a tap, and not this recognizer's.
    resolve(GestureDisposition.rejected);
  }
}

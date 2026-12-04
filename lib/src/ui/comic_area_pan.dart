/// The drag of a mouse that draws an area on a comic's page (#1420).
library;

import 'package:flutter/gestures.dart';

/// A drag of the mouse that draws an area, when the layer lets it.
final class ComicAreaPan extends PanGestureRecognizer {
  /// A drag that draws while [_allowed] says it may.
  new(this._allowed) : super(supportedDevices: const {PointerDeviceKind.mouse});

  final bool Function() _allowed;

  @override
  bool isPointerAllowed(PointerEvent event) =>
      _allowed() && super.isPointerAllowed(event);
}

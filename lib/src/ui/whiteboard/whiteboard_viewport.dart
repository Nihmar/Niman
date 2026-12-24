/// Where a whiteboard is being looked at (#1609): its place, its zoom and the
/// size of the window on it, and the ways between the two sets of
/// coordinates. The file knows nothing of it: it is kept in the tab.
library;

import 'dart:math' as math;
import 'dart:ui' show Offset, Rect, Size;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart' show EdgeInsets;

/// How much of the cards is worth drawing at a zoom.
enum WhiteboardDistance {
  /// Text, previews and pictures.
  near,

  /// Titles alone.
  midway,

  /// Patches of colour and the names of the groups.
  far,
}

/// The place and the zoom of a surface.
final class WhiteboardViewport extends ChangeNotifier {
  /// A view with its top left corner at [_place], in whiteboard units.
  new({this._place = Offset.zero, double zoom = 1})
    : _zoom = zoom.clamp(least, most);

  /// The farthest zoom.
  static const double least = 0.05;

  /// The nearest zoom.
  static const double most = 4;

  /// Below this cards show their title alone.
  static const double midway = 0.75;

  /// Below this cards are patches of colour.
  static const double far = 0.35;

  Offset _place;
  double _zoom;
  Size _size = Size.zero;

  /// The top left corner, in whiteboard units.
  Offset get place => _place;

  /// How many pixels a whiteboard unit is.
  double get zoom => _zoom;

  /// The size of the window, in pixels.
  Size get size => _size;

  /// How much of the cards to draw.
  WhiteboardDistance get distance => _zoom < far
      ? WhiteboardDistance.far
      : _zoom < midway
      ? WhiteboardDistance.midway
      : WhiteboardDistance.near;

  /// The zoom the pictures are decoded for: a few steps, so that zooming does
  /// not decode them at every frame.
  double get pictureZoom => _zoom <= 0.5
      ? 0.5
      : _zoom <= 1
      ? 1
      : _zoom <= 2
      ? 2
      : most;

  /// The part of the whiteboard in the window.
  Rect get world => _place & (_size / _zoom);

  /// The middle of the window, in whiteboard units.
  Offset get center => world.center;

  /// The pixel [screen] in whiteboard units.
  Offset toWorld(Offset screen) => _place + screen / _zoom;

  /// The whiteboard point [world] in pixels.
  Offset toScreen(Offset world) => (world - _place) * _zoom;

  /// The whiteboard box [world] in pixels.
  Rect rectToScreen(Rect world) =>
      Rect.fromPoints(toScreen(world.topLeft), toScreen(world.bottomRight));

  /// Takes the window's [size], as it is laid out: what shows changes with it
  /// anyway, so nobody is told.
  // ignore: use_setters_to_change_properties
  void layOut(Size size) => _size = size;

  /// Shows [place] at [zoom].
  void show(Offset place, double zoom) {
    final next = zoom.clamp(least, most);
    if (place == _place && next == _zoom) return;
    _place = place;
    _zoom = next;
    notifyListeners();
  }

  /// Moves the surface along with a pointer that went [pixels].
  void panBy(Offset pixels) => show(_place - pixels / _zoom, _zoom);

  /// Zooms to [zoom], the whiteboard point under the pixel [at] staying there.
  void zoomTo(double zoom, {Offset? at}) {
    final screen = at ?? _size.center(Offset.zero);
    final next = zoom.clamp(least, most);
    show(toWorld(screen) - screen / next, next);
  }

  /// Puts the whiteboard point [world] under the pixel [screen] at [zoom]:
  /// what two fingers do, each frame from where they began.
  void hold(Offset world, Offset screen, double zoom) {
    final next = zoom.clamp(least, most);
    show(world - screen / next, next);
  }

  /// Shows all of [bounds] in the middle of what [margin] leaves free, no
  /// nearer than one to one. With nothing to show it goes back to the origin.
  void fit(Rect? bounds, {EdgeInsets margin = const EdgeInsets.all(48)}) {
    if (bounds == null) {
      show(-_size.center(Offset.zero), 1);
      return;
    }
    final free = margin.deflateRect(Offset.zero & _size);
    if (free.width <= 0 || free.height <= 0) return;
    final next = math
        .min(
          free.width / math.max(1, bounds.width),
          free.height / math.max(1, bounds.height),
        )
        .clamp(least, 1.0);
    show(bounds.center - free.center / next, next);
  }

  /// Puts [box] in the middle.
  void centerOn(Rect box) =>
      show(box.center - _size.center(Offset.zero) / _zoom, _zoom);

  /// Moves as little as it takes for [box] to be seen, clear of [margin];
  /// a box larger than the window shows its top left corner.
  void reveal(Rect box, {EdgeInsets margin = const EdgeInsets.all(24)}) {
    if (_size.isEmpty) return;
    final free = margin.deflateRect(Offset.zero & _size);
    final at = rectToScreen(box);
    double shift(double from, double to, double start, double end) {
      if (from >= start && to <= end) return 0;
      if (from < start || to - from > end - start) return start - from;
      return end - to;
    }

    final by = Offset(
      shift(at.left, at.right, free.left, free.right),
      shift(at.top, at.bottom, free.top, free.bottom),
    );
    if (by != Offset.zero) panBy(by);
  }
}

/// How much nearer one press of a zoom button or key goes.
const double whiteboardZoomStep = 1.25;

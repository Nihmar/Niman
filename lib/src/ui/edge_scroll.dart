/// A scroll view that moves itself while a drag is held at its top or bottom
/// edge: what the tree does under a dragged row (#1071) and the editor does
/// under a mouse selection (#1393).
library;

import 'dart:async';

import 'package:flutter/widgets.dart';

/// How fast a view scrolls for a pointer at [y] in a view [height] tall, in
/// logical pixels per second, negative upwards.
///
/// The edge zones are the [edge] pixels inside each end, and everything
/// outside the view: zero away from them. The speed is [slowest] where the
/// zone begins and grows to [fastest] over [reach] pixels, whether those lie
/// inside the view or beyond it.
double edgeScrollVelocity({
  required double y,
  required double height,
  double edge = 48,
  double reach = 48,
  double slowest = 120,
  double fastest = 900,
}) {
  final depth = y < edge
      ? (edge - y) / reach
      : y > height - edge
      ? (height - edge - y) / reach
      : 0.0;
  if (depth == 0) return 0;
  final speed = slowest + (fastest - slowest) * depth.abs().clamp(0.0, 1.0);
  return depth > 0 ? -speed : speed;
}

/// Scrolls a [ScrollController] by [velocity] pixels per second, on a timer,
/// for as long as the velocity is not zero.
///
/// The owner calls [update] whenever the pointer moved, and [stop] when the
/// drag ends; the velocity is asked again at every tick, so a pointer that
/// stands still past an edge keeps scrolling and one that came back inside
/// stops it.
final class EdgeScroller {
  /// Scrolls [controller]'s position by what [velocity] says.
  new({required this.controller, required this.velocity, this.onScrolled});

  /// The scroll position, null while there is none.
  final ScrollController Function() controller;

  /// Pixels per second, negative upwards, for where the pointer is now.
  final double Function() velocity;

  /// Runs after a tick that moved the view: what the pointer is over has
  /// changed.
  final VoidCallback? onScrolled;

  /// How often the view moves while a drag is held in the edge zone.
  static const Duration tick = Duration(milliseconds: 16);

  Timer? _timer;

  /// Whether the view is being scrolled.
  bool get running => _timer != null;

  /// The pointer moved: starts scrolling if it is in an edge zone, stops if
  /// it is not.
  void update() {
    if (velocity() == 0) {
      stop();
      return;
    }
    _timer ??= Timer.periodic(tick, (_) => _step());
  }

  /// Stops scrolling.
  void stop() {
    _timer?.cancel();
    _timer = null;
  }

  void _step() {
    final scroll = controller();
    final speed = velocity();
    if (speed == 0 || !scroll.hasClients) {
      stop();
      return;
    }
    final position = scroll.position;
    final to = (position.pixels + speed * tick.inMilliseconds / 1000).clamp(
      position.minScrollExtent,
      position.maxScrollExtent,
    );
    if (to == position.pixels) return;
    scroll.jumpTo(to);
    onScrolled?.call();
  }
}

import 'package:flutter/widgets.dart';

/// The format panel's pages under a finger (#1413): let go, they come to rest
/// on a page, [step] apart — the nearest one, or with a flick the next.
///
/// It is `PageScrollPhysics` for pages narrower than the view, where the first
/// stands at the start, the last at the end and what is between them centred,
/// which puts them at even steps that are not the view's width.
final class FormatPanelPagePhysics extends ScrollPhysics {
  /// Pages that rest [step] pixels apart.
  const new({required this.step, super.parent});

  /// From one page's place to the next one's, in pixels.
  final double step;

  @override
  FormatPanelPagePhysics applyTo(ScrollPhysics? ancestor) =>
      FormatPanelPagePhysics(step: step, parent: buildParent(ancestor));

  @override
  Simulation? createBallisticSimulation(
    ScrollMetrics position,
    double velocity,
  ) {
    // Past an end, or thrown at it: the platform's own way back.
    if ((velocity <= 0 && position.pixels <= position.minScrollExtent) ||
        (velocity >= 0 && position.pixels >= position.maxScrollExtent)) {
      return super.createBallisticSimulation(position, velocity);
    }
    final tolerance = toleranceFor(position);
    final flick = velocity.abs() > tolerance.velocity ? velocity.sign / 2 : 0;
    final target = ((position.pixels / step + flick).roundToDouble() * step)
        .clamp(position.minScrollExtent, position.maxScrollExtent);
    if ((target - position.pixels).abs() < tolerance.distance) return null;
    return ScrollSpringSimulation(
      spring,
      position.pixels,
      target,
      velocity,
      tolerance: tolerance,
    );
  }
}

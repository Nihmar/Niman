/// What of a line follows the caret, built again only when the caret's move
/// changes what the line sees of it.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:niman/src/markdown/edit/caret_spot.dart';

/// Builds with the caret's [spot], and again only when [seen] of it changes.
///
/// Every line on screen listens to the one spot, and a key typed moves it:
/// built on every move, each key built every line of the screen, for the one
/// or two it draws otherwise.
final class CaretSpotBuilder extends StatefulWidget {
  /// Builds [builder], [child] handed through it.
  const new({
    required this.spot,
    required this.seen,
    required this.builder,
    this.child,
    super.key,
  });

  /// Where the caret is.
  final ValueListenable<CaretSpot> spot;

  /// All that [builder] reads of a spot, compared by equality: two spots seen
  /// alike are drawn alike.
  final Object? Function(CaretSpot at) seen;

  /// Draws the line with the caret at a spot.
  final ValueWidgetBuilder<CaretSpot> builder;

  /// What [builder] draws whatever the spot.
  final Widget? child;

  @override
  State<CaretSpotBuilder> createState() => _CaretSpotBuilderState();
}

final class _CaretSpotBuilderState extends State<CaretSpotBuilder> {
  /// What was seen of the spot last built with.
  Object? _seen;

  @override
  void initState() {
    super.initState();
    widget.spot.addListener(_onSpot);
  }

  @override
  void didUpdateWidget(CaretSpotBuilder oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.spot == widget.spot) return;
    oldWidget.spot.removeListener(_onSpot);
    widget.spot.addListener(_onSpot);
  }

  @override
  void dispose() {
    widget.spot.removeListener(_onSpot);
    super.dispose();
  }

  void _onSpot() {
    if (widget.seen(widget.spot.value) != _seen) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final at = widget.spot.value;
    _seen = widget.seen(at);
    return widget.builder(context, at, widget.child);
  }
}

import 'package:flutter/widgets.dart';

/// Takes the page [context] is the route of off the screen, once, after the
/// frame: a pushed page of the Shelf whose catalog went, or whose feature was
/// turned off, under it. The route itself is removed, whatever is above it.
///
/// A frame is asked for: the page may be closed from outside a build — a
/// change that arrived while nothing on screen moved — and a callback after
/// a frame that never comes closes nothing.
void closeShelfPage(BuildContext context) {
  WidgetsBinding.instance
    ..addPostFrameCallback((_) {
      if (!context.mounted) return;
      final route = ModalRoute.of(context);
      if (route != null && route.isActive) {
        Navigator.of(context).removeRoute(route);
      }
    })
    ..ensureVisualUpdate();
}

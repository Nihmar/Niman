import 'package:flutter/widgets.dart';

/// Takes the page [context] is the route of off the screen, once, after the
/// frame: a pushed page of the Shelf whose catalog went, or whose feature was
/// turned off, under it. The route itself is removed, whatever is above it.
void closeShelfPage(BuildContext context) {
  WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!context.mounted) return;
    final route = ModalRoute.of(context);
    if (route != null && route.isActive) {
      Navigator.of(context).removeRoute(route);
    }
  });
}

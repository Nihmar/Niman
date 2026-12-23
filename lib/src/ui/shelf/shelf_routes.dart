import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:niman/src/ui/shelf/shelf_page_route.dart';

/// The pages the Shelf has pushed over the shell (#1523): the Catalogs
/// page, a catalog's, a book's. It knows them, so that opening a book can
/// first take them away — the reader would otherwise open behind them — and
/// touches nothing else on the navigator.
final class ShelfRoutes {
  /// No page pushed.
  new();

  final List<Route<void>> _routes = [];

  /// Pushes [route] over [context]'s navigator, and remembers it until it is
  /// gone.
  Future<void> push(BuildContext context, Route<void> route) {
    _routes.add(route);
    return Navigator.of(context)
        .push<void>(route)
        .whenComplete(() => _routes.remove(route));
  }

  /// Goes back from the page on top, if it is one of the Shelf's: true when
  /// it was asked. A reader pushed over them has keys of its own.
  bool popTop() {
    final top = _routes.lastOrNull;
    if (top is! ShelfPageRoute || !top.isCurrent) return false;
    top.navigator?.maybePop();
    return true;
  }

  /// Takes every page the Shelf pushed off the screen, the top one first.
  void closeAll() {
    for (final route in _routes.reversed.toList()) {
      if (route.isActive) route.navigator?.removeRoute(route);
    }
    _routes.clear();
  }
}

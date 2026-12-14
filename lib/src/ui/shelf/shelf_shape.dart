import 'package:flutter/material.dart';
import 'package:niman/src/ui/device_shape.dart';
import 'package:niman/src/ui/pointer_density.dart';

/// Where a catalog book's page shows (#1521).
enum BookPageShape {
  /// Beside the list: a tablet in landscape, where the list keeps its
  /// width and the page changes under a tap.
  beside,

  /// In the list's place, one step down the breadcrumb: a desktop.
  inPlace,

  /// A page of its own, pushed: a phone, and a tablet held upright.
  pushed,
}

/// How the Shelf is laid out in the room it has (#1523, tablet direction
/// A).
abstract final class ShelfShape {
  /// The narrowest pane a book's page sits beside the list in.
  static const double besideMinWidth = 720;

  /// Whether the Shelf has its column — **In the library** and **Catalogs**
  /// — beside the page: the wide shell, except a touch device held
  /// upright, where the page takes the width and a **Catalogs** button
  /// heads it.
  static bool column(BuildContext context) {
    if (!isWideShell(context)) return false;
    final size = MediaQuery.sizeOf(context);
    return !(thumbDense(Theme.of(context)) && size.height > size.width);
  }

  /// Where a book's page shows, in a catalog page [width] wide.
  static BookPageShape bookPage(BuildContext context, double width) {
    if (!column(context)) return BookPageShape.pushed;
    if (!thumbDense(Theme.of(context))) return BookPageShape.inPlace;
    return width >= besideMinWidth
        ? BookPageShape.beside
        : BookPageShape.pushed;
  }
}

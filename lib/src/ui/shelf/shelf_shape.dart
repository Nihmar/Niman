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

/// How the Shelf's page is laid out in the room it has (#1523, tablet
/// direction A): the column is the shell's, in the left island, and this says
/// what the page does with the pane it is in.
abstract final class ShelfShape {
  /// The narrowest pane a book's page sits beside the list in.
  static const double besideMinWidth = 720;

  /// Whether the Shelf's page is a wide pane's: the wide shell, except a
  /// touch device held upright, where the page takes the width and a
  /// **Catalogs** button heads it, and a book's page is pushed. The column
  /// is there in either, beside the page or over it, as for every place.
  static bool inPane(BuildContext context) {
    if (!isWideShell(context)) return false;
    final size = MediaQuery.sizeOf(context);
    return !(thumbDense(Theme.of(context)) && size.height > size.width);
  }

  /// Where a book's page shows, in a catalog page [width] wide: the pane's
  /// own, whether the column is beside it or not.
  static BookPageShape bookPage(BuildContext context, double width) {
    if (!inPane(context)) return BookPageShape.pushed;
    if (!thumbDense(Theme.of(context))) return BookPageShape.inPlace;
    return width >= besideMinWidth
        ? BookPageShape.beside
        : BookPageShape.pushed;
  }
}

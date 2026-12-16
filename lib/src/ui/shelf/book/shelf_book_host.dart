/// What the shell gives the Shelf for a library book's page (#1524).
library;

import 'package:flutter/foundation.dart';
import 'package:niman/src/ui/unsaved_notes.dart';

/// The shell's side of a library book's page.
@immutable
final class ShelfBookHost {
  /// The seams given.
  const new({required this.openPlace, this.unsaved});

  /// Opens the file at a library-relative path at the place a link's fragment
  /// names.
  final void Function(String path, String fragment) openPlace;

  /// The texts the disk does not have yet, the review among them.
  final UnsavedTracker? unsaved;
}

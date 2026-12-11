/// A picture of the library written anew under the same name (#1480).
///
/// The image cache keys a decode on the path, so a picture written in place
/// would go on being shown as it was. Whoever writes one says so here
/// (`changed`); the cache lets go of what it holds, and the views that draw a
/// picture by its path listen to `revision` and are new widgets after it,
/// which decode the file again.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

/// What changed in the pictures of the library.
abstract final class PictureChanges {
  /// Counts the changes: a view keyed on it draws the file anew.
  static final ValueNotifier<int> revision = ValueNotifier<int>(0);

  /// The picture at [path] was written anew: every decode the image cache
  /// holds is dropped (it keys them by path and size, and a size is not
  /// known here), the ones still on screen included.
  static void changed(String path) {
    PaintingBinding.instance.imageCache
      ..clear()
      ..clearLiveImages();
    revision.value++;
  }
}

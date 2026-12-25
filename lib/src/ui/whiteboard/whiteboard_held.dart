/// The pictures of a whiteboard that is drawn once (#1615), decoded before it
/// is: a drawing of one frame cannot wait for a file.
library;

import 'dart:ui' as ui;

/// Decoded pictures, by what the cards name them with.
final class WhiteboardHeld {
  /// None yet.
  new();

  /// The cards' and the groups' pictures, by absolute path.
  final Map<String, ui.Image> pictures = {};

  /// The pictures in the text cards, by the target as written.
  final Map<String, ui.Image> embeds = {};

  /// The books' covers, by library-relative path.
  final Map<String, ui.Image> covers = {};

  /// Lets every picture go.
  void dispose() {
    for (final images in [pictures, embeds, covers]) {
      for (final image in images.values) {
        image.dispose();
      }
      images.clear();
    }
  }
}

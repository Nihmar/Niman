/// A picture as pixels, on its way to a JPEG (#1522).
library;

import 'dart:typed_data';

/// [width] by [height] pixels, four bytes each: RGBA, straight (not
/// premultiplied), or BGRA when [bgra] (what pdfium renders).
final class CoverPixels {
  /// The pixels [data] holds.
  const new({
    required this.data,
    required this.width,
    required this.height,
    this.bgra = false,
  });

  /// The bytes, row by row.
  final Uint8List data;

  /// The width.
  final int width;

  /// The height.
  final int height;

  /// Whether a pixel is blue, green, red, alpha.
  final bool bgra;
}

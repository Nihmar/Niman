/// What making a cover came to (#1522).
library;

import 'dart:typed_data';

/// The end of an attempt at a book's cover.
final class CoverOutcome {
  /// A cover, as the bytes of a JPEG.
  const new made(Uint8List this.bytes) : didFail = false;

  /// The book has no cover that can be made: kept, so the file is not
  /// opened again.
  const new none() : bytes = null, didFail = false;

  /// The file could not be read just now (busy, an I/O error, pdfium not
  /// started): not kept, the book is asked again later.
  const new failed() : bytes = null, didFail = true;

  /// The JPEG, or null.
  final Uint8List? bytes;

  /// Whether the attempt failed for a reason that may pass.
  final bool didFail;

  /// Whether the book has no cover, as far as can be told.
  bool get isNone => bytes == null && !didFail;
}

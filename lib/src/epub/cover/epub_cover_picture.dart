import 'dart:typed_data';

import 'package:niman/src/export/picture_mime.dart';

/// A picture ready to be a book's cover: its bytes as they go in the book,
/// what it is by them, and its size in pixels.
final class EpubCoverPicture {
  /// The picture [bytes], stored under [extension] (lower case, with the
  /// dot), a type every EPUB version carries.
  const new({
    required this.bytes,
    required this.extension,
    required this.width,
    required this.height,
  });

  /// The bytes.
  final Uint8List bytes;

  /// `.jpg`, `.png` or `.gif`.
  final String extension;

  /// The width.
  final int width;

  /// The height.
  final int height;

  /// The media type the book's manifest says.
  String get mediaType => epubPictureMime(extension)!;
}

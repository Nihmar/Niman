// Pictures with real pixels for the cover tests, and the books that hold
// them.
import 'dart:typed_data';

import 'package:image/image.dart' as img;

/// A PNG of [width] by [height] pixels, all one colour, [alpha] included.
Uint8List solidPng(
  int width,
  int height, {
  int red = 200,
  int green = 40,
  int blue = 40,
  int alpha = 255,
}) {
  final image = img.Image(width: width, height: height, numChannels: 4)
    ..clear(img.ColorRgba8(red, green, blue, alpha));
  return Uint8List.fromList(img.encodePng(image));
}

/// A JPEG of [width] by [height] pixels, all one colour.
Uint8List solidJpeg(
  int width,
  int height, {
  int red = 40,
  int green = 40,
  int blue = 200,
}) {
  final image = img.Image(width: width, height: height)
    ..clear(img.ColorRgb8(red, green, blue));
  return Uint8List.fromList(img.encodeJpg(image, quality: 95));
}

/// The header of a PNG that declares [width] by [height] and holds a single
/// pixel: a few bytes that would take gigabytes to decode.
Uint8List hostilePng(int width, int height) {
  final bytes = solidPng(1, 1);
  ByteData.sublistView(bytes)
    ..setUint32(16, width)
    ..setUint32(20, height);
  return bytes;
}

/// The pixel at ([x], [y]) of the JPEG [bytes], as red, green and blue.
(int, int, int) jpegPixel(Uint8List bytes, int x, int y) {
  final pixel = img.decodeJpg(bytes)!.getPixel(x, y);
  return (pixel.r.toInt(), pixel.g.toInt(), pixel.b.toInt());
}

/// The size of the JPEG [bytes].
(int, int) jpegSize(Uint8List bytes) {
  final image = img.decodeJpg(bytes)!;
  return (image.width, image.height);
}

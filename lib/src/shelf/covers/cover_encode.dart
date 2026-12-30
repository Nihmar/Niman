/// Encoding a cover as a JPEG (#1522).
library;

import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:niman/src/core/run_apart.dart';
import 'package:niman/src/shelf/covers/cover_pixels.dart';

/// The quality a cover is encoded at.
const int coverJpegQuality = 85;

/// [pixels] as a JPEG of [quality], on an isolate, a transparent picture laid
/// on white.
Future<Uint8List> encodeCoverJpeg(
  CoverPixels pixels, {
  int quality = coverJpegQuality,
}) => runApart(() => encodeCoverJpegHere(pixels, quality: quality));

/// [encodeCoverJpeg], here.
Uint8List encodeCoverJpegHere(
  CoverPixels pixels, {
  int quality = coverJpegQuality,
}) {
  final count = pixels.width * pixels.height;
  final source = pixels.data;
  final red = pixels.bgra ? 2 : 0;
  final blue = pixels.bgra ? 0 : 2;
  final rgb = Uint8List(count * 3);
  for (var i = 0; i < count; i++) {
    final at = i * 4;
    final alpha = source[at + 3];
    rgb[i * 3] = _onWhite(source[at + red], alpha);
    rgb[i * 3 + 1] = _onWhite(source[at + 1], alpha);
    rgb[i * 3 + 2] = _onWhite(source[at + blue], alpha);
  }
  final picture = img.Image.fromBytes(
    width: pixels.width,
    height: pixels.height,
    bytes: rgb.buffer,
    numChannels: 3,
  );
  return Uint8List.fromList(img.encodeJpg(picture, quality: quality));
}

int _onWhite(int value, int alpha) =>
    alpha == 255 ? value : (value * alpha + 255 * (255 - alpha) + 127) ~/ 255;

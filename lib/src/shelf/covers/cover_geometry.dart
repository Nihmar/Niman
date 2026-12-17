/// The size a cover is kept at, and what a picture may declare (#1522).
library;

import 'dart:math' as math;

import 'package:niman/src/comic/picture_size.dart';

/// The height of a kept cover, in pixels: it serves a grid tile and the
/// Reading row, on a screen of any density.
const int coverHeight = 480;

/// The widest a kept cover is: a picture wider than tall is bounded here
/// too, so a panorama is not kept at its length.
const int coverMaxWidth = 640;

/// The most pixels a picture may declare and still be decoded: what the
/// engine holds for it is four bytes each. A 30000 by 30000 PNG is a few
/// bytes of header and gigabytes of pixels.
const int coverMaxPixels = 50 * 1000 * 1000;

/// The longest side a picture may declare.
const int coverMaxSide = 32768;

/// Whether a picture that declares [size] is one to decode.
bool coverDeclaredSizeOk(PictureSize size) =>
    size.width <= coverMaxSide &&
    size.height <= coverMaxSide &&
    size.width * size.height <= coverMaxPixels;

/// The size a [width] by [height] picture is kept at: scaled down to fit
/// [coverHeight] by [coverMaxWidth], the aspect ratio kept. A picture is
/// scaled up only when [upscale] says so (a PDF page, drawn at what it needs).
PictureSize coverSizeFor(int width, int height, {bool upscale = false}) {
  var scale = math.min(coverHeight / height, coverMaxWidth / width);
  if (!upscale) scale = math.min(1, scale);
  return (
    width: math.max(1, (width * scale).round()),
    height: math.max(1, (height * scale).round()),
  );
}

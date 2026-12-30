/// The picture an annotation of a comic carries (#1420): a page, or an area of
/// it, cropped from the page's own pixels and encoded as a JPEG.
///
/// Decoding and encoding a page take a good part of a second, so
/// [cropPage] runs them on an isolate; [cropPageBytes] is the same work for
/// an isolate, or a test, that is already off the UI one.
library;

import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:niman/src/core/run_apart.dart';
import 'package:niman/src/reading/book_location.dart' show PageArea;

/// The longest side the picture has, in pixels: the page of a scanned album
/// is 4000 pixels high, and a note does not want that.
const int annotationPictureSide = 1600;

/// The JPEG quality the picture is encoded with.
const int annotationPictureQuality = 85;

/// The pixels of a picture [width] by [height] that [area] covers, the whole
/// of it for no area: at least one pixel each way, held inside the picture.
({int x, int y, int width, int height}) cropRectOf(
  int width,
  int height,
  PageArea? area,
) {
  if (area == null) return (x: 0, y: 0, width: width, height: height);
  int within(num value, int low, int high) =>
      math.min(math.max(value.round(), low), high);
  int edge(double percent, int extent) =>
      within(percent * extent / 100, 0, extent);
  final left = within(edge(area.left, width), 0, math.max(0, width - 1));
  final top = within(edge(area.top, height), 0, math.max(0, height - 1));
  final right = within(edge(area.right, width), left + 1, width);
  final bottom = within(edge(area.bottom, height), top + 1, height);
  return (x: left, y: top, width: right - left, height: bottom - top);
}

/// The size a picture [width] by [height] is scaled down to so that its
/// longer side is at most [side]; never scaled up.
({int width, int height}) pictureSizeWithin(int width, int height, int side) {
  final longer = math.max(width, height);
  if (longer <= side) return (width: width, height: height);
  final scale = side / longer;
  return (
    width: math.max(1, (width * scale).round()),
    height: math.max(1, (height * scale).round()),
  );
}

/// The JPEG of [area] of the page whose file is [page], the whole page for
/// no area, on an isolate. Throws a [FormatException] when the page is not a
/// picture the decoder reads.
Future<Uint8List> cropPage(Uint8List page, PageArea? area) =>
    runApart(() => cropPageBytes(page, area));

/// What [cropPage] does, in the isolate it is called in.
Uint8List cropPageBytes(Uint8List page, PageArea? area) {
  final img.Image? decoded;
  try {
    decoded = img.decodeImage(page);
  } on Object {
    // A decoder given what is not a picture may fail any way it likes.
    throw const FormatException('not a picture');
  }
  if (decoded == null) throw const FormatException('not a picture');
  final at = cropRectOf(decoded.width, decoded.height, area);
  var picture = area == null
      ? decoded
      : img.copyCrop(
          decoded,
          x: at.x,
          y: at.y,
          width: at.width,
          height: at.height,
        );
  final size = pictureSizeWithin(
    picture.width,
    picture.height,
    annotationPictureSide,
  );
  if (size.width != picture.width) {
    picture = img.copyResize(
      picture,
      width: size.width,
      height: size.height,
      interpolation: img.Interpolation.average,
    );
  }
  return img.encodeJpg(_onWhite(picture), quality: annotationPictureQuality);
}

/// [picture] with what is transparent in it laid on white, for a JPEG, which
/// has no transparency to keep.
img.Image _onWhite(img.Image picture) {
  if (!picture.hasAlpha) return picture;
  final flat = img.Image(width: picture.width, height: picture.height)
    ..clear(img.ColorRgb8(255, 255, 255));
  return img.compositeImage(flat, picture);
}

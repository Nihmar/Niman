/// Decoding a cover picture at the size it is kept at (#1522).
library;

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:niman/src/comic/picture_size.dart';
import 'package:niman/src/preview/svg/svg_drawing.dart';
import 'package:niman/src/preview/svg/svg_source.dart';
import 'package:niman/src/shelf/covers/cover_geometry.dart';
import 'package:niman/src/shelf/covers/cover_pixels.dart';

/// The picture [bytes], decoded by the engine's codecs, off the UI thread,
/// straight to [coverSizeFor] its size: the full picture is never held. Null
/// for bytes that are no picture the engine decodes, or one that declares
/// more than a cover is worth ([coverDeclaredSizeOk]).
///
/// The size is checked in the header first, and again in what the codec
/// reports, before anything is decoded.
Future<CoverPixels?> decodeCoverPicture(Uint8List bytes) async =>
    pictureSizeOf(bytes) == null
    ? null
    : await decodePictureWithin(bytes, coverSizeFor);

/// [decodeCoverPicture] at the size [fit] gives the picture's own, and for
/// any format the engine decodes on this device: one whose header
/// [pictureSizeOf] does not read (an iPhone's HEIC) is checked by the size
/// the codec reports alone. An SVG is drawn as large as [fit] lets a picture
/// of its proportions be.
Future<CoverPixels?> decodePictureWithin(
  Uint8List bytes,
  PictureSize Function(int width, int height) fit,
) async {
  if (looksLikeSvg(bytes)) return await _svgWithin(bytes, fit);
  final declared = pictureSizeOf(bytes);
  if (declared != null && !coverDeclaredSizeOk(declared)) return null;
  ui.ImmutableBuffer? buffer;
  ui.ImageDescriptor? descriptor;
  ui.Codec? codec;
  try {
    buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
    descriptor = await ui.ImageDescriptor.encoded(buffer);
    final size = (width: descriptor.width, height: descriptor.height);
    if (size.width < 1 || size.height < 1 || !coverDeclaredSizeOk(size)) {
      return null;
    }
    final target = fit(size.width, size.height);
    codec = await descriptor.instantiateCodec(
      targetWidth: target.width,
      targetHeight: target.height,
    );
    final image = (await codec.getNextFrame()).image;
    return await _pixelsOf(image);
  } on Object {
    // A picture the codecs cannot read is a book with no cover.
    return null;
  } finally {
    codec?.dispose();
    descriptor?.dispose();
    buffer?.dispose();
  }
}

Future<CoverPixels?> _svgWithin(
  Uint8List bytes,
  PictureSize Function(int width, int height) fit,
) async {
  try {
    final image = await drawSvg(bytes, (own) {
      // A side of 24 is an icon's own measure, not how sharp it can be.
      final large = own * (maxSvgSide / own.longestSide);
      final size = fit(
        math.max(1, large.width.round()),
        math.max(1, large.height.round()),
      );
      return svgFitting(size.width, size.height)(own);
    });
    return await _pixelsOf(image);
  } on Object {
    return null;
  }
}

/// The pixels of [image], which is let go of.
Future<CoverPixels?> _pixelsOf(ui.Image image) async {
  try {
    final data = await image.toByteData(
      format: ui.ImageByteFormat.rawStraightRgba,
    );
    if (data == null) return null;
    return CoverPixels(
      data: data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
      width: image.width,
      height: image.height,
    );
  } finally {
    image.dispose();
  }
}

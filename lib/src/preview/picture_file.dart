/// A picture file as what an `Image` shows, an SVG among them.
library;

import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:niman/src/preview/cover_resize_image.dart';
import 'package:niman/src/preview/svg/svg_drawing.dart';

/// The picture types the app draws, lower case with the dot: the ones Flutter
/// decodes on every platform, and SVG.
const Set<String> drawnPictures = {
  '.png', '.jpg', '.jpeg', '.gif', '.webp', '.bmp', '.svg', //
};

/// Whether the file at [path] is an SVG, by its name.
bool isSvgFile(String path) => path.toLowerCase().endsWith('.svg');

/// The picture at [path], an absolute path. Shown through [pictureWithin] or
/// [pictureCovering], it is decoded, or drawn, at the size it is shown at.
ImageProvider pictureFile(String path) =>
    isSvgFile(path) ? SvgFileImage(path) : FileImage(File(path));

/// [picture] to fit in [width] by [height] physical pixels: never above its
/// own, except for an SVG, which has none and is drawn as large as they allow.
ImageProvider pictureWithin(
  ImageProvider picture, {
  required int width,
  required int height,
}) => picture is SvgFileImage
    ? SvgFileImage(picture.path, width: width, height: height)
    : ResizeImage(
        picture,
        width: width,
        height: height,
        policy: ResizeImagePolicy.fit,
      );

/// [pictureWithin], but to cover [width] by [height].
ImageProvider pictureCovering(
  ImageProvider picture, {
  required int width,
  required int height,
}) => picture is SvgFileImage
    ? SvgFileImage(picture.path, width: width, height: height, cover: true)
    : CoverResizeImage(picture, width: width, height: height);

/// The SVG file at [path], drawn to fit in [width] by [height] pixels, or to
/// [cover] them; at the size it says of itself without them.
@immutable
final class SvgFileImage extends ImageProvider<SvgFileImage> {
  /// Draws the SVG at [path], an absolute path.
  const new(this.path, {this.width, this.height, this.cover = false});

  /// The file's absolute path.
  final String path;

  /// The width it is drawn for, in physical pixels.
  final int? width;

  /// The height it is drawn for, in physical pixels.
  final int? height;

  /// Whether it covers [width] by [height] instead of fitting in them.
  final bool cover;

  @override
  Future<SvgFileImage> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture(this);

  @override
  ImageStreamCompleter loadImage(
    SvgFileImage key,
    ImageDecoderCallback decode,
  ) => OneFrameImageStreamCompleter(_load());

  Future<ImageInfo> _load() async {
    final (width, height) = (this.width, this.height);
    try {
      final image = await drawSvgFile(
        path,
        width == null || height == null
            ? (own) => own
            : svgFitting(width, height, cover: cover),
      );
      return ImageInfo(image: image, debugLabel: path);
    } on Object {
      // Not kept as a failure: the file may be put right.
      scheduleMicrotask(() => unawaited(evict()));
      rethrow;
    }
  }

  @override
  bool operator ==(Object other) =>
      other is SvgFileImage &&
      other.path == path &&
      other.width == width &&
      other.height == height &&
      other.cover == cover;

  @override
  int get hashCode => Object.hash(path, width, height, cover);
}

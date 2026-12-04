/// A comic's page as an image (#1420), decoded at the size it is seen at.
///
/// The bytes come from the comic's session (`ComicSession.page`, moved off
/// the worker's isolate without a copy), and the decode is bounded by a box
/// in physical pixels, as `attachment_picture.dart` bounds a picture, so a
/// 3000 px page seen on a phone is a bitmap of the phone's size. The image
/// cache keys what is decoded by the session, the page and the box.
library;

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:niman/src/comic/comic_session.dart';

/// The most pixels a decoded page holds, whatever it is zoomed to: a page of
/// a webtoon at the width of a desktop is a strip of about 20 million.
const int maxPagePixels = 32 * 1000 * 1000;

/// The size a picture of [width] by [height] pixels is decoded at, inside a
/// box [boxWidth] by [boxHeight] (0 for no bound on that side): scaled down
/// to fit, never up, and never to more than [maxPagePixels].
({int width, int height}) pageDecodeSize(
  int width,
  int height,
  int boxWidth,
  int boxHeight,
) {
  if (width <= 0 || height <= 0) return (width: width, height: height);
  var scale = 1.0;
  if (boxWidth > 0) scale = math.min(scale, boxWidth / width);
  if (boxHeight > 0) scale = math.min(scale, boxHeight / height);
  scale = math.min(scale, math.sqrt(maxPagePixels / (width * height)));
  if (scale >= 1) return (width: width, height: height);
  return (
    width: math.max(1, (width * scale).round()),
    height: math.max(1, (height * scale).round()),
  );
}

/// What names a decoded page in the image cache.
@immutable
final class ComicPageKey {
  /// The page [index] of the session [session], decoded inside the box.
  const new(this.session, this.index, this.width, this.height);

  /// The session's id (`ComicSession.id`).
  final int session;

  /// The page, counted from 0.
  final int index;

  /// The box's width in physical pixels; 0 for none.
  final int width;

  /// The box's height in physical pixels; 0 for none.
  final int height;

  @override
  bool operator ==(Object other) =>
      other is ComicPageKey &&
      other.session == session &&
      other.index == index &&
      other.width == width &&
      other.height == height;

  @override
  int get hashCode => Object.hash(session, index, width, height);

  @override
  String toString() => 'ComicPageKey($session, $index, $width x $height)';
}

/// The page [index] of [session], as an image.
@immutable
final class ComicPageImage extends ImageProvider<ComicPageKey> {
  /// The page [index] (from 0) of [session], decoded inside a box [width]
  /// by [height] physical pixels, 0 for no bound on a side.
  const new(this.session, this.index, {this.width = 0, this.height = 0});

  /// The comic the page is read from.
  final ComicSession session;

  /// The page, counted from 0.
  final int index;

  /// The decode box's width in physical pixels; 0 for none.
  final int width;

  /// The decode box's height in physical pixels; 0 for none.
  final int height;

  @override
  Future<ComicPageKey> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture(ComicPageKey(session.id, index, width, height));

  @override
  ImageStreamCompleter loadImage(
    ComicPageKey key,
    ImageDecoderCallback decode,
  ) => MultiFrameImageStreamCompleter(
    codec: _decode(decode),
    scale: 1,
    debugLabel: 'comic page ${index + 1}',
  );

  Future<ui.Codec> _decode(ImageDecoderCallback decode) async {
    final bytes = await session.page(index);
    final buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
    return await decode(
      buffer,
      getTargetSize: (intrinsicWidth, intrinsicHeight) {
        session.learnSize(index, (
          width: intrinsicWidth,
          height: intrinsicHeight,
        ));
        final size = pageDecodeSize(
          intrinsicWidth,
          intrinsicHeight,
          width,
          height,
        );
        return ui.TargetImageSize(width: size.width, height: size.height);
      },
    );
  }

  @override
  bool operator ==(Object other) =>
      other is ComicPageImage &&
      other.session.id == session.id &&
      other.index == index &&
      other.width == width &&
      other.height == height;

  @override
  int get hashCode => Object.hash(session.id, index, width, height);

  @override
  String toString() => 'ComicPageImage(${session.id}, $index)';
}

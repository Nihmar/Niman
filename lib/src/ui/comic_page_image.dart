/// A comic's page as an image (#1420), decoded at the size it is seen at.
///
/// The bytes come from the comic's source (`ComicSource.page`: an archive's,
/// moved off the worker's isolate without a copy, or a catalog's), and the
/// decode is bounded by a box in physical pixels, as `attachment_picture.dart`
/// bounds a picture, so a 3000 px page seen on a phone is a bitmap of the
/// phone's size. The image cache keys what is decoded by the source, the page
/// and the box.
library;

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:niman/src/comic/comic_source.dart';
import 'package:niman/src/ui/comic_page_key.dart';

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

/// The page [index] of [session], as an image.
@immutable
final class ComicPageImage extends ImageProvider<ComicPageKey> {
  /// The page [index] (from 0) of [session], decoded inside a box [width]
  /// by [height] physical pixels, 0 for no bound on a side.
  const new(this.session, this.index, {this.width = 0, this.height = 0});

  /// The comic the page is read from.
  final ComicSource session;

  /// The page, counted from 0.
  final int index;

  /// The decode box's width in physical pixels; 0 for none.
  final int width;

  /// The decode box's height in physical pixels; 0 for none.
  final int height;

  /// How wide, in physical pixels, the page is decoded at most: what a
  /// source that can send it smaller is told, so that it sends no more than
  /// the decode keeps (0 when the box does not bound it).
  ///
  /// The box's width, or, when its height binds the page first, the width the
  /// page has at that height — from the page's shape, which a source learns
  /// as it goes. Never from a size learnt of a page that was fetched small: a
  /// zoom that then asks for a deeper decode must get a sharper picture.
  int get fetchWidth {
    final sizes = session.sizes.value;
    final size = index < sizes.length ? sizes[index] : null;
    var wide = width;
    if (height > 0 && size != null && size.height > 0) {
      final byHeight = (height * size.width / size.height).ceil();
      wide = wide == 0 ? byHeight : math.min(wide, byHeight);
    }
    if (wide > 0 && size != null && size.height > 0) {
      // The decode never keeps more pixels than the cap.
      final cap = math.sqrt(maxPagePixels * size.width / size.height).floor();
      wide = math.min(wide, math.max(1, cap));
    }
    return wide;
  }

  @override
  Future<ComicPageKey> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture(ComicPageKey(session.id, index, width, height));

  @override
  ImageStreamCompleter loadImage(
    ComicPageKey key,
    ImageDecoderCallback decode,
  ) => MultiFrameImageStreamCompleter(
    codec: _decode(key, decode),
    scale: 1,
    debugLabel: 'comic page ${index + 1}',
  )..addEphemeralErrorListener(_onError);

  /// A page still on its way when its comic is closed has nobody left to
  /// show it to: that is the closing, not an error. Any other failure,
  /// thrown again, is told as it would be without this.
  void _onError(Object error, StackTrace? stack) {
    if (session.isClosed) return;
    Error.throwWithStackTrace(error, stack ?? StackTrace.current);
  }

  Future<ui.Codec> _decode(
    ComicPageKey key,
    ImageDecoderCallback decode,
  ) async {
    final asked = fetchWidth;
    final bytes = await session.page(index, width: asked);
    final standIn = session.standsIn(index, width: asked);
    final buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
    final codec = await decode(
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
    // A stand-in is shown, but is not the picture of this size for good: the
    // image cache does not keep it, so the next ask tries the source again.
    if (standIn) PaintingBinding.instance.imageCache.evict(key);
    return codec;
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

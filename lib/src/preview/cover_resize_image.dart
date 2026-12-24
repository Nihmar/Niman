/// A picture decoded at the size of a box it covers.
library;

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

/// [source] decoded no larger than it takes to cover a box of [width] by
/// [height] physical pixels, its proportions kept.
///
/// `ResizeImage` bounds a picture to fit *inside* a box: covering it, a wide
/// picture in a square would be drawn stretched up from a third of its
/// pixels. This keeps the shorter side as long as the box needs, and never
/// decodes above the picture's own size.
@immutable
final class CoverResizeImage extends ImageProvider<CoverResizeKey> {
  /// Decodes [source] to cover [width] by [height].
  const new(this.source, {required this.width, required this.height});

  /// The picture.
  final ImageProvider<Object> source;

  /// The box's width, in physical pixels.
  final int width;

  /// The box's height, in physical pixels.
  final int height;

  /// The size a picture of [ownWidth] by [ownHeight] is decoded at.
  static ui.TargetImageSize sizeFor(
    int ownWidth,
    int ownHeight, {
    required int width,
    required int height,
  }) {
    final scale = math.max(width / ownWidth, height / ownHeight);
    if (scale >= 1) {
      return ui.TargetImageSize(width: ownWidth, height: ownHeight);
    }
    return ui.TargetImageSize(
      width: math.max(1, (ownWidth * scale).ceil()),
      height: math.max(1, (ownHeight * scale).ceil()),
    );
  }

  @override
  Future<CoverResizeKey> obtainKey(ImageConfiguration configuration) {
    // The source's key may come at once, and the image cache is then asked
    // at once too: a picture already decoded is drawn in the same frame.
    SynchronousFuture<CoverResizeKey>? ready;
    final later = source.obtainKey(configuration).then((key) {
      final own = CoverResizeKey(key, width: width, height: height);
      ready = SynchronousFuture<CoverResizeKey>(own);
      return own;
    });
    return ready ?? later;
  }

  @override
  ImageStreamCompleter loadImage(
    CoverResizeKey key,
    ImageDecoderCallback decode,
  ) => source.loadImage(
    key.source,
    (buffer, {getTargetSize}) => decode(
      buffer,
      getTargetSize: (ownWidth, ownHeight) =>
          sizeFor(ownWidth, ownHeight, width: width, height: height),
    ),
  );

  @override
  bool operator ==(Object other) =>
      other is CoverResizeImage &&
      other.source == source &&
      other.width == width &&
      other.height == height;

  @override
  int get hashCode => Object.hash(source, width, height);
}

/// What the image cache keeps a [CoverResizeImage] by.
@immutable
final class CoverResizeKey {
  /// The key of the picture kept by [source], covering [width] by [height].
  const new(this.source, {required this.width, required this.height});

  /// The key of the picture as its own provider keeps it.
  final Object source;

  /// The width covered.
  final int width;

  /// The height covered.
  final int height;

  @override
  bool operator ==(Object other) =>
      other is CoverResizeKey &&
      other.source == source &&
      other.width == width &&
      other.height == height;

  @override
  int get hashCode => Object.hash(source, width, height);
}

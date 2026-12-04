/// What names a decoded page of a comic in the image cache (#1420).
library;

import 'package:flutter/foundation.dart';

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

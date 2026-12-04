/// What a comic says of itself (#1420): read from its `ComicInfo.xml` and
/// its pages' shapes, and worth less than the reader's own choice.
library;

import 'package:meta/meta.dart';

/// The direction and the mode a comic asks for, each null when it says
/// nothing of it.
@immutable
final class ComicHints {
  /// The hints; none by default.
  const new({this.rightToLeft, this.stream});

  /// Whether it reads right to left (a manga); null when it does not say.
  final bool? rightToLeft;

  /// Whether it is one long strip (a webtoon), read as a stream; null when
  /// it does not say.
  final bool? stream;

  @override
  bool operator ==(Object other) =>
      other is ComicHints &&
      other.rightToLeft == rightToLeft &&
      other.stream == stream;

  @override
  int get hashCode => Object.hash(rightToLeft, stream);
}

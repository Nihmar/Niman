/// What a comic asks of its reading (#1420): its direction and its mode,
/// from what it says of itself and from the shape of its pages.
library;

import 'package:niman/src/comic/comic_hints.dart';
import 'package:niman/src/comic/comic_info.dart';
import 'package:niman/src/comic/comic_recognised.dart';
import 'package:niman/src/comic/picture_size.dart';

/// The hints of a comic whose `ComicInfo.xml` is [info] (null when it has
/// none) and whose pages measure [sizes] as far as they are known: what it
/// is recognised as (`comicRecognisedOf`), as a direction and a mode.
ComicHints comicHintsOf(ComicInfo? info, List<PictureSize?> sizes) {
  final recognised = comicRecognisedOf(info, sizes);
  return ComicHints(
    rightToLeft: recognised.contains(ComicRecognised.manga) ? true : null,
    stream:
        recognised.contains(ComicRecognised.webtoon) ||
            recognised.contains(ComicRecognised.strips)
        ? true
        : null,
  );
}

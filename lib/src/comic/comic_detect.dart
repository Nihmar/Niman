/// What a comic asks of its reading (#1420): its direction and its mode,
/// from what it says of itself and from the shape of its pages.
library;

import 'package:niman/src/comic/comic_hints.dart';
import 'package:niman/src/comic/comic_info.dart';
import 'package:niman/src/comic/comic_manga.dart';
import 'package:niman/src/comic/picture_size.dart';

/// How many of the first known page sizes the shape of a strip is judged
/// from: the cover and a credits page may not be tall, the rest is.
const int _sampled = 10;

/// How many times its width a page is tall to be a slice of a strip.
const double _tallRatio = 2.5;

/// The fewest tall pages that make a strip.
const int _fewestTall = 3;

/// The hints of a comic whose `ComicInfo.xml` is [info] (null when it has
/// none) and whose pages measure [sizes] as far as they are known.
///
/// `Manga` says right to left, `Yes` as well as `YesAndRightToLeft`: ComicRack
/// writes `Yes` for a manga, and `No` is what most tools write for a comic
/// that did not say, so it asks for nothing. A `Format` that names a webtoon
/// or a web comic says a strip; failing that, a strip is what pages mostly
/// taller than two and a half times their width are.
ComicHints comicHintsOf(ComicInfo? info, List<PictureSize?> sizes) {
  final rightToLeft = switch (info?.manga) {
    ComicManga.yes || ComicManga.yesAndRightToLeft => true,
    _ => null,
  };
  final format = info?.format?.toLowerCase();
  final named =
      format != null &&
      (format.contains('webtoon') || format.contains('web comic'));
  return ComicHints(
    rightToLeft: rightToLeft,
    stream: named || _tallPages(sizes) ? true : null,
  );
}

bool _tallPages(List<PictureSize?> sizes) {
  final known = sizes.whereType<PictureSize>().take(_sampled).toList();
  final tall = known.where((s) => s.height > s.width * _tallRatio).length;
  return tall >= _fewestTall && tall * 2 > known.length;
}

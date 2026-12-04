/// What a comic is recognised as (#1420): the reasons behind its hints, which
/// the look sheet says out loud so a layout nobody chose is not a mystery.
library;

import 'package:niman/src/comic/comic_info.dart';
import 'package:niman/src/comic/comic_manga.dart';
import 'package:niman/src/comic/picture_size.dart';

/// How many of the first pages the shape of a strip is judged from: the cover
/// and a credits page may not be tall, the rest is.
const int _sampled = 10;

/// How many times its width a page is tall to be a slice of a strip.
const double _tallRatio = 2.5;

/// The fewest tall pages that make a strip.
const int _fewestTall = 3;

/// A thing a comic says of itself.
enum ComicRecognised {
  /// Its `ComicInfo.xml` says it is a manga, read right to left.
  manga,

  /// Its `ComicInfo.xml` names its format a webtoon or a web comic.
  webtoon,

  /// Its pages are long strips, which `ComicInfo.xml` does not say.
  strips,
}

/// What the comic whose `ComicInfo.xml` is [info] (null when it has none) and
/// whose pages measure [sizes] as far as they are known is recognised as.
///
/// `Manga` says right to left, `Yes` as well as `YesAndRightToLeft`:
/// ComicRack writes `Yes` for a manga, and `No` is what most tools write for
/// a comic that did not say, so it asks for nothing. A `Format` that names a
/// webtoon or a web comic says a strip; failing that, a strip is what pages
/// mostly taller than two and a half times their width are. That is judged
/// from the comic's first ten pages (fewer when it has fewer), by their
/// place and not by the order their sizes arrive in, and only once all of
/// them are measured: until then it says nothing, so a hint does not flip
/// as the sizes come in.
Set<ComicRecognised> comicRecognisedOf(
  ComicInfo? info,
  List<PictureSize?> sizes,
) {
  final format = info?.format?.toLowerCase();
  final named =
      format != null &&
      (format.contains('webtoon') || format.contains('web comic'));
  return {
    if (info?.manga == ComicManga.yes ||
        info?.manga == ComicManga.yesAndRightToLeft)
      ComicRecognised.manga,
    if (named)
      ComicRecognised.webtoon
    else if (_tallPages(sizes))
      ComicRecognised.strips,
  };
}

bool _tallPages(List<PictureSize?> sizes) {
  final sampled = sizes.take(_sampled).toList();
  final known = sampled.whereType<PictureSize>().toList();
  if (known.length < sampled.length) return false;
  final tall = known.where((s) => s.height > s.width * _tallRatio).length;
  return tall >= _fewestTall && tall * 2 > known.length;
}

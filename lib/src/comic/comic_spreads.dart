/// The views a comic is read in (#1420): its pages, each alone or paired
/// with the next as an open book shows two.
library;

import 'package:niman/src/comic/comic_layout.dart';
import 'package:niman/src/comic/comic_options.dart';
import 'package:niman/src/comic/comic_view.dart';
import 'package:niman/src/comic/picture_size.dart';

/// The views of a comic of [pageCount] pages, in reading order.
///
/// Pages are paired only in [ComicMode.pages], by [ComicLayout.spreads]:
/// never, when [wide] (the screen is wide), or always. A page known to be
/// wider than it is tall, or marked as a double page by the comic
/// ([doublePages], by index counted from 0), is a spread already: it stands
/// alone and the pairing starts again after it. With [ComicLayout.coverAlone]
/// the first page stands alone, so the pairs fall as the printed book's do.
///
/// [sizes] are the pages' sizes as far as they are known: a page not in it,
/// or null in it, is taken as upright, and the views change as sizes arrive.
List<ComicView> comicViews({
  required int pageCount,
  required ComicLayout layout,
  required bool wide,
  List<PictureSize?> sizes = const [],
  Set<int> doublePages = const {},
}) {
  final pairs =
      layout.mode == ComicMode.pages &&
      switch (layout.spreads) {
        ComicSpreads.never => false,
        ComicSpreads.wide => wide,
        ComicSpreads.always => true,
      };
  bool alone(int page) {
    if (doublePages.contains(page)) return true;
    final size = page < sizes.length ? sizes[page] : null;
    return size != null && size.width > size.height;
  }

  final views = <ComicView>[];
  var page = 0;
  while (page < pageCount) {
    final single =
        !pairs ||
        page + 1 >= pageCount ||
        (page == 0 && layout.coverAlone) ||
        alone(page) ||
        alone(page + 1);
    if (single) {
      views.add(ComicView(page));
      page++;
    } else {
      views.add(ComicView(page, page + 1));
      page += 2;
    }
  }
  return views;
}

/// The index in [views] of the view showing [page], counted from 0; the
/// nearest one when no view shows it (a page past the end is the last view,
/// one before the first the first). Null when there are no views.
int? comicViewOf(List<ComicView> views, int page) {
  if (views.isEmpty) return null;
  var low = 0;
  var high = views.length - 1;
  while (low < high) {
    final middle = (low + high + 1) ~/ 2;
    if (views[middle].first <= page) {
      low = middle;
    } else {
      high = middle - 1;
    }
  }
  return low;
}

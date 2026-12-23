import 'package:niman/src/epub/contents/contents_markup.dart';
import 'package:niman/src/epub/package/markup_edits.dart';

/// The point of an NCX a number is looked for: where it points, as it is
/// written, and the number it has.
typedef NumberedPoint = ({String src, int? now});

/// The `playOrder` of each of [points], the entries of the NCX [markup] as
/// they are to be, in order; null for none.
///
/// The numbers run through all the lists of an NCX: from 1 with no gaps, one
/// for each place, two targets with the same number being the same place
/// (`ncx.sch` of epubcheck). An NCX whose entries had none gets none.
///
/// Where no other list has numbers, the entries are counted again. A page
/// list has its own among them, and is not touched: an entry then keeps its
/// number, one at the place of a page takes the page's, and a new one a
/// number free between its neighbours'. Where there is no such number it has
/// none, which the format allows, rather than one that says it is read
/// somewhere else.
List<int?> playOrders(NcxMarkup markup, List<NumberedPoint> points) {
  if (markup.items.isNotEmpty &&
      markup.items.every((item) => NcxMarkup.orderOf(item.element) == null)) {
    return List.filled(points.length, null);
  }
  final others = <String, int>{};
  for (final element in markup.document.elements) {
    if (localNameOf(element) == 'navpoint') continue;
    final order = NcxMarkup.orderOf(element);
    final src = NcxMarkup.sourceOf(element)?.value;
    if (order != null && src != null) others.putIfAbsent(src, () => order);
  }
  final bySrc = {...others};
  if (others.isEmpty) {
    return [
      for (final point in points)
        bySrc.putIfAbsent(point.src, () => bySrc.length + 1),
    ];
  }
  final used = others.values.toSet();
  final out = List<int?>.filled(points.length, null);
  for (final (index, point) in points.indexed) {
    final now = point.now;
    if (now != null && !bySrc.containsKey(point.src) && used.add(now)) {
      bySrc[point.src] = now;
    }
    out[index] = bySrc[point.src];
  }
  int? before;
  for (final (index, point) in points.indexed) {
    if (out[index] ??= bySrc[point.src] case final order?) {
      before = order;
      continue;
    }
    final after = out.skip(index + 1).nonNulls.firstOrNull;
    var free = (before ?? 0) + 1;
    while (used.contains(free)) {
      free++;
    }
    if (after != null && free >= after) continue;
    used.add(free);
    before = out[index] = bySrc[point.src] = free;
  }
  return out;
}

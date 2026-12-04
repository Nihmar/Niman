/// What the reader sees at once (#1420): one page, or two side by side.
library;

import 'package:meta/meta.dart';

/// One view of a comic in reading order: a page, or a pair of pages.
@immutable
final class ComicView {
  /// A view of the page [first], with [second] beside it when it is a pair.
  const new(this.first, [this.second]);

  /// The page, counted from 0, that is read first: the one on the left in a
  /// comic read left to right, on the right in one read right to left.
  final int first;

  /// The page read after [first], or null when the view is one page.
  final int? second;

  /// Whether two pages share the view.
  bool get isPair => second != null;

  /// The pages in reading order.
  List<int> get pages => [first, ?second];

  /// Whether the view shows [page], counted from 0.
  bool contains(int page) => page == first || page == second;

  @override
  bool operator ==(Object other) =>
      other is ComicView && other.first == first && other.second == second;

  @override
  int get hashCode => Object.hash(first, second);

  @override
  String toString() =>
      isPair ? 'ComicView($first, $second)' : 'ComicView($first)';
}

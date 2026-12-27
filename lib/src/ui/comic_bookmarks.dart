/// What a comic's bookmarks (#1574) ask of the pane that shows it.
library;

import 'package:flutter/foundation.dart' show ValueChanged;
import 'package:niman/src/core/settings/library_settings.dart' show LinkType;
import 'package:niman/src/ui/comic_pane.dart';
import 'package:niman/src/ui/comic_progress_line.dart' show ComicHere;
import 'package:niman/src/ui/page_bookmarks.dart';

/// The comic one pane shows, as its bookmarks see it: by whole pages, in a
/// spread by the first of the two.
final class ComicBookmarkPages implements BookmarkedPages {
  /// The comic [pane] shows, of [count] pages, [here] being in view. [show]
  /// goes to a page, from 0.
  const new({
    required this.pane,
    required this.count,
    required this.here,
    required this.show,
  });

  /// The pane, as it is now.
  final ComicPane Function() pane;

  /// How many pages the comic has; 0 while it is opened.
  final int Function() count;

  /// The pages in view.
  final ComicHere Function() here;

  /// Goes to a page, from 0.
  final ValueChanged<int> show;

  @override
  String? get path => pane().path;

  @override
  String? get key {
    final path = this.path;
    return path == null ? null : pane().positions?.keyOf(path);
  }

  @override
  bool get annotates => pane().marks != null;

  @override
  LinkType get linkType => pane().linkType;

  @override
  int get pageCount => count();

  @override
  String? titleOf(int page) => null;

  @override
  bool sees(PageBookmark bookmark) {
    final (:first, :last) = here();
    return bookmark.page > first && bookmark.page <= last + 1;
  }

  @override
  Future<PagePlace?> read() async =>
      pageCount == 0 ? null : (page: here().first + 1, words: null);

  @override
  void goTo(PageBookmark bookmark) => show(bookmark.page - 1);
}

/// The button of a book's row that keeps the place being read (#1573).
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/ui/epub_bookmarks.dart';
import 'package:niman/src/ui/strings.dart';

/// Puts a bookmark, or takes away the one on screen, which fills it. Greyed
/// while the book is read, and in a book that can have none, whose tooltip
/// says why.
final class EpubBookmarkButton extends StatelessWidget {
  /// The button of [bookmarks].
  const new({required this.bookmarks, this.density, super.key});

  /// The book's bookmarks.
  final EpubBookmarks bookmarks;

  /// How close the row's buttons are.
  final VisualDensity? density;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([bookmarks, bookmarks.current]),
    builder: (context, _) {
      final here = bookmarks.here;
      return IconButton(
        key: const Key('bookmark-button'),
        tooltip:
            bookmarks.reason ??
            (here ? AppStrings.bookmarkRemove : AppStrings.bookmarkAdd),
        isSelected: here,
        icon: const Icon(Icons.bookmark_border),
        selectedIcon: const Icon(Icons.bookmark),
        visualDensity: density,
        onPressed: bookmarks.ready ? () => unawaited(bookmarks.toggle()) : null,
      );
    },
  );
}

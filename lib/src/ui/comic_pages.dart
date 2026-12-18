/// The pages of a comic as the reader's panel lists them, from its row
/// (#1420): the grid is `reader_pages_view.dart`'s; the pictures are decoded
/// small, as they scroll into view.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/comic/comic_source.dart';
import 'package:niman/src/ui/comic_picture.dart';
import 'package:niman/src/ui/reader_contents/reader_pages.dart';

/// The pages of [session], a pick going where [onPick] takes it, by the
/// page's index from 0.
ReaderPages comicReaderPages(
  ComicSource session, {
  required ValueChanged<int> onPick,
}) => ReaderPages(
  count: session.pageCount,
  onPick: onPick,
  sheetKey: 'comic-pages-sheet',
  cellKey: 'comic-page-',
  thumbnail: (context, page, box) =>
      ComicPicture(session: session, page: page, box: box),
);

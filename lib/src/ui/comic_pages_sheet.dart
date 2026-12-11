/// The pages of a comic as a grid of thumbnails, from its row (#1420): the
/// page being read outlined, a tap going to the page. The grid is
/// `pages_sheet.dart`'s; the pictures are decoded small, as they scroll into
/// view.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/comic/comic_session.dart';
import 'package:niman/src/ui/comic_picture.dart';
import 'package:niman/src/ui/pages_sheet.dart';
import 'package:niman/src/ui/strings.dart';

/// Shows the pages of [session], the page [current] (from 0) outlined;
/// resolves to the page picked, from 0, or null when it was dismissed.
Future<int?> showComicPages(
  BuildContext context,
  ComicSession session, {
  required int current,
}) => showPagesSheet(
  context,
  title: AppStrings.ocrPagesTitle,
  pageCount: session.pageCount,
  current: current,
  sheetKey: 'comic-pages-sheet',
  cellKey: 'comic-page-',
  thumbnail: (context, page, box) =>
      ComicPicture(session: session, page: page, box: box),
);

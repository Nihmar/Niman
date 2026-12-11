/// The pages of a PDF as a grid of thumbnails, from its row (#1472): the
/// page being read outlined, a tap going to the page. The grid is
/// `pages_sheet.dart`'s, the same as a comic's.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/ui/pages_sheet.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:pdfrx/pdfrx.dart';

/// Shows the pages of [document], the page [current] (from 0) outlined;
/// resolves to the page picked, from 0, or null when it was dismissed.
Future<int?> showPdfPages(
  BuildContext context,
  PdfDocument document, {
  required int current,
}) => showPagesSheet(
  context,
  title: AppStrings.ocrPagesTitle,
  pageCount: document.pages.length,
  current: current,
  sheetKey: 'pdf-pages-sheet',
  cellKey: 'pdf-page-',
  thumbnail: (context, page, box) => PdfPageView(
    document: document,
    pageNumber: page + 1,
    // A thumbnail is decoded small: the cell's size at the screen's density.
    maximumDpi: 96,
    decoration: const BoxDecoration(color: Colors.white),
  ),
);

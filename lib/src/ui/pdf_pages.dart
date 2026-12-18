/// The pages of a PDF as the reader's panel lists them, from its row
/// (#1472): the grid is `reader_pages_view.dart`'s, the same as a comic's.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/ui/reader_contents/reader_pages.dart';
import 'package:pdfrx/pdfrx.dart';

/// The pages of [document], a pick going where [onPick] takes it, by the
/// page's index from 0.
ReaderPages pdfReaderPages(
  PdfDocument document, {
  required ValueChanged<int> onPick,
}) => ReaderPages(
  count: document.pages.length,
  onPick: onPick,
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

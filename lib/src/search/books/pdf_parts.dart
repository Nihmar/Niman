/// A PDF as the parts of the books' index (#1510): one part for each page that
/// has text, read page by page through pdfium.
///
/// pdfrx runs pdfium on a worker of its own, so a page's text is read off the
/// UI isolate; what comes back to the caller is the page's string. The text is
/// cleaned by one function, `joinHyphenated`, which the excerpt of a hit uses
/// too. A page with no text (a scanned one) has no part: its OCR note is
/// already searched.
library;

import 'dart:async';

import 'package:niman/src/core/sealed/open_pdf.dart';
import 'package:niman/src/search/books/book_hyphens.dart';
import 'package:pdfrx/pdfrx.dart';

/// Starts pdfium; called before the first document is opened. The app starts
/// it with `pdfrxFlutterInitialize`, a plain Dart host with
/// `pdfrxInitialize`.
typedef PdfiumStarter = Future<void> Function();

/// The place of the page [number] (from 1) of a PDF, a link's fragment.
String pdfPagePlace(int number) => 'page=$number';

/// A PDF open for reading its pages' text.
final class PdfTexts {
  new _(this._document);

  /// Opens the PDF at [path] (absolute), starting pdfium with [start] first.
  static Future<PdfTexts> open(
    String path, {
    required PdfiumStarter start,
  }) async {
    await start();
    return PdfTexts._(await openPdf(path));
  }

  final PdfDocument _document;

  /// How many pages the PDF has.
  int get pageCount => _document.pages.length;

  /// The text of page [number] (from 1), cleaned; empty for a page with none.
  Future<String> pageText(int number) async {
    final text = await _document.pages[number - 1].loadText();
    return joinHyphenated(text?.fullText ?? '');
  }

  /// Closes the PDF, waiting for pdfium to let the file go.
  Future<void> close() => _document.dispose();
}

/// The text of page [number] (from 1) of the PDF at [path], cleaned as the
/// index reads it; empty when the page has none or the PDF cannot be read.
Future<String> pdfPageText(
  String path,
  int number, {
  required PdfiumStarter start,
}) async {
  final texts = await PdfTexts.open(path, start: start);
  try {
    if (number < 1 || number > texts.pageCount) return '';
    return await texts.pageText(number);
  } finally {
    await texts.close();
  }
}

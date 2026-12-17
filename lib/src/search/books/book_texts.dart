/// The text of the parts of a book, read from the file when a row of the
/// search is built (#1510): never kept in the index.
///
/// A PDF's page is read through pdfium and cleaned as the index read it
/// (`joinHyphenated`); an EPUB's part is cut from the converted book the same
/// way (`epubPartText`), the cached conversion when the reader has opened it.
library;

import 'dart:io';

import 'package:niman/src/reading/book_location.dart';
import 'package:niman/src/search/books/epub_texts.dart';
import 'package:niman/src/search/books/pdf_parts.dart';
import 'package:path/path.dart' as p;

/// The texts of the parts of the book at [abs] named by [places], by place;
/// a part the file no longer has, or that cannot be read, is left out.
Future<Map<String, String>> readPartTexts(
  String abs,
  List<String> places, {
  required PdfiumStarter startPdfium,
  required Future<String> Function() cacheDir,
  required EpubTexts epubs,
  bool Function()? wanted,
}) async {
  try {
    return switch (p.extension(abs).toLowerCase()) {
      '.pdf' => await _pdfTexts(abs, places, startPdfium),
      '.epub' => await _epubTexts(abs, places, epubs, await cacheDir(), wanted),
      _ => const {},
    };
  } on Object {
    // A file that was changed, moved or damaged since it was read: the row
    // has no passage, and still opens.
    return const {};
  }
}

Future<Map<String, String>> _pdfTexts(
  String abs,
  List<String> places,
  PdfiumStarter start,
) async {
  final texts = await PdfTexts.open(abs, start: start);
  try {
    final out = <String, String>{};
    for (final place in places) {
      final at = BookLocation.fromFragment(place);
      if (at is! PdfLocation || at.page > texts.pageCount) continue;
      out[place] = await texts.pageText(at.page);
    }
    return out;
  } finally {
    await texts.close();
  }
}

Future<Map<String, String>> _epubTexts(
  String abs,
  List<String> places,
  EpubTexts epubs,
  String cacheDir,
  bool Function()? wanted,
) async {
  final parts = await epubs.parts(
    abs,
    cacheDir,
    stat: await File(abs).stat(),
    wanted: wanted,
  );
  if (parts == null) return const {};
  return {
    for (final part in parts)
      if (places.contains(part.place)) part.place: part.text,
  };
}

/// The first word marked in [passage] (between `<mark>` and `</mark>`), as the
/// book writes it: what the reader's find is opened on.
String? firstMarkedWord(String passage) {
  final start = passage.indexOf('<mark>');
  if (start < 0) return null;
  final end = passage.indexOf('</mark>', start);
  if (end < 0) return null;
  final marked = passage.substring(start + 6, end).trim();
  return marked.isEmpty ? null : marked;
}

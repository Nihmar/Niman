/// What an EPUB says about itself, read for the Shelf (#1522).
library;

import 'dart:io';

import 'package:archive/archive_io.dart';
import 'package:niman/src/core/run_apart.dart';
import 'package:niman/src/epub/details/epub_details_read.dart';
import 'package:niman/src/epub/epub_archive.dart';
import 'package:niman/src/epub/epub_info.dart';
import 'package:niman/src/epub/epub_spine.dart';
import 'package:niman/src/shelf/book_details.dart';
import 'package:niman/src/shelf/book_fingerprint.dart';
import 'package:niman/src/shelf/book_read_failure.dart';
import 'package:niman/src/shelf/epub_authors.dart';

/// The details of the EPUB at [path] (absolute), read on an isolate: its
/// container and its package document, no chapter. A book whose text is
/// encrypted (DRM) has readable metadata all the same.
///
/// Throws a [BookBusy] or a [BookUnreadable].
Future<BookDetails> readEpubDetails(String path) => runApart(() => _read(path));

/// The zip's own budget does not apply: nothing but the two small documents
/// is inflated, and a book of pictures well over a gigabyte is a book all the
/// same.
const int _anySize = 1 << 50;

Future<BookDetails> _read(String path) async {
  try {
    final fingerprint = await bookFingerprint(path);
    final input = InputFileStream(path);
    try {
      final archive = EpubArchive.open(input, maxBytes: _anySize);
      final package = archive.packagePath();
      final opf = archive.xml(package);
      final info = epubInfoOf(opf, (_) => null);
      return BookDetails(
        title: info.title,
        authors: epubAuthors(info.creators),
        series: info.series,
        seriesIndex: info.seriesIndex,
        year: epubYearOf(info.published),
        publisher: info.publisher,
        language: info.language,
        identifier: info.isbn ?? info.identifier,
        chapters: epubSpineOf(opf, package).where(archive.has).length,
        fingerprint: fingerprint,
      );
    } finally {
      await input.close();
    }
  } on FileSystemException catch (error) {
    throw BookBusy(error.message);
  } on EpubRefused catch (error) {
    // The zip's reader says a file it could not read from the disk was not a
    // zip: that one is for later.
    if (error.detail.contains('FileSystemException')) {
      throw BookBusy(error.detail);
    }
    throw BookUnreadable(error.detail);
  }
}

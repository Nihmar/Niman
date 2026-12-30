/// What a comic says about itself, read for the Shelf (#1522).
library;

import 'dart:io';

import 'package:niman/src/comic/comic_archive.dart';
import 'package:niman/src/comic/comic_refused.dart';
import 'package:niman/src/core/run_apart.dart';
import 'package:niman/src/shelf/book_details.dart';
import 'package:niman/src/shelf/book_fingerprint.dart';
import 'package:niman/src/shelf/book_read_failure.dart';
import 'package:niman/src/shelf/comic_book_details.dart';

/// The details of the comic at [path] (absolute), read on an isolate: the
/// archive's directory and its `ComicInfo.xml`, no page. An archive packed
/// as one solid stream (7z, solid RAR) has to be decoded as far as the
/// description to give it.
///
/// Throws a [BookBusy] or a [BookUnreadable].
Future<BookDetails> readComicDetails(String path) =>
    runApart(() => _read(path));

Future<BookDetails> _read(String path) async {
  try {
    final fingerprint = await bookFingerprint(path);
    final archive = await ComicArchive.open(path);
    try {
      return comicBookDetails(archive.info, fingerprint: fingerprint);
    } finally {
      await archive.close();
    }
  } on FileSystemException catch (error) {
    throw BookBusy(error.message);
  } on ComicRefused catch (error) {
    // A read that failed on the disk is told as a file that is no comic: that
    // one is for later.
    if (error.detail.contains('FileSystemException')) {
      throw BookBusy(error.detail);
    }
    throw BookUnreadable(error.detail);
  }
}
